// Runs every case in docs/ai-test-set.json against the live /api/parse and
// prints "N of M correct" plus average tokens per call (for the cost note).
// Usage: API=https://gaza-prices-app.netlify.app node scripts/run-ai-tests.mjs
import { readFile } from "node:fs/promises";

const API = process.env.API || "http://localhost:8888";
const { cases } = JSON.parse(await readFile(new URL("../docs/ai-test-set.json", import.meta.url), "utf8"));

let ok = 0, inTok = 0, outTok = 0, calls = 0;
for (const c of cases) {
  const res = await fetch(`${API}/api/parse`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ text: c.text }),
  });
  const body = await res.json();
  const p = body.parsed ?? {};
  const pass =
    res.ok &&
    (p.itemId ?? null) === c.expect.itemId &&
    (c.expect.itemId === null || (p.price ?? null) === c.expect.price) &&
    p.inStock === c.expect.inStock;
  if (pass) ok++;
  if (body.usage) { calls++; inTok += body.usage.inTokens; outTok += body.usage.outTokens; }
  console.log(`${pass ? "PASS" : "FAIL"}  ${c.text}  ->  ${res.ok ? JSON.stringify(p) : body.error}`);
}
console.log(`\n${ok} of ${cases.length} correct (${new Date().toISOString().slice(0, 10)}, ${API})`);
if (calls) console.log(`average tokens per call: input ${Math.round(inTok / calls)}, output ${Math.round(outTok / calls)}`);
