// The one AI step in the core path: turn a shopper's free Arabic text
// ("السكر صار ب 7 عند ابو احمد") into a fixed JSON shape.
// The key stays on the server (GEMINI_API_KEY env var). The app never sees it.
import { ITEMS, ITEM_IDS, itemById, MIN_PRICE, MAX_PRICE } from "./catalog.mjs";

const MODEL = process.env.GEMINI_MODEL || "gemini-3.1-flash-lite";
const TIMEOUT_MS = 8000;
export const MAX_TEXT = 200;

const SYSTEM = `You read short Arabic messages (Gaza dialect) about the price of one grocery item in a shop.
Return JSON only. Rules:
- item_id must be one of: ${ITEM_IDS.join(", ")}. If the item is not in the list or unclear, use "unknown".
- Known Arabic names: ${ITEMS.map((i) => `${i.id}=${i.aliases.join("/")}`).join("; ")}.
- price is the number in shekels (شيكل/شيقل/₪) for the usual unit. Convert Arabic-Indic digits (٧ = 7). If no clear price, null.
- If the message says the item is finished/not available (خلص، مش موجود، مقطوع), in_stock=false and price may be null.
- shop_mentioned: the shop name if the message names one, else null.
- Never guess a price that is not written in the message.`;

const SCHEMA = {
  type: "OBJECT",
  properties: {
    item_id: { type: "STRING", enum: [...ITEM_IDS, "unknown"] },
    price: { type: "NUMBER", nullable: true },
    in_stock: { type: "BOOLEAN", nullable: true },
    shop_mentioned: { type: "STRING", nullable: true },
  },
  required: ["item_id", "price", "in_stock", "shop_mentioned"],
};

// Server-side check of whatever the model returned. The model's answer is a
// suggestion: the user still confirms or corrects it on the next screen.
export function validateParsed(raw) {
  const issues = [];
  const out = { itemId: null, price: null, inStock: true, shopMentioned: null };

  if (raw && typeof raw === "object") {
    if (typeof raw.item_id === "string" && itemById(raw.item_id)) out.itemId = raw.item_id;
    else issues.push("item_unknown");

    if (raw.price === null || raw.price === undefined) {
      if (raw.in_stock !== false) issues.push("price_missing");
    } else if (typeof raw.price === "number" && Number.isFinite(raw.price) && raw.price >= MIN_PRICE && raw.price <= MAX_PRICE) {
      out.price = Math.round(raw.price * 100) / 100;
    } else {
      issues.push("price_out_of_range");
    }

    if (raw.in_stock === false) out.inStock = false;
    if (typeof raw.shop_mentioned === "string" && raw.shop_mentioned.trim()) {
      out.shopMentioned = raw.shop_mentioned.trim().slice(0, 60);
    }
  } else {
    issues.push("bad_json");
  }
  return { parsed: out, issues };
}

// Local tests only (MOCK_LLM=1): a tiny rule-based stand-in so the app can be
// exercised without a key. Production always calls the real model.
function mockModel(text) {
  const t = text.replace(/[٠-٩]/g, (d) => "٠١٢٣٤٥٦٧٨٩".indexOf(d));
  const item = ITEMS.find((i) => i.aliases.some((a) => t.includes(a)));
  const m = t.match(/(\d+(?:[.,]\d+)?)/);
  const out = /خلص|مش موجود|مقطوع/.test(t);
  return {
    json: { item_id: item ? item.id : "unknown", price: m ? Number(m[1].replace(",", ".")) : null, in_stock: !out, shop_mentioned: null },
    usage: { promptTokenCount: 0, candidatesTokenCount: 0 },
  };
}

export async function parsePriceText(text) {
  if (process.env.MOCK_LLM) return { ...mockModel(text), model: "mock" };

  const key = process.env.GEMINI_API_KEY;
  if (!key) throw Object.assign(new Error("ai_not_configured"), { status: 503 });

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  try {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
      {
        method: "POST",
        signal: controller.signal,
        headers: { "Content-Type": "application/json", "x-goog-api-key": key },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: SYSTEM }] },
          contents: [{ role: "user", parts: [{ text }] }],
          generationConfig: {
            temperature: 0,
            maxOutputTokens: 150,
            responseMimeType: "application/json",
            responseSchema: SCHEMA,
          },
        }),
      },
    );
    if (!res.ok) {
      // Shows in Netlify function logs; the user's text is not included.
      console.error("Gemini error", res.status, (await res.text()).slice(0, 300));
      throw Object.assign(new Error(`ai_http_${res.status}`), { status: 502 });
    }
    const data = await res.json();
    const raw = data?.candidates?.[0]?.content?.parts?.[0]?.text ?? "";
    let json = null;
    try { json = JSON.parse(raw); } catch { json = null; }
    return { json, usage: data?.usageMetadata ?? {}, model: MODEL };
  } catch (e) {
    if (e.name === "AbortError") throw Object.assign(new Error("ai_timeout"), { status: 504 });
    throw e;
  } finally {
    clearTimeout(timer);
  }
}
