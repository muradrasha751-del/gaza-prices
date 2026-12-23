// Data lives in Netlify Blobs. Nothing is public: the app can only read and
// write through our own /api routes, which validate every request.
// LOCAL_STORE=1 swaps in an in-memory store for local tests.
import { seedShops } from "./seed.mjs";

let memory = null;

async function openStore() {
  if (process.env.LOCAL_STORE) {
    memory ??= new Map();
    return {
      get: async (key) => (memory.has(key) ? structuredClone(memory.get(key)) : null),
      setJSON: async (key, value) => void memory.set(key, structuredClone(value)),
    };
  }
  const { getStore } = await import("@netlify/blobs");
  const store = getStore({ name: "gaza-prices", consistency: "strong" });
  return {
    get: (key) => store.get(key, { type: "json" }),
    setJSON: (key, value) => store.setJSON(key, value),
  };
}

export async function loadShops() {
  const store = await openStore();
  let shops = await store.get("shops");
  if (!shops) {
    shops = seedShops();
    await store.setJSON("shops", shops);
  }
  return shops;
}

export async function saveShops(shops) {
  const store = await openStore();
  await store.setJSON("shops", shops);
}

// Daily counters for rate and spending limits. Keys hold no personal data:
// the caller is a one-way hash of the IP address.
export async function bumpCounter(name, limit) {
  const store = await openStore();
  const day = new Date().toISOString().slice(0, 10);
  const key = `count:${day}:${name}`;
  const current = (await store.get(key)) ?? 0;
  if (current >= limit) return false;
  await store.setJSON(key, current + 1);
  return true;
}

// Append one line per AI call so the team can check cost and accuracy.
// Stores token counts and outcome only, never the user's text.
export async function logAiCall(entry) {
  const store = await openStore();
  const day = new Date().toISOString().slice(0, 10);
  const key = `ailog:${day}`;
  const log = (await store.get(key)) ?? [];
  log.push({ at: new Date().toISOString(), ...entry });
  await store.setJSON(key, log.slice(-500));
}

export async function readAiLog(day) {
  const store = await openStore();
  return (await store.get(`ailog:${day}`)) ?? [];
}
