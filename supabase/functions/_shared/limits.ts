import { assertInput, Failure } from "./errors.ts";

// Cap the actual stream, including requests sent without Content-Length.
export async function readBody(req: Request) {
  if (req.method === "GET") return {};
  const max = 32000;
  if (Number(req.headers.get("content-length")) > max) {
    throw new Failure(413, "request_too_large");
  }
  const reader = req.body?.getReader();
  assertInput(reader);
  const buffer = new Uint8Array(max);
  let length = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      if (length + value.byteLength > max) {
        await reader.cancel().catch(() => {});
        throw new Failure(413, "request_too_large");
      }
      buffer.set(value, length);
      length += value.byteLength;
    }
    const body = JSON.parse(
      new TextDecoder("utf-8", { fatal: true }).decode(
        buffer.subarray(0, length),
      ),
    );
    assertInput(body && typeof body === "object" && !Array.isArray(body));
    return body as Record<string, unknown>;
  } catch (e) {
    if (e instanceof Failure) throw e;
    throw new Failure(400, "invalid_input");
  } finally {
    reader.releaseLock();
  }
}

export function validateProposal(name: string, args: Record<string, unknown>) {
  const valid = (s: unknown, n: number) =>
    typeof s === "string" && s.trim().length > 0 && s.length <= n;
  const optional = (s: unknown, n: number) =>
    s == null || (typeof s === "string" && s.length <= n);
  if (name === "generate_career_roadmap") {
    assertInput(
      valid(args.title, 160) && optional(args.summary, 2000) &&
        Array.isArray(args.milestones) && args.milestones.length > 0 &&
        args.milestones.length <= 20 &&
        args.milestones.every((m) =>
          valid(m?.title, 160) && optional(m?.description, 1000)
        ),
      "invalid_action",
    );
  } else if (name === "create_application_draft") {
    assertInput(valid(args.cover_letter, 6000), "invalid_action");
  } else if (name === "update_application_status") {
    assertInput(
      (args.status === "ready_to_submit" || args.status === "withdrawn") &&
        optional(args.note, 1000),
      "invalid_action",
    );
  }
}

// Share a successful provider probe only within this worker. No chat data is cached.
export function cacheProbe<T>(probe: () => Promise<T>, ttl = 60000) {
  let inflight: Promise<T> | undefined;
  let expires = 0;
  return () => {
    if (!inflight || Date.now() >= expires) {
      expires = Infinity;
      inflight = probe().then((v) => {
        expires = Date.now() + ttl;
        return v;
      }, (e) => {
        inflight = undefined;
        throw e;
      });
    }
    return inflight;
  };
}
