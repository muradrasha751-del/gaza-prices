# Backlog after Sprint 2 (Week 9)

## Done (working in the build)
| Story | MoSCoW |
|---|---|
| Choose my area so I only see shops I can walk to (remembered on the phone) | Must |
| Search an item and see nearby prices, cheapest first | Must |
| See when each price was updated (green / amber / red) | Must |
| Confirm or update a price after I visit a shop (AI step + confirm) | Must |
| See if an item is in stock | Should |
| Open a shop page with all its prices | Should |
| Protect against fake prices: a price far below the area is shown "غير مؤكد" and never recommended until a second person confirms it; one person cannot confirm twice | Must (added after team review: "someone could post that sugar is 2 shekels") |

## Moved (next sprint)
| Story | Why |
|---|---|
| Shopping list total at the cheapest shops | Core path first; no tester asked for it yet |
| Call the shop from the app | Needs shop phone numbers and their consent |
| Shop owner updates prices himself (with shoppers confirming) | Raised in team review. Needs an owner login and ties to the paid Featured page; next sprint after Week 10 tests |

## Cut (for now)
| Story | Why |
|---|---|
| Featured page and payments for shops | Smoke test (Week 6) still running |
| Firebase Firestore | Replaced by one Netlify server + Blobs: one place for keys, rules and data |
| Delivery and ordering | Different job; no interview asked for it |
| Voice notes to AI | Text first; voice adds cost and privacy risk |
