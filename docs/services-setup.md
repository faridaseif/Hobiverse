# Setting up the AI, push and confirmation page

The AI migration was applied on 2026-12-28. Nothing else here has been applied or deployed
yet. The app works without all of it: the AI
buttons say that the AI isn't available, no push is sent, and email links behave as before.
Each part can be done on its own. Never put a key marked **secret** in `.env` or in git.

Commands need the Supabase CLI, signed in by someone with access to the project
(`npx supabase login`). Only an organization **owner or administrator** can add secrets. `REF` is the part of the project's address before `.supabase.co`.

## 1. AI: translation, hobby finder, kit planner
1. Done: `supabase/migrations/20261229000000_ai_features.sql` is applied and recorded in the
   migration history. Don't run it again.
2. At https://console.groq.com make a free account and an API key. Stay on the **Free** plan:
   no payment method. **Secret.** Store it in the dashboard: Edge Functions > Secrets, name
   `GROQ_API_KEY`. Typing it in a terminal would leave it in the command history.
3. `npx.cmd supabase functions deploy ai --project-ref REF --use-api`
4. Check it with real answers, in both languages: `flutter test --no-pub test_live_ai`
   (uses about 6 of the day's requests).

The model is `openai/gpt-oss-120b`, set in `supabase/functions/ai/groq.ts`. Groq gives about 10
requests and 8,000 tokens a minute, and 100 requests a day, for the whole app; past that the
app says to try later. Our own limits are at the top of `supabase/functions/ai/index.ts`: per
person and day 60 new translations, 10 hobby searches and 10 kits, and 100 requests for everyone
together. A saved translation costs nothing until its text is edited.

## 2. Confirmation page
1. `dart tool/confirm_page.dart` writes `build/confirm_page`.
2. Cloudflare dashboard > Workers & Pages > Create > Pages > Upload assets: drop in that
   folder. Note the address, for example `https://hobiverse-confirm.pages.dev`.
3. Supabase > Authentication > Emails > SMTP settings: connect an email provider. Turn off
   its **click tracking**, which rewrites links. The password is **secret**.
4. Supabase > Authentication > Emails > Confirm signup: paste `confirm_page/email_template.html`
   with that address in place of `PAGE-ADDRESS`, and its subject.
5. Supabase > Authentication > URL Configuration: Site URL = the page's address. Keep
   **Confirm email** on.

Do 3 before 4: without a provider only the project's own team gets emails.

## 3. Push and event reminders (Android)
1. Firebase console: new project > add an Android app with the package name
   `com.hobiverse.hobiverse`. Skip `google-services.json`; copy the four values to `.env`:
   | `.env` | In google-services.json |
   |---|---|
   | `FIREBASE_PROJECT_ID` | `project_id` |
   | `FIREBASE_APP_ID` | `mobilesdk_app_id` |
   | `FIREBASE_API_KEY` | `current_key` |
   | `FIREBASE_SENDER_ID` | `project_number` |
2. Google Cloud console, same project: a service account with only the role *Firebase Cloud
   Messaging API Admin*, and a JSON key for it. **Secret.**
3. Supabase > Database > Extensions: turn on `pg_net` and `pg_cron`.
4. Run `supabase/migrations/20261230000000_push_notifications.sql` in the SQL editor, and add
   its row to `supabase_migrations.schema_migrations` (version, name) in the same run.
   **First** share the app version that knows the new `event_reminder` type: older versions
   can't show their notifications list once someone receives a reminder.
5. Make a long random text as the push secret, then
   `npx supabase secrets set --project-ref REF PUSH_SECRET=... FIREBASE_SERVICE_ACCOUNT='{...}'`
6. `npx supabase functions deploy push --project-ref REF --use-api --no-verify-jwt`
   (the function checks the push secret itself).
7. Supabase > Database > Vault: add `push_url`
   (`https://REF.supabase.co/functions/v1/push`) and `push_secret` (the same text).

## Undo
- AI: `npx supabase functions delete ai`. The two tables can stay.
- Push: delete the two Vault secrets. Notifications keep working inside the app.
- Email: "Reset template" in Supabase brings back the old link.
