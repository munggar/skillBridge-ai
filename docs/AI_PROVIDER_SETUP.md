# AI provider setup

CareerBridge and Skill Analysis call the provider only from Supabase Edge Functions. Initial adapter uses the OpenAI-compatible chat-completions interface.

Secrets:

| Secret | Default | Purpose |
| --- | --- | --- |
| `AI_PROVIDER` | `groq` | Provider label for usage records |
| `AI_MODEL` | `qwen/qwen3.8-27b` | Chat model ID |
| `AI_BASE_URL` | `https://api.groq.com/openai/v1` | Provider API root; HTTPS required |
| `AI_API_KEY` | unset | Private provider credential |

Set all four with `supabase secrets set` or the Dashboard. Never pass the API key through Flutter, logs or `--dart-define`.

The shared adapter limits output tokens, input sizes and request duration, retries transient network/5xx errors twice with exponential backoff, returns safe errors for 401/403/429 and records provider/model/token usage. `ai-health` checks model availability without echoing a key. Each signed-in account is limited to 15 AI requests per minute by an atomic database RPC. Provider-side limits may be lower.

Write tools only create human approval requests. The provider cannot directly mutate database rows. Switching to another OpenAI-compatible provider needs provider/model/base URL secrets; a native Gemini API requires a dedicated protocol adapter and is not claimed as supported by this initial adapter.
