import { serve } from "../_shared/http.ts";
import { chatCompletion } from "../_shared/ai.ts";
import { Failure } from "../_shared/errors.ts";
import { cacheProbe } from "../_shared/limits.ts";
const check = cacheProbe(async () => {
  const { provider, model, payload } = await chatCompletion(
    [{
      role: "user",
      content: 'Respond only with the JSON object {"ok":true}.',
    }],
    undefined,
    512,
  );
  try {
    if (JSON.parse(payload.choices[0].message.content)?.ok === true) {
      return { healthy: true, provider, model };
    }
  } catch { /* invalid JSON */ }
  throw new Failure(502, "invalid_response");
});
serve("ai-health", true, check);
