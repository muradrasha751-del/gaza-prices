// Starter shops so the app is not empty on day one.
// Every seeded price is marked sample: true and the app shows it as "مثال".
// The first real update from a user replaces the sample flag.

const SHOPS = [
  ["nus-1", "بقالة أبو أحمد", "nuseirat"],
  ["nus-2", "بسطة السوق (مدخل السوق)", "nuseirat"],
  ["nus-3", "ميني ماركت النور", "nuseirat"],
  ["nus-4", "سوبرماركت البركة", "nuseirat"],
  ["dab-1", "بقالة الأمل", "deir-al-balah"],
  ["dab-2", "بسطة شارع البحر", "deir-al-balah"],
  ["mag-1", "بقالة المخيم", "maghazi"],
  ["mag-2", "ميني ماركت السلام", "maghazi"],
  ["zaw-1", "بقالة الزوايدة", "zawaida"],
  ["kyn-1", "سوبرماركت الشرق", "khan-younis"],
  ["kyn-2", "بسطة سوق خان يونس", "khan-younis"],
  ["maw-1", "بسطة المواصي", "mawasi"],
  ["rim-1", "بقالة الرمال", "rimal"],
  ["shr-1", "ميني ماركت الشيخ رضوان", "sheikh-radwan"],
];

const BASE = { sugar: 7, rice: 9, flour: 60, oil: 14, lentils: 10, tea: 12, milk: 30, eggs: 25, chickpeas: 6, salt: 3 };

// Deterministic small variation per shop so results differ but stay stable.
function vary(shopIdx, itemIdx, base) {
  const step = ((shopIdx * 7 + itemIdx * 3) % 5) - 2; // -2..2
  const p = base * (1 + step * 0.06);
  return Math.round(p * 2) / 2; // nearest half shekel
}

export function seedShops(now = Date.now()) {
  return SHOPS.map(([id, name, area], si) => {
    const prices = {};
    Object.entries(BASE).forEach(([itemId, base], ii) => {
      prices[itemId] = {
        price: vary(si, ii, base),
        inStock: (si + ii) % 6 !== 0,
        updatedAt: new Date(now - ((si * 11 + ii * 17) % 70) * 3600 * 1000).toISOString(),
        confirmations: 0,
        sample: true,
      };
    });
    return { id, name, area, prices };
  });
}
