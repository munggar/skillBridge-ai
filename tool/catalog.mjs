// Converts reviewed source records to a draft-only, transactional Supabase import.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

export function drafts(input, now = Date.now()) {
  if (!Array.isArray(input) || input.length < 1 || input.length > 500) {
    throw Error("Provide 1 to 500 opportunities");
  }
  const seen = new Set();
  return input.map((entry, i) => {
    function field(value, name, limit = 200) {
      if (
        typeof value !== "string" || !value.trim() ||
        value.trim().length > limit || value.includes("\0")
      ) throw Error("Check " + name + " at row " + (i + 1));
      return value.trim();
    }
    const url = URL.parse(field(entry?.source_url, "source_url", 2048));
    if (
      !url || url.protocol !== "https:" || url.username || url.password ||
      !url.hostname.includes(".") ||
      /(^|\.)(example\.(com|org|net)|invalid|test|localhost|local)$/.test(
        url.hostname,
      )
    ) throw Error("Provide an official HTTPS source");
    const name = field(entry.source_name, "source_name");
    const ref = field(entry.source_reference, "source_reference");
    if (name.toUpperCase() === "DEMO-AUDIT") {
      throw Error("Test source is reserved");
    }
    const key = JSON.stringify([name, ref]);
    if (seen.has(key)) throw Error("Duplicate source and reference");
    seen.add(key);
    if (
      !["full_time", "internship", "contract", "project"].includes(
        entry.employment_type,
      )
    ) throw Error("Check employment_type");
    if (
      !Array.isArray(entry.requirements) || !entry.requirements.length ||
      entry.requirements.length > 40
    ) throw Error("Provide 1 to 40 skill requirements");
    const date = field(entry.expires_at, "expires_at", 50);
    if (!/(Z|[+-]\d\d:\d\d)$/.test(date) || !(Date.parse(date) > now)) {
      throw Error("Provide a future expiry with timezone");
    }
    return {
      title: field(entry.title, "title"),
      company: field(entry.company, "company"),
      description: field(entry.description, "description", 12000),
      location: field(entry.location, "location"),
      employment_type: entry.employment_type,
      source_name: name,
      source_reference: ref,
      source_url: url.href,
      expires_at: new Date(date).toISOString(),
      requirements: entry.requirements.map((v) => ({
        name: field(v?.name ?? v, "requirement", 160),
      })),
    };
  });
}

export function draftSql(rows) {
  const payload = Buffer.from(JSON.stringify(drafts(rows)), "utf8").toString(
    "hex",
  );
  return `begin;
select pg_advisory_xact_lock(hashtextextended('skillbridge-catalog-import',0));
insert into public.opportunities(title, company, description, location, employment_type, source_name, source_reference, source_url, expires_at, requirements, status)
select r.title, r.company, r.description, r.location, r.employment_type, r.source_name, r.source_reference, r.source_url, r.expires_at, r.requirements, 'draft'
from jsonb_to_recordset(convert_from(decode('${payload}','hex'),'UTF8')::jsonb)
as r(title text,company text,description text,location text,employment_type text,source_name text,source_reference text,source_url text,expires_at timestamptz,requirements jsonb)
where r.expires_at>now() and not exists(select 1 from public.opportunities o where o.source_name=r.source_name and o.source_reference=r.source_reference)
returning id,title,status;
commit;\n`;
}
if (
  process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href
) {
  try {
    const sql = draftSql(
      JSON.parse(readFileSync(process.argv[2], "utf8").replace(/^\uFEFF/, "")),
    );
    mkdirSync("build", { recursive: true });
    writeFileSync("build/catalog-drafts.sql", sql);
    console.log(
      "Validated. Review build/catalog-drafts.sql. No records were sent.",
    );
  } catch (e) {
    console.error(e instanceof SyntaxError ? "Invalid JSON" : e.message);
    process.exitCode = 1;
  }
}
