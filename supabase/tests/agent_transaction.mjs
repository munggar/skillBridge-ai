// Local PostgreSQL only. Auth and Storage objects are stand-ins for Supabase internals.
import assert from "node:assert/strict";
import { draftSql } from "../../tool/catalog.mjs";
import { randomUUID } from "node:crypto";
import { readdirSync, readFileSync } from "node:fs";
import { createRequire } from "node:module";
const { PGlite } = createRequire(
  new URL("../../build/pg-check/package.json", import.meta.url),
)("@electric-sql/pglite");
const db = new PGlite();
const a = randomUUID(),
  b = randomUUID(),
  goal = randomUUID(),
  cid = randomUUID();
try {
  await db.exec(`
    create role anon; create role authenticated; create role service_role bypassrls;
    create schema auth; create schema storage;
    create table auth.users(id uuid primary key,raw_user_meta_data jsonb default '{}');
    create function auth.uid() returns uuid language sql as $$select '${a}'::uuid$$;
    create function auth.jwt() returns jsonb language sql as $$select '{}'::jsonb$$;
    create table storage.buckets(id text primary key,name text,public boolean,file_size_limit bigint,allowed_mime_types text[]);
    create table storage.objects(bucket_id text,name text);
    create function storage.foldername(text) returns text[] language sql as $$select string_to_array($1,'/')$$;
    grant usage on schema auth to authenticated,service_role;
  `);
  for (
    const file of readdirSync("supabase/migrations").filter((f) =>
      f.endsWith(".sql")
    ).sort()
  ) {
    // gen_random_uuid() is built in to PostgreSQL. No external extension is used here.
    const sql = readFileSync("supabase/migrations/" + file, "utf8").replace(
      "create extension if not exists pgcrypto;",
      "",
    );
    await db.exec("begin;" + sql + "commit;");
    console.log("PASS migration", file);
  }
  await db.query("insert into auth.users(id) values($1),($2)", [a, b]);
  await db.query(
    "insert into public.career_goals(id,user_id,title) values($1,$2,'Frontend')",
    [goal, a],
  );
  const call = (user, isNew, actions, conversation = cid) =>
    db.query(
      "select public.save_agent_turn($1,$2,$3,'Question','Answer',$4,$5,$6) as out",
      [
        user,
        conversation,
        isNew,
        JSON.stringify(["generate_career_roadmap"]),
        JSON.stringify(actions),
        goal,
      ],
    );
  const action = {
    tool_name: "generate_career_roadmap",
    arguments: { title: "Frontend", milestones: [{ title: "CSS" }] },
    idempotency_key: randomUUID(),
  };
  await db.exec("set role authenticated");
  await assert.rejects(call(a, true, [action]), /permission denied/);
  await db.exec("set role service_role");
  await assert.rejects(call(a, true, [action, {}]), /invalid_action/);
  const count = async (name) =>
    (await db.query("select count(*)::int n from public." + name)).rows[0].n;
  for (
    const t of [
      "ai_messages",
      "ai_conversations",
      "ai_action_requests",
      "notifications",
    ]
  ) assert.equal(await count(t), 0);
  const first = (await call(a, true, [action])).rows[0].out.pending_actions[0];
  assert.equal(first.arguments.career_goal_id, goal);
  assert.equal(await count("ai_messages"), 2);
  assert.equal(await count("roadmaps"), 0);
  await assert.rejects(call(b, false, []), /not_found/);
  const decide = (r, d) =>
    db.query("select public.decide_action($1,$2,$3,null,$4)", [
      a,
      r.id,
      d,
      r.updated_at,
    ]);
  await decide(first, "approve");
  assert.equal(await count("roadmaps"), 1);
  const next =
    (await call(a, false, [{ ...action, idempotency_key: randomUUID() }]))
      .rows[0].out.pending_actions[0];
  await db.exec("reset role");
  await db.query("update public.career_goals set is_active=false where id=$1", [
    goal,
  ]);
  await db.query(
    "insert into public.career_goals(user_id,title) values($1,'Marketing')",
    [a],
  );
  await db.exec("set role service_role");
  await assert.rejects(decide(next, "approve"), /goal_changed/);
  assert.equal(await count("roadmaps"), 1);
  await decide(next, "reject");
  assert.equal(await count("ai_action_requests"), 2);
  await db.exec("reset role");
  const sql = draftSql([{
    title: "Sample",
    company: "Fixture",
    source_reference: "private-test",
    source_name: "Local",
    employment_type: "internship",
    location: "Remote",
    description: "A student's sample",
    expires_at: "2099-01-01T00:00:00Z",
    requirements: ["SQL"],
    source_url: "https://sample.org/job",
  }]);
  await db.exec(sql);
  await db.exec(sql);
  assert.equal(await count("opportunities"), 1);
  assert.equal(
    (await db.query("select status from public.opportunities")).rows[0].status,
    "draft",
  );
  await db.exec("set role authenticated");
  assert.equal(await count("opportunities"), 0);
  console.log("PASS repeated import is draft only and private");
  console.log(
    "PASS grants, atomic rollback, owner, confirmation, goal change and rejection",
  );
} finally {
  await db.close();
}
