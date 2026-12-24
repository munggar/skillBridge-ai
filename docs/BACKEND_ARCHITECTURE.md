# Backend architecture

```text
Flutter screens → feature services → Supabase Flutter client → PostgREST/Auth/Storage/Realtime
                                                    └────────→ Supabase Edge Functions → Groq OpenAI-compatible API
```

Flutter owns form/presentation state. `features/backend` holds Supabase-backed service boundaries; existing local repositories remain the explicit demo implementation when `SUPABASE_URL` and the publishable key are absent. Supabase Auth persists/refreshed sessions through the official SDK. The client never receives a service-role or AI provider secret.

Edge Functions validate the bearer token with Supabase Auth. Functions using the service-role client repeat an explicit `user_id = auth user ID` constraint for each read/write because service role bypasses RLS. AI model output is untrusted: tool names are allowlisted, tool arguments are validated, and the model cannot issue SQL.

CareerBridge performs at most five model rounds per request. Read tools query only the signed-in user's rows. Write tools create idempotent `ai_action_requests` in `pending_approval`. `agent-action` conditionally claims a pending/edited row once; only then can it execute the validated operation and persist result/audit. Edits require a final explicit approval.

RLS is still the primary defense for direct Flutter data calls. Service-role credentials remain only in Supabase-managed Edge Function runtime.
