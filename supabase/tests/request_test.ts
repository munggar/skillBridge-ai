import {
  cacheProbe,
  readBody,
  validateProposal,
} from "../functions/_shared/limits.ts";
import { Failure } from "../functions/_shared/errors.ts";
function check(ok: boolean) {
  if (!ok) throw Error("unexpected result");
}
async function fails(task: () => unknown, status: number) {
  try {
    await task();
  } catch (e) {
    check(e instanceof Failure && e.status === status);
    return;
  }
  throw Error("expected rejection");
}
Deno.test("malformed and oversized inputs including multibyte bodies", async () => {
  const req = (body: string) =>
    new Request("https://example.invalid", { method: "POST", body });
  for (const s of ["[]", "null", "{", ""]) {
    await fails(() => readBody(req(s)), 400);
  }
  const bytes = req(JSON.stringify({ v: "é".repeat(17000) }));
  bytes.headers.delete("Content-Length");
  await fails(() => readBody(bytes), 413);
  const forged = req("{}");
  forged.headers.set("Content-Length", "50000");
  await fails(() => readBody(forged), 413);
  check((await readBody(req('{"name":"Rina"}'))).name === "Rina");
});
Deno.test("invalid agent proposals stay out of the review inbox", async () => {
  const roadmap = (steps: unknown) =>
    validateProposal("generate_career_roadmap", {
      title: "Design",
      milestones: steps,
    });
  for (
    const s of [[], [{}], [{ title: 42 }], [{ title: " " }], [{
      title: "A",
      description: {},
    }]]
  ) await fails(() => roadmap(s), 400);
  roadmap([{ title: "Layout", description: "Build one page" }]);
  await fails(
    () =>
      validateProposal("update_application_status", { status: "submitted" }),
    400,
  );
  await fails(
    () => validateProposal("create_application_draft", { cover_letter: " " }),
    400,
  );
});
Deno.test("health probe coalesces concurrent calls, forgets failures and expires", async () => {
  let calls = 0;
  const probe = cacheProbe(
    () =>
      ++calls === 1
        ? Promise.reject(new Failure(503, "down"))
        : Promise.resolve(true),
    25,
  );
  await fails(probe, 503);
  check((await Promise.all([probe(), probe(), probe()])).every(Boolean));
  check(calls === 2);
  await new Promise((r) => setTimeout(r, 40));
  await probe();
  check(calls === 3);
});
