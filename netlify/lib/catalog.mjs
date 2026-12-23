// Fixed lists the whole app shares. Keeping them on the server means the AI
// can only ever answer with an item we know, never invent a new one.

export const AREAS = [
  { id: "nuseirat", name: "النصيرات" },
  { id: "deir-al-balah", name: "دير البلح" },
  { id: "maghazi", name: "المغازي" },
  { id: "zawaida", name: "الزوايدة" },
  { id: "khan-younis", name: "خان يونس" },
  { id: "mawasi", name: "المواصي" },
  { id: "rimal", name: "الرمال" },
  { id: "sheikh-radwan", name: "الشيخ رضوان" },
];

export const ITEMS = [
  { id: "sugar", name: "سكر", unit: "كيلو", aliases: ["سكر", "السكر"] },
  { id: "rice", name: "رز", unit: "كيلو", aliases: ["رز", "الرز", "أرز", "ارز"] },
  { id: "flour", name: "طحين", unit: "كيس 25 كيلو", aliases: ["طحين", "الطحين", "كيس طحين"] },
  { id: "oil", name: "زيت", unit: "لتر", aliases: ["زيت", "الزيت", "زيت قلي"] },
  { id: "lentils", name: "عدس", unit: "كيلو", aliases: ["عدس", "العدس"] },
  { id: "tea", name: "شاي", unit: "علبة", aliases: ["شاي", "الشاي"] },
  { id: "milk", name: "حليب بودرة", unit: "علبة", aliases: ["حليب", "الحليب", "حليب بودرة"] },
  { id: "eggs", name: "بيض", unit: "طبق", aliases: ["بيض", "البيض", "طبق بيض"] },
  { id: "chickpeas", name: "حمص معلّب", unit: "علبة", aliases: ["حمص", "الحمص", "علبة حمص"] },
  { id: "salt", name: "ملح", unit: "كيلو", aliases: ["ملح", "الملح"] },
];

export const ITEM_IDS = ITEMS.map((i) => i.id);
export const itemById = (id) => ITEMS.find((i) => i.id === id) || null;
export const areaById = (id) => AREAS.find((a) => a.id === id) || null;

// Prices outside this range are rejected as typos (shekels).
export const MIN_PRICE = 0.1;
export const MAX_PRICE = 500;
