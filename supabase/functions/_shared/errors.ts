export class Failure extends Error {
  constructor(public status: number, public code: string) {
    super(code);
  }
}
export function assertInput(ok: unknown, code = "invalid_input"): asserts ok {
  if (!ok) throw new Failure(400, code);
}
export function uuid(v: unknown) {
  return typeof v === "string" &&
    /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(v);
}
