# Gaza Prices (أسعار غزة) – MVP

Find the cheapest up-to-date price of essential goods at shops near you in Gaza.
Shoppers update prices after they buy; an AI step turns a short Arabic message
("السكر صار ب 7 شيكل") into a price the shopper confirms before it is saved.

**Team:** Tala Raed Dawood (220230408), Rasha Samih Murad (420255197) – ITCS 4207, UCAS.

## Core path
Choose area → search item → nearby shops sorted cheapest first (with update time)
→ open shop → write what you saw → AI suggestion → confirm or correct → saved.

## Structure
| Folder | What |
|---|---|
| `app/` | Flutter app (Android). MVVM: `core/`, `data/`, `presentation/` |
| `netlify/functions/api.mjs` | The only server: all `/api/*` routes |
| `netlify/lib/` | Catalog, storage (Netlify Blobs), AI call + validation |
| `docs/` | LLM integration note, privacy checklist, backlog, AI test set |
| `scripts/` | Server tests, local server, AI test runner |

## Run locally
```bash
npm install
npm test                 # server tests (no key needed)
npm run dev              # API on http://localhost:8888 with a fake AI
cd app && flutter test   # app tests
flutter run --dart-define=API_BASE=http://10.0.2.2:8888   # Android emulator -> local API
```

## Deploy (Netlify)
1. Netlify → Add new site → Import from GitHub → this repo. No build command needed.
2. Site name: `gaza-prices-app` (the app calls `https://gaza-prices-app.netlify.app`).
3. Site configuration → Environment variables:
   - `GEMINI_API_KEY` – from Google AI Studio (never commit it)
   - `ADMIN_TOKEN` – any long random text (to read the AI cost log)
   - `HASH_SALT` – any random text
   - optional: `GEMINI_MODEL`, `AI_LIMIT_PER_USER` (30), `AI_LIMIT_TOTAL` (1000)
4. Check: `https://gaza-prices-app.netlify.app/api/meta`
5. AI test set: `API=https://gaza-prices-app.netlify.app npm run ai-test`

## Build the APK
```bash
cd app && flutter build apk --release --split-per-abi
```
