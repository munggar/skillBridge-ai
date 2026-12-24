import { Failure } from "./errors.ts";
export type ChatMessage = {
  role: "user" | "assistant" | "system" | "tool";
  content: string | null;
  tool_calls?: unknown[];
  tool_call_id?: string;
};
export function aiConfig() {
  const apiKey = Deno.env.get("AI_API_KEY")?.trim(),
    provider = Deno.env.get("AI_PROVIDER")?.trim().toLowerCase() || "groq",
    model = Deno.env.get("AI_MODEL")?.trim();
  const baseUrl =
    (Deno.env.get("AI_BASE_URL")?.trim() || "https://api.groq.com/openai/v1")
      .replace(/\/+$/, "").replace(/\/chat\/completions$/, "");
  if (!apiKey) throw new Failure(503, "key_missing");
  if (
    provider !== "groq" || !model ||
    !/^https:\/\/api\.groq\.com(\/openai\/v1)?$/.test(baseUrl)
  ) throw new Failure(503, "provider_config");
  return { apiKey, provider, model, baseUrl: "https://api.groq.com/openai/v1" };
}
export async function chatCompletion(
  messages: ChatMessage[],
  tools?: unknown[],
  maxTokens = 1600,
  force?: string,
) {
  const { apiKey, provider, model, baseUrl } = aiConfig();
  const body = JSON.stringify({
    model,
    messages,
    temperature: 0.2,
    max_completion_tokens: maxTokens,
    ...(tools
      ? {
        tools,
        tool_choice: force
          ? { type: "function", function: { name: force } }
          : "auto",
      }
      : { response_format: { type: "json_object" } }),
  });
  for (let attempt = 0; attempt < 2; attempt++) {
    try {
      const r = await fetch(baseUrl + "/chat/completions", {
        method: "POST",
        redirect: "error",
        headers: {
          Authorization: "Bearer " + apiKey,
          "Content-Type": "application/json",
        },
        body,
        signal: AbortSignal.timeout(25000),
      });
      const payload = await r.json().catch(() => null);
      if (r.status === 429) throw new Failure(429, "rate_limited");
      if ([401, 403].includes(r.status)) {
        throw new Failure(502, "provider_credentials");
      }
      if (r.status >= 500) throw new Failure(503, "provider_unavailable");
      if (!r.ok) {
        throw new Failure(
          502,
          r.status === 404 || payload?.error?.code === "model_not_found"
            ? "model_unavailable"
            : payload?.error?.code === "tool_use_failed"
            ? "tool_invalid"
            : "provider_rejected",
        );
      }
      const choice = payload?.choices?.[0], msg = choice?.message;
      if (
        !msg || choice.finish_reason === "length" ||
        (!msg.tool_calls?.length &&
          !(typeof msg.content === "string" && msg.content.trim()))
      ) throw new Failure(502, "invalid_response");
      return { provider, model, payload };
    } catch (e) {
      const err = e instanceof Failure
        ? e
        : new Failure(503, "provider_unavailable");
      if (
        attempt ||
        !["provider_unavailable", "tool_invalid", "invalid_response"].includes(
          err.code,
        )
      ) throw err;
      await new Promise((r) => setTimeout(r, 400));
    }
  }
  throw new Failure(503, "provider_unavailable");
}
