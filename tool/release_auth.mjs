// Run only on the operator's machine or in CI. Never bundled with Flutter.
import { readFileSync } from "node:fs";
import { isIP } from "node:net";
import { pathToFileURL } from "node:url";
export const project = "ljiugudlxckokjokgsag";
const endpoint = "https://api.supabase.com/v1/projects/" + project +
  "/config/auth";
function template(name) {
  return readFileSync(
    new URL("../supabase/templates/" + name + ".html", import.meta.url),
    "utf8",
  );
}
function publicHost(host) {
  return Boolean(
    host && !isIP(host) && host.length <= 253 && host.includes(".") &&
      host.split(".").every((part) =>
        /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/i.test(part)
      ) &&
      !/(^|\.)(localhost|local|internal|test|example|invalid|example\.(org|com|net))$/i
        .test(host),
  );
}
export function configuration(env) {
  const errors = [];
  let site;
  try {
    site = new URL(env.PUBLIC_SITE_URL);
  } catch { /* reported below */ }
  if (
    !site || site.protocol !== "https:" || !publicHost(site.hostname) ||
    site.port || site.pathname !== "/" || site.search || site.hash ||
    site.username || site.password
  ) errors.push("PUBLIC_SITE_URL");
  if (!publicHost(env.SMTP_HOST)) errors.push("SMTP_HOST");
  if (!["465", "587", "2525"].includes(env.SMTP_PORT)) errors.push("SMTP_PORT");
  for (const key of ["SMTP_USER", "SMTP_PASS", "SMTP_SENDER_NAME"]) {
    if (!env[key]?.trim() || /[\r\n]/.test(env[key])) errors.push(key);
  }
  const address = env.SMTP_ADMIN_EMAIL ?? "";
  if (
    !/^[^@\s]+@[^@\s]+$/.test(address) || !publicHost(address.split("@")[1])
  ) errors.push("SMTP_ADMIN_EMAIL");
  const quota = Number(env.EMAILS_PER_HOUR);
  if (!Number.isSafeInteger(quota) || quota < 1) errors.push("EMAILS_PER_HOUR");
  if (errors.length) {
    throw Error("Missing or invalid settings: " + errors.join(", "));
  }
  return {
    site_url: site.origin,
    uri_allow_list: site.origin + "/",
    disable_signup: false,
    external_email_enabled: true,
    mailer_autoconfirm: false,
    mailer_secure_email_change_enabled: true,
    mailer_otp_length: 8,
    password_min_length: 8,
    smtp_host: env.SMTP_HOST,
    smtp_port: env.SMTP_PORT,
    smtp_user: env.SMTP_USER,
    smtp_pass: env.SMTP_PASS,
    smtp_admin_email: address,
    smtp_sender_name: env.SMTP_SENDER_NAME,
    rate_limit_email_sent: quota,
    mailer_subjects_confirmation: "Verifikasi akun SkillBridge AI",
    mailer_templates_confirmation_content: template("confirmation"),
    mailer_subjects_recovery: "Pulihkan akun SkillBridge AI",
    mailer_templates_recovery_content: template("recovery"),
  };
}
export async function run(env, args, request = fetch) {
  const config = configuration(env);
  if (args.length === 0 || args.join(" ") === "--check") {
    return "Configuration validated locally. Nothing deployed.";
  }
  const apply = args.join(" ") === "--apply " + project;
  if (!apply && args.join(" ") !== "--verify") {
    throw Error("Use --check, --verify or --apply PROJECT_REF.");
  }
  if (!env.SUPABASE_ACCESS_TOKEN?.trim()) {
    throw Error("SUPABASE_ACCESS_TOKEN is required in server environment.");
  }
  async function auth(patch) {
    let response;
    try {
      response = await request(endpoint, {
        method: patch ? "PATCH" : "GET",
        redirect: "error",
        signal: AbortSignal.timeout(20000),
        headers: {
          "Content-Type": "application/json",
          Authorization: "Bearer " + env.SUPABASE_ACCESS_TOKEN,
        },
        body: patch ? JSON.stringify(patch) : undefined,
      });
    } catch {
      throw Error(
        "Auth API unavailable. Verify the remote configuration before retrying.",
      );
    }
    if (!response.ok) throw Error("Auth configuration HTTP " + response.status);
    if (!patch) {
      return response.json().catch(() => {
        throw Error("Invalid Auth response");
      });
    }
  }
  const current = await auth();
  if (apply) {
    if (current.hook_send_email_enabled) {
      throw Error("Existing send email hook needs operator review.");
    }
    // Keep stricter pre-existing password policies. Never copy a secret from a GET response.
    config.password_min_length = Math.max(8, current.password_min_length ?? 8);
    await auth(config);
  }
  const remote = apply ? await auth() : current;
  const mismatch = Object.keys(config).filter((k) => {
    if (k === "smtp_pass") return false;
    if (k === "password_min_length") return !(remote[k] >= 8);
    return String(remote[k] ?? "").trim() !== String(config[k]).trim();
  });
  if (mismatch.length) {
    throw Error("Verify remote fields: " + mismatch.join(", "));
  }
  return "Remote Auth matches configuration. SMTP password and inbox delivery require a real mail test.";
}
if (
  process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href
) {
  run(process.env, process.argv.slice(2)).then(console.log).catch((e) => {
    console.error(e.message);
    process.exitCode = 1;
  });
}
