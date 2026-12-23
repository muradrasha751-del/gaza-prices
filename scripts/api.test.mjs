// Server tests: run with `npm test` (no key, no network needed).
process.env.LOCAL_STORE = "1";
process.env.MOCK_LLM = "1";
process.env.AI_LIMIT_PER_USER = "3";

import { test } from "node:test";
import assert from "node:assert/strict";
const { default: handler } = await import("../netlify/functions/api.mjs");
const { validateParsed } = await import("../netlify/lib/llm.mjs");

const call = async (method, path, body, ip = "1.1.1.1") => {
  const res = await handler(
    new Request(`http://x${path}`, { method, body: body ? JSON.stringify(body) : undefined }),
    { ip },
  );
  return { status: res.status, body: await res.json() };
};

test("meta lists areas and items", async () => {
  const r = await call("GET", "/api/meta");
  assert.equal(r.status, 200);
  assert.ok(r.body.areas.length >= 5);
  assert.ok(r.body.items.find((i) => i.id === "sugar"));
});

test("search is sorted: in stock first, then cheapest", async () => {
  const r = await call("GET", "/api/search?area=nuseirat&item=sugar");
  assert.equal(r.status, 200);
  const res = r.body.results;
  assert.ok(res.length >= 3);
  for (let i = 1; i < res.length; i++) {
    const a = res[i - 1], b = res[i];
    if (a.inStock === b.inStock) assert.ok(a.price <= b.price);
    else assert.ok(a.inStock && !b.inStock);
  }
});

test("search rejects unknown area or item", async () => {
  assert.equal((await call("GET", "/api/search?area=x&item=sugar")).status, 400);
  assert.equal((await call("GET", "/api/search?area=nuseirat&item=gold")).status, 400);
});

test("parse returns a suggestion the user must review", async () => {
  const r = await call("POST", "/api/parse", { text: "السكر صار ب ٧ شيكل" });
  assert.equal(r.status, 200);
  assert.equal(r.body.parsed.itemId, "sugar");
  assert.equal(r.body.parsed.price, 7);
  assert.equal(r.body.needsReview, true);
});

test("parse rejects empty and too long text", async () => {
  assert.equal((await call("POST", "/api/parse", { text: "" })).status, 400);
  assert.equal((await call("POST", "/api/parse", { text: "س".repeat(201) })).status, 400);
});

test("AI calls are rate limited per user", async () => {
  const ip = "9.9.9.9";
  for (let i = 0; i < 3; i++) assert.equal((await call("POST", "/api/parse", { text: "رز 9" }, ip)).status, 200);
  assert.equal((await call("POST", "/api/parse", { text: "رز 9" }, ip)).status, 429);
});

test("validator drops invented items and absurd prices", () => {
  assert.deepEqual(validateParsed({ item_id: "gold", price: 7, in_stock: true }).issues, ["item_unknown"]);
  assert.ok(validateParsed({ item_id: "sugar", price: 9999, in_stock: true }).issues.includes("price_out_of_range"));
  assert.ok(validateParsed("not json").issues.includes("bad_json"));
  const out = validateParsed({ item_id: "oil", price: null, in_stock: false, shop_mentioned: null });
  assert.deepEqual(out.issues, []);
  assert.equal(out.parsed.inStock, false);
});

test("saving a price updates the shop and clears the sample flag", async () => {
  const r = await call("POST", "/api/prices", { shopId: "nus-1", itemId: "sugar", price: 6.5, source: "ai_confirmed" });
  assert.equal(r.status, 200);
  const p = r.body.shop.prices.find((x) => x.itemId === "sugar");
  assert.equal(p.price, 6.5);
  assert.equal(p.sample, false);
  assert.equal(p.confirmations, 1);
  const same = await call("POST", "/api/prices", { shopId: "nus-1", itemId: "sugar", price: 6.5, source: "manual" });
  assert.equal(same.body.shop.prices.find((x) => x.itemId === "sugar").confirmations, 1, "same person does not count twice");
  const other = await call("POST", "/api/prices", { shopId: "nus-1", itemId: "sugar", price: 6.5, source: "manual" }, "2.2.2.2");
  const confirmed = other.body.shop.prices.find((x) => x.itemId === "sugar");
  assert.equal(confirmed.confirmations, 2);
  assert.equal(confirmed.by, undefined, "caller ids are never returned");
});

test("saving rejects bad prices, items, shops and sources", async () => {
  assert.equal((await call("POST", "/api/prices", { shopId: "nus-1", itemId: "sugar", price: -1 })).status, 400);
  assert.equal((await call("POST", "/api/prices", { shopId: "nus-1", itemId: "gold", price: 5 })).status, 400);
  assert.equal((await call("POST", "/api/prices", { shopId: "nope", itemId: "sugar", price: 5 })).status, 404);
  assert.equal((await call("POST", "/api/prices", { shopId: "nus-1", itemId: "sugar", price: 5, source: "x" })).status, 400);
});

test("admin log is locked without the token", async () => {
  assert.equal((await call("GET", "/api/admin/ailog")).status, 401);
});

test("browser preflight (OPTIONS) is answered", async () => {
  const res = await handler(new Request("http://x/api/parse", { method: "OPTIONS" }), {});
  assert.equal(res.status, 204);
  assert.match(res.headers.get("access-control-allow-methods"), /POST/);
});

test("a price far below the area is marked suspicious and sorted after real ones", async () => {
  // One person claims sugar is 2 at nus-3 while others sell around 6.5–8.
  await call("POST", "/api/prices", { shopId: "nus-3", itemId: "sugar", price: 2, source: "manual" }, "5.5.5.5");
  const r = await call("GET", "/api/search?area=nuseirat&item=sugar");
  const fake = r.body.results.find((x) => x.shopId === "nus-3");
  assert.equal(fake.suspicious, true);
  const firstInStock = r.body.results.find((x) => x.inStock);
  assert.notEqual(firstInStock.shopId, "nus-3");
});

test("the same person cannot confirm their own fake price", async () => {
  await call("POST", "/api/prices", { shopId: "nus-3", itemId: "sugar", price: 2, source: "manual" }, "5.5.5.5");
  const r = await call("GET", "/api/search?area=nuseirat&item=sugar");
  assert.equal(r.body.results.find((x) => x.shopId === "nus-3").suspicious, true);
});

test("a second confirmation clears the suspicious flag", async () => {
  await call("POST", "/api/prices", { shopId: "nus-3", itemId: "sugar", price: 2, source: "manual" }, "6.6.6.6");
  const r = await call("GET", "/api/search?area=nuseirat&item=sugar");
  const p = r.body.results.find((x) => x.shopId === "nus-3");
  assert.equal(p.confirmations, 2);
  assert.equal(p.suspicious, false);
});
