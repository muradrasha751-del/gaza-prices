# LLM integration note

**AI step in the core path:** after buying, the shopper writes what they saw in their
own words (e.g. "السكر صار ب ٧ شيكل"). The model returns the item, price and stock
status as JSON. The app shows it as an AI suggestion; the shopper confirms or
corrects it before anything is saved.

## Architecture
App → our server (`/api/parse`, Netlify Function) → Google Gemini API.
- The API key is a server secret (`GEMINI_API_KEY` on Netlify). It is not in the app or the repo.
- The app never calls Gemini directly.

## Output
- Fixed JSON schema (`responseSchema`): `item_id` (enum of our 10 items or `unknown`),
  `price` (number or null), `in_stock` (bool), `shop_mentioned` (string or null).
- `temperature: 0`, max 150 output tokens.
- Server validation before use (`validateParsed`): unknown items are dropped, prices
  outside 0.1–500 ₪ are rejected, bad JSON becomes an issue, not a crash.
- The user always confirms or corrects. Saves record the source:
  `ai_confirmed`, `ai_corrected` or `manual`, so we can measure how often the AI was right.

## Limits and failure
- Timeout 8 s → the app says so and offers manual entry.
- Per user: 30 AI calls/day (hashed IP). Whole app: 1000 AI calls/day.
- If the key is missing or the limit is reached, the app falls back to manual entry.
- Set a spending cap in Google AI Studio / Cloud billing as well.

## Quality
- Test set: `docs/ai-test-set.json` (15 cases, to be extended with real tester messages).
- Run: `API=<site> npm run ai-test` → prints `N of M correct` and average tokens.
- Re-run on every change to the prompt, schema or model.

## Cost (fill with real numbers after the first run)
- Model: `gemini-3.1-flash-lite` (set with `GEMINI_MODEL`). Price checked on 23 Dec 2026 at
  aistudio.google.com/docs/pricing: $0.25 per 1M input tokens, $1.50 per 1M output tokens
  (free tier available for development). Prices change: re-check and write the date.
- Per call = input tokens × input price + output tokens × output price.
- Per active user = cost per call × calls per month.
