# Privacy checklist

| Check | Status | How |
|---|---|---|
| Collect less | Done | No accounts, no names, no phone numbers, no location. Only area (chosen by the user, kept on the phone), item, price, stock, time. |
| No IDs "just in case" | Done | Nothing personal is stored. Rate limits use a one-way hash of the IP, kept per day only. To count confirmations from different people, each price keeps up to 20 one-way hashes (never shown, replaced when the price changes). |
| Tell users | Done | The update screen says the sentence is sent to an AI service (Google Gemini) and not to write names or numbers. |
| What goes to the AI provider | Done | Only the short sentence the user typed (max 200 characters). Shop and user details are not sent. |
| AI log | Done | Stores model, time, token counts and validation issues. Never the user's text. |
| Lock storage | Done | Data is in Netlify Blobs, reachable only through our `/api` routes, which validate every write. No public database rules to get wrong. |
| Keys | Done | Gemini key and admin token are Netlify environment variables, not in the app or Git. `.env` is in `.gitignore`. |
| Spending limit | Team to set | Daily caps in code + a budget alert/cap with the provider. |
| Separate dev data | Done | Local runs use an in-memory store and a fake AI (`npm run dev`); production data is only on Netlify. |
| Label AI output | Done | "اقتراح من الذكاء الاصطناعي – راجعه قبل الحفظ". Nothing is saved without the user's tap. |
| Sample data marked | Done | Starter prices show "مثال" until a real user updates them. |
| AI agent access | Done | No AI tool was given the production key or real user data. |
