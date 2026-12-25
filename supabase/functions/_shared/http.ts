import { createClient } from "npm:@supabase/supabase-js@2.57.4";
import { Failure } from "./errors.ts";
import { readBody } from "./limits.ts";
const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, idempotency-key",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};
function clients(token: string) {
  const url = Deno.env.get("SUPABASE_URL")!,
    options = { auth: { persistSession: false, autoRefreshToken: false } };
  return {
    admin: createClient(
      url,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      options,
    ),
    scoped: createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
      ...options,
      global: { headers: { Authorization: token } },
    }),
  };
}
type Context = ReturnType<typeof clients> & {
  uid: string;
  body: Record<string, unknown>;
  log: (tool: string, result: string) => void;
};
export function serve(
  name: string,
  ai: boolean,
  handler: (c: Context) => Promise<unknown>,
) {
  Deno.serve(async (req) => {
    if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
    const start = performance.now(), request_id = crypto.randomUUID();
    let uid: string | undefined;
    const log = (tool: string, result: string, status?: number) =>
      console.log(
        JSON.stringify({
          function: name,
          request_id,
          tool,
          result,
          status,
          ms: Math.round(performance.now() - start),
          provider: ai ? "groq" : undefined,
        }),
      );
    const send = (data: unknown, status: number) =>
      Response.json(data, {
        status,
        headers: {
          ...cors,
          "x-request-id": request_id,
          "Cache-Control": "private, no-store",
          ...(status === 429 ? { "Retry-After": "60" } : {}),
        },
      });
    try {
      if (
        req.method !== "POST" && !(name === "ai-health" && req.method === "GET")
      ) throw new Failure(405, "method_not_allowed");
      const token = req.headers.get("Authorization") ?? "";
      if (!token.startsWith("Bearer ")) throw new Failure(401, "unauthorized");
      const db = clients(token);
      const { data: { user }, error } = await db.scoped.auth.getUser(
        token.substring(7),
      );
      if (error || !user) throw new Failure(401, "unauthorized");
      uid = user.id;
      const body = await readBody(req);
      if (ai) {
        const { data } = await db.admin.rpc("consume_ai_rate_limit", {
          p_user_id: uid,
        }).throwOnError();
        if (data !== true) throw new Failure(429, "rate_limited");
      }
      const out = await handler({ ...db, uid, body, log });
      log("", "ok", 200);
      return send(out, 200);
    } catch (e) {
      const dbError = e as { message?: string; code?: string };
      const code = dbError.message ?? "";
      const err = e instanceof Failure ? e : [
          "not_found",
          "invalid_action",
          "invalid_analysis",
          "resume_required",
          "transition_conflict",
          "goal_changed",
          "evidence_required",
        ].includes(code)
        ? new Failure(
          code === "not_found"
            ? 404
            : code === "transition_conflict" || code === "goal_changed"
            ? 409
            : 422,
          code,
        )
        : new Failure(500, dbError.code ? "database_error" : "request_failed");
      log("", err.code, err.status);
      return send(
        { error: { code: err.code, request_id }, healthy: false },
        err.status,
      );
    }
  });
}
