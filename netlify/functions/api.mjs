// One Netlify Function serves every /api/* route of the app.
//   GET  /api/meta                      areas + items
//   GET  /api/search?area=..&item=..    shops in the area, cheapest first
//   GET  /api/shops/:id                 one shop with all its prices
//   POST /api/parse   {text}            AI step: free text -> suggested JSON
//   POST /api/prices  {shopId,itemId,price,inStock,source}  save (user-confirmed)
//   GET  /api/admin/ailog?day=YYYY-MM-DD   (needs ADMIN_TOKEN) cost/accuracy log
import { createHash } from "node:crypto";
import { AREAS, ITEMS, itemById, areaById, MIN_PRICE, MAX_PRICE } from "../lib/catalog.mjs";
import { loadShops, saveShops, bumpCounter, logAiCall, readAiLog } from "../lib/store.mjs";
import { parsePriceText, validateParsed, MAX_TEXT } from "../lib/llm.mjs";

// Spending and abuse limits (per day). Change with env vars, not code.
const AI_PER_USER = Number(process.env.AI_LIMIT_PER_USER || 30);
const AI_TOTAL = Number(process.env.AI_LIMIT_TOTAL || 1000);
const WRITES_PER_USER = Number(process.env.WRITE_LIMIT_PER_USER || 60);

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

const json = (status, body) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" },
  });

const fail = (status, code) => json(status, { error: code });

function callerId(req, context) {
  const ip = context?.ip || req.headers.get("x-nf-client-connection-ip") || "local";
  return createHash("sha256").update(ip + (process.env.HASH_SALT || "gp")).digest("hex").slice(0, 16);
}

function publicShop(shop) {
  return {
    id: shop.id,
    name: shop.name,
    area: shop.area,
    prices: Object.entries(shop.prices).map(([itemId, { by, ...p }]) => ({ itemId, ...p })),
  };
}

// Protection against fake prices ("السكر صار ب 2"): a price far below what
// other shops in the area charge is shown as "not confirmed" and is never
// recommended as the cheapest until a second person confirms it.
export const SUSPICIOUS_RATIO = 0.5;

export function markSuspicious(rows) {
  return rows.map((row) => {
    const others = rows
      .filter((o) => o.shopId !== row.shopId && o.inStock && typeof o.price === "number")
      .map((o) => o.price)
      .sort((a, b) => a - b);
    let suspicious = false;
    if (row.inStock && typeof row.price === "number" && others.length >= 2 && (row.confirmations || 0) < 2) {
      const mid = others[Math.floor(others.length / 2)];
      suspicious = row.price < mid * SUSPICIOUS_RATIO;
    }
    return { ...row, suspicious };
  });
}

async function readBody(req) {
  try {
    const text = await req.text();
    if (text.length > 2000) return null;
    return JSON.parse(text);
  } catch {
    return null;
  }
}

