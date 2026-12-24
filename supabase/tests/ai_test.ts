import { chatCompletion } from "../functions/_shared/ai.ts";
import { Failure } from "../functions/_shared/errors.ts";
const messages = [{ role: "user" as const, content: "JSON" }];
for (
  const [status, code, attempts] of [
    [401, "provider_credentials", 1],
    [429, "rate_limited", 1],
    [503, "provider_unavailable", 2],
    [200, "invalid_response", 2],
    [404, "model_unavailable", 1],
  ] as const
) {
  Deno.test("Groq " + status + " -> " + code, async () => {
    const original = globalThis.fetch;
    const values = {
      AI_PROVIDER: "groq",
      AI_MODEL: "fixture",
      AI_API_KEY: crypto.randomUUID(),
      AI_BASE_URL: "https://api.groq.com/openai/v1",
    };
    const old = Object.keys(values).map((k) => [k, Deno.env.get(k)] as const);
    let count = 0;
    try {
      for (const [k, v] of Object.entries(values)) Deno.env.set(k, v);
      globalThis.fetch = () => {
        count++;
        return Promise.resolve(
          Response.json({ error: { message: values.AI_API_KEY } }, { status }),
        );
      };
      try {
        await chatCompletion(messages);
        throw Error("expected failure");
      } catch (e) {
        if (
          !(e instanceof Failure) || e.code !== code ||
          e.message.includes(values.AI_API_KEY) || count !== attempts
        ) throw Error("unexpected classification or retry");
      }
    } finally {
      globalThis.fetch = original;
      for (const [k, v] of old) {
        if (v === undefined) Deno.env.delete(k);
        else Deno.env.set(k, v);
      }
    }
  });
}
