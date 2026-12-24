# Security controls and deployment notes

- Flutter receives only project URL and Supabase publishable/anon key. Never place service-role or Groq credentials in Flutter, `.env.local`, logs or checked-in files.
- RLS is enabled for every user data table. Admin role checks read only `auth.jwt()->app_metadata->>'role'`, which users cannot update through ordinary Auth user metadata APIs.
- Edge Functions call `auth.getUser()` on bearer tokens before use. The service-role client's RLS bypass is paired with explicit user filters and allowlisted operations.
- CareerBridge cannot run arbitrary SQL. A bounded tool loop uses fixed queries and validates AI-proposed values. Mutations remain pending until a user calls the approval function.
- Action requests expire after 24 hours and have unique user/idempotency keys. A conditional state transition prevents simultaneous duplicate execution.
- Document bucket is private. File path starts with the verified Auth UID. Signed URLs are short-lived. MIME, file size and filename are validated in Flutter; production uploads should also use server-side scanning before external sharing.
- AI calls have an atomic per-user rate limit, timeouts, bounded retry, input/output limits and safe provider errors. Add abuse monitoring, provider budget caps, alerting and a stricter edge-level network policy before public launch.
- Notifications are user-scoped and persisted. Realtime channels do not replace RLS.

This repository has not yet been deployed against a Supabase project. Run the migration/RLS test and review project-specific Auth redirect, CORS, rate limits, backups, retention and legal privacy requirements before launch.