export default async (req, context) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });
  const url = new URL(req.url);
  const path = url.pathname.replace(/^\/(\.netlify\/functions\/api|api)/, "") || "/";

  try {
    if (req.method === "GET" && path === "/meta") {
      return json(200, { areas: AREAS, items: ITEMS.map(({ id, name, unit }) => ({ id, name, unit })) });
    }

    if (req.method === "GET" && path === "/search") {
      const area = url.searchParams.get("area");
      const itemId = url.searchParams.get("item");
      if (!areaById(area) || !itemById(itemId)) return fail(400, "bad_query");
      const shops = await loadShops();
      const rows = shops
        .filter((s) => s.area === area && s.prices[itemId])
        .map((s) => {
          const { by, ...p } = s.prices[itemId];
          return { shopId: s.id, shopName: s.name, itemId, ...p };
        });
      const results = markSuspicious(rows).sort((a, b) =>
        a.inStock !== b.inStock ? (a.inStock ? -1 : 1)
        : a.suspicious !== b.suspicious ? (a.suspicious ? 1 : -1)
        : a.price - b.price);
      return json(200, { area, itemId, results });
    }

    const shopMatch = path.match(/^\/shops\/([\w-]{1,20})$/);
    if (req.method === "GET" && shopMatch) {
      const shop = (await loadShops()).find((s) => s.id === shopMatch[1]);
      return shop ? json(200, publicShop(shop)) : fail(404, "shop_not_found");
    }

    if (req.method === "POST" && path === "/parse") {
      const body = await readBody(req);
      const text = typeof body?.text === "string" ? body.text.trim() : "";
      if (!text || text.length > MAX_TEXT) return fail(400, "bad_text");

      const who = callerId(req, context);
      if (!(await bumpCounter(`ai:${who}`, AI_PER_USER))) return fail(429, "ai_limit_user");
      if (!(await bumpCounter("ai:all", AI_TOTAL))) return fail(429, "ai_limit_total");

      const started = Date.now();
      try {
        const { json: raw, usage, model } = await parsePriceText(text);
        const { parsed, issues } = validateParsed(raw);
        await logAiCall({
          model,
          ms: Date.now() - started,
          inTokens: usage.promptTokenCount ?? 0,
          outTokens: usage.candidatesTokenCount ?? 0,
          issues,
        });
        return json(200, {
          parsed,
          issues,
          needsReview: true,
          label: "اقتراح من الذكاء الاصطناعي – راجعه قبل الحفظ",
          usage: { model, inTokens: usage.promptTokenCount ?? 0, outTokens: usage.candidatesTokenCount ?? 0 },
        });
      } catch (e) {
        await logAiCall({ model: "error", ms: Date.now() - started, error: e.message });
        return fail(e.status || 502, e.message || "ai_failed");
      }
    }

    if (req.method === "POST" && path === "/prices") {
      const body = await readBody(req);
      if (!body) return fail(400, "bad_body");
      const { shopId, itemId, inStock = true, source = "manual" } = body;
      const price = body.price === null || body.price === undefined ? null : Number(body.price);
      if (!itemById(itemId)) return fail(400, "bad_item");
      if (inStock !== false && !(Number.isFinite(price) && price >= MIN_PRICE && price <= MAX_PRICE)) {
        return fail(400, "bad_price");
      }
      if (!["manual", "ai_confirmed", "ai_corrected"].includes(source)) return fail(400, "bad_source");

      const who = callerId(req, context);
      if (!(await bumpCounter(`w:${who}`, WRITES_PER_USER))) return fail(429, "write_limit_user");

      const shops = await loadShops();
      const shop = shops.find((s) => s.id === shopId);
      if (!shop) return fail(404, "shop_not_found");

      const old = shop.prices[itemId];
      const newPrice = inStock === false ? old?.price ?? null : Math.round(price * 100) / 100;
      const same = old && !old.sample && old.price === newPrice && old.inStock === (inStock !== false);
      // Only different people count as confirmations (hashed caller ids, never shown).
      const by = same ? [...new Set([...(old.by || []), who])].slice(-20) : [who];
      shop.prices[itemId] = {
        price: newPrice,
        inStock: inStock !== false,
        updatedAt: new Date().toISOString(),
        confirmations: by.length,
        by,
        sample: false,
        source,
      };
      await saveShops(shops);
      return json(200, { ok: true, shop: publicShop(shop) });
    }

    if (req.method === "GET" && path === "/admin/ailog") {
      const token = process.env.ADMIN_TOKEN;
      if (!token || req.headers.get("authorization") !== `Bearer ${token}`) return fail(401, "unauthorized");
      const day = url.searchParams.get("day") || new Date().toISOString().slice(0, 10);
      return json(200, { day, calls: await readAiLog(day) });
    }

    return fail(404, "not_found");
  } catch (e) {
    console.error(e);
    return fail(500, "server_error");
  }
};

export const config = { path: "/api/*" };
