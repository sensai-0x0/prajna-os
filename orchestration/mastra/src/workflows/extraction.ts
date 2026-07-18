/**
 * Deterministic, schema-validated batch extraction workflow (Mastra + Zod).
 * Purpose: harvest paper metadata for a list of arXiv IDs and emit records
 * that are guaranteed to match the Neo4j ingestion schema — no freehand parsing.
 *
 * Run: npm run extract -- vault/queue/<slug>.arxiv-ids.json
 */
import { createWorkflow, createStep } from "@mastra/core/workflows";
import { z } from "zod";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";

const PaperRecord = z.object({
  id: z.string().regex(/^\d{4}\.\d{4,5}(v\d+)?$/),
  title: z.string().min(5),
  year: z.number().int().gte(1991).lte(2100),
  authors: z.array(z.string().min(2)).min(1),
  abstract: z.string().min(40),
  source: z.literal("arxiv"),
});
export type PaperRecord = z.infer<typeof PaperRecord>;

const InputSchema = z.object({ ids: z.array(z.string()).min(1), outPath: z.string() });
const OutputSchema = z.object({ accepted: z.array(PaperRecord), rejected: z.array(z.object({ id: z.string(), reason: z.string() })) });

const fetchStep = createStep({
  id: "fetch-arxiv-batch",
  inputSchema: InputSchema,
  outputSchema: OutputSchema,
  execute: async ({ inputData }) => {
    const accepted: PaperRecord[] = [];
    const rejected: { id: string; reason: string }[] = [];
    for (const id of inputData.ids) {
      try {
        const res = await fetch(`http://export.arxiv.org/api/query?id_list=${encodeURIComponent(id)}`);
        const xml = await res.text();
        const get = (tag: string) => (xml.match(new RegExp(`<${tag}[^>]*>([\\s\\S]*?)</${tag}>`)) ?? [])[1]?.trim() ?? "";
        const candidate = {
          id,
          title: get("title").replace(/\s+/g, " "),
          year: Number((get("published") || "0").slice(0, 4)),
          authors: [...xml.matchAll(/<name>([\s\S]*?)<\/name>/g)].map((m) => m[1].trim()),
          abstract: get("summary").replace(/\s+/g, " "),
          source: "arxiv" as const,
        };
        const parsed = PaperRecord.safeParse(candidate);
        if (parsed.success) accepted.push(parsed.data);
        else rejected.push({ id, reason: parsed.error.issues.map((i) => i.message).join("; ") });
        await new Promise((r) => setTimeout(r, 3100)); // arXiv rate-limit etiquette
      } catch (e) {
        rejected.push({ id, reason: String(e) });
      }
    }
    return { accepted, rejected };
  },
});

const persistStep = createStep({
  id: "persist-jsonl",
  inputSchema: OutputSchema.extend({ outPath: z.string() }),
  outputSchema: z.object({ written: z.number() }),
  execute: async ({ inputData }) => {
    mkdirSync(dirname(inputData.outPath), { recursive: true });
    writeFileSync(inputData.outPath, inputData.accepted.map((r) => JSON.stringify(r)).join("\n") + "\n");
    if (inputData.rejected.length) {
      writeFileSync(inputData.outPath + ".rejects.json", JSON.stringify(inputData.rejected, null, 2));
    }
    return { written: inputData.accepted.length };
  },
});

export const extractionWorkflow = createWorkflow({
  id: "arxiv-extraction",
  inputSchema: InputSchema,
  outputSchema: z.object({ written: z.number() }),
})
  .then(fetchStep)
  .map(async ({ inputData, getInitData }) => ({ ...inputData, outPath: (await getInitData()).outPath }))
  .then(persistStep)
  .commit();

// CLI entry
const manifestPath = process.argv[2];
if (manifestPath) {
  const manifest = InputSchema.parse(JSON.parse(readFileSync(manifestPath, "utf8")));
  const run = await extractionWorkflow.createRunAsync();
  const result = await run.start({ inputData: manifest });
  console.log(JSON.stringify(result, null, 2));
}
