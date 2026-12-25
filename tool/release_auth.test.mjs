import test from "node:test";
import assert from "node:assert/strict";
import { configuration, project, run } from "./release_auth.mjs";
const env = {
  PUBLIC_SITE_URL: "https://app.school.ac.id",
  SMTP_HOST: "smtp.school.ac.id",
  SMTP_PORT: "587",
  SMTP_USER: "test",
  SMTP_PASS: "placeholder",
  SMTP_ADMIN_EMAIL: "admin@school.ac.id",
  SMTP_SENDER_NAME: "SkillBridge AI",
  EMAILS_PER_HOUR: "30",
  SUPABASE_ACCESS_TOKEN: "fake",
};
test("No fallback to localhost or invalid sender", () => {
  for (
    const url of [
      "http://app.school.ac.id",
      "https://localhost",
      "https://127.0.0.1",
      "https://*.example.org",
      "https://user@site.id",
      "https://site.id/?code=abc",
    ]
  ) {
    assert.throws(
      () => configuration({ ...env, PUBLIC_SITE_URL: url }),
      /PUBLIC_SITE_URL/,
    );
  }
  assert.throws(() => configuration({ ...env, SMTP_PASS: "" }), /SMTP_PASS/);
});
test("Dry run and wrong target never send requests", async () => {
  let times = 0;
  const network = () => times++;
  await run(env, [], network);
  await assert.rejects(run(env, ["--apply", "wrong"], network));
  assert.equal(times, 0);
});
test("Deployment is restricted to Auth and verifies OTP templates", async () => {
  let data = { password_min_length: 12 }, calls = [];
  await run(env, ["--apply", project], (url, options) => {
    assert.equal(
      url,
      "https://api.supabase.com/v1/projects/" + project + "/config/auth",
    );
    calls.push(options.method);
    if (options.body) data = JSON.parse(options.body);
    return Promise.resolve(Response.json({ ...data, smtp_pass: "masked" }));
  });
  assert.deepEqual(calls, ["GET", "PATCH", "GET"]);
  assert.equal(data.password_min_length, 12);
  assert.equal(data.mailer_autoconfirm, false);
  assert.equal(data.mailer_otp_length, 8);
  for (const key of ["confirmation", "recovery"]) {
    assert.match(
      data["mailer_templates_" + key + "_content"],
      /\{\{ \.Token \}\}/,
    );
  }
});
test("API failure is redacted", async () => {
  await assert.rejects(
    run(
      env,
      ["--verify"],
      () => Promise.resolve(new Response("private", { status: 403 })),
    ),
    /^Error: Auth configuration HTTP 403$/,
  );
});
