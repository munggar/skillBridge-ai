// Opt in explicitly. Never print provider responses, user content, keys or tokens.
import { execFileSync } from "node:child_process";
import { randomUUID } from "node:crypto";
const ref = "ljiugudlxckokjokgsag",
  base = process.env.SUPABASE_URL?.replace(/\/$/, ""),
  pub = process.env.SUPABASE_PUBLISHABLE_KEY;
if (
  base !== "https://" + ref + ".supabase.co" || !pub ||
  !process.argv.includes("--live")
) throw Error("Check target and opt in with --live");
const keys = JSON.parse(
  execFileSync("powershell.exe", [
    "-NoProfile",
    "-Command",
    "supabase projects api-keys --remote=" + ref + " --reveal -o json",
  ], { stdio: ["ignore", "pipe", "ignore"] }),
);
const admin = keys.find((k) => k.name === "service_role").api_key;
const accounts = [], files = [], run = randomUUID();
let job;
async function api(
  path,
  token,
  body,
  method = body ? "POST" : "GET",
  expected = [200, 201, 204],
  pdf = false,
) {
  const headers = {
    apikey: token === admin ? admin : pub,
    "Content-Type": pdf ? "application/pdf" : "application/json",
  };
  if (token) headers.Authorization = "Bearer " + token;
  if (path.startsWith("/rest")) headers.Prefer = "return=representation";
  const res = await fetch(base + path, {
    method,
    headers,
    body: pdf ? body : JSON.stringify(body),
    signal: AbortSignal.timeout(100000),
  });
  const data = await res.json().catch(() => null);
  if (!expected.includes(res.status)) {
    const code = data?.error?.code ?? data?.code ?? data?.error_code;
    throw Error(
      path.split("?")[0].split("/").slice(1, 4).join("/") + " " + res.status +
        " " + (/^[a-z0-9_]{1,40}$/i.test(code) ? code : "unknown"),
    );
  }
  return data;
}
function check(ok, name) {
  if (!ok) throw Error(name);
  console.log("PASS", name);
}
async function account() {
  const email = "sb-audit-" + randomUUID() + "@example.com",
    password = "Test!5" + randomUUID();
  const link = await api("/auth/v1/admin/generate_link", admin, {
    type: "signup",
    email,
    password,
    data: { name: "Audit" },
  });
  if (!link.id || link.email !== email) throw Error("signup");
  const a = { id: link.id, email, password };
  accounts.push(a);
  const otp = process.argv.includes("--otp");
  if (otp) check(/^\d{8}$/.test(link.email_otp), "8-digit signup OTP issued");
  const session = await api("/auth/v1/verify", null, {
    type: "signup",
    ...(otp
      ? { email, token: link.email_otp }
      : { token_hash: link.hashed_token }),
  });
  check(
    session.user?.id === a.id,
    otp
      ? "signup code accepted (admin generated)"
      : "signup & verify (admin-generated link)",
  );
  const login = await api("/auth/v1/token?grant_type=password", null, {
    email,
    password,
  });
  const refreshed = await api("/auth/v1/token?grant_type=refresh_token", null, {
    refresh_token: login.refresh_token,
  });
  a.t = refreshed.access_token;
  a.createdAt = session.user.created_at;
  check(refreshed.user?.id === a.id && !!a.t, "login & refresh");
  return a;
}
async function rateLimit(b) {
  const seconds = new Date().getSeconds();
  if (seconds >= 45) {
    await new Promise((resolve) => setTimeout(resolve, (62 - seconds) * 1000));
  }
  const results = await Promise.all(
    Array.from(
      { length: 16 },
      () => rest("rpc/consume_ai_rate_limit", admin, { p_user_id: b.id }),
    ),
  );
  check(results.filter(Boolean).length === 15, "15 requests in window");
  await api("/functions/v1/ai-health", b.t, undefined, "GET", [429]);
  console.log("PASS live rate limit");
}
const rest = (table, ...args) => api("/rest/v1/" + table, ...args);
const fn = (name, t, b) => api("/functions/v1/" + name, t, b);
try {
  const { t, id } = await account();
  if (process.argv.includes("--otp")) {
    const user = accounts[0];
    const recovery = await api("/auth/v1/admin/generate_link", admin, {
      type: "recovery",
      email: user.email,
    });
    check(/^\d{8}$/.test(recovery.email_otp), "8-digit recovery OTP issued");
    const verified = await api("/auth/v1/verify", null, {
      type: "recovery",
      email: user.email,
      token: recovery.email_otp,
    });
    check(verified.user?.id === id, "recovery code accepted");
    const password = "Temp!9" + randomUUID();
    await api("/auth/v1/user", verified.access_token, { password }, "PUT");
    const signed = await api("/auth/v1/token?grant_type=password", null, {
      email: user.email,
      password,
    });
    user.t = signed.access_token;
    check(signed.user?.id === id, "login with reset password");
  } else if (process.argv.includes("--rate")) await rateLimit(accounts[0]);
  else if (process.argv.includes("--flutter")) {
    job = (await rest("opportunities", admin, {
      source_reference: id,
      status: "published",
      published_at: accounts[0].createdAt,
      source_name: "DEMO-AUDIT",
      company: "DEMO",
      title: "DEMO Flutter " + run,
      description: "Private test",
      requirements: [{ name: "Flutter" }],
    }))[0].id;
    const { spawnSync } = await import("node:child_process");
    const r = spawnSync("powershell.exe", [
      "-NoProfile",
      "-Command",
      "flutter test --no-pub --reporter expanded supabase/tests/flutter_live_test.dart; exit $LASTEXITCODE",
    ], {
      env: {
        ...process.env,
        AUDIT_USER: accounts[0].email,
        AUDIT_PASSWORD: accounts[0].password,
        AUDIT_UID: id,
        AUDIT_JOB: job,
      },
      encoding: "utf8",
      timeout: 300000,
    });
    for (const l of r.stdout.split("\n")) {
      if (/^Realtime (state [a-z]+|delivered (true|false))\s*$/i.test(l)) {
        console.log(l);
      }
    }
    if (r.status !== 0) {
      const details = r.stdout + "\n" + r.stderr;
      console.error(
        "Flutter process exit",
        r.status,
        r.error?.code ?? "",
        r.signal ?? "",
      );
      for (
        const hint of [
          "Failed to load",
          "Compilation failed",
          "TimeoutException",
          "timed out",
          "Memory",
          "Expected: true",
          "Actual: false",
          "SocketException",
          "is not a subtype",
          "No element",
          "test failed",
          "All tests passed",
          "Bad state",
          "Could not resolve",
          "Failed to connect",
          "Error when reading",
          "isn't defined",
          "waiting for another flutter command",
        ]
      ) {
        if (details.toLowerCase().includes(hint.toLowerCase())) {
          console.error("Diagnostic:", hint);
        }
      }
      for (
        const m of details.matchAll(
          /flutter_live_test\.dart:\d+|(?:Function|Postgrest|Auth|Timeout|Client)Exception|(?:status|statusCode): ?\d{3}|rate_limited|provider_unavailable|tool_invalid|invalid_response|model_unavailable/g,
        )
      ) {
        console.log(m[0]);
      }
      throw Error("Flutter live test");
    }
    console.log("PASS Flutter live services");
  } else if (process.argv.includes("--probe")) {
    for (
      const task of [
        () => rest("profiles", t),
        () => fn("ai-health", t),
        () =>
          fn("career-agent", t, { message: "Jawab singkat dengan kata siap." }),
      ]
    ) {
      try {
        const r = await task();
        console.log("probe success", r?.healthy, r?.model);
      } catch (e) {
        console.log("probe", e.message);
      }
    }
  } else {
    const b = await account();
    const mine = await rest("profiles", t);
    check(mine.length === 1 && mine[0].id === id, "profile trigger + RLS");
    check(
      (await rest(
        "profiles?id=eq." + id,
        b.t,
        { headline: "blocked" },
        "PATCH",
      )).length === 0,
      "B cannot update A",
    );
    await rest("profiles?id=eq." + id, t, { headline: "Test" }, "PATCH");
    await api(
      "/functions/v1/career-agent",
      t,
      { intent: "roadmap", message: "Buat roadmap." },
      "POST",
      [400],
    );
    check(
      !(await rest("ai_conversations", t)).length &&
        !(await rest("ai_messages", t)).length,
      "no dangling conversation for missing goal",
    );
    const goal = await rest("rpc/set_active_goal", t, {
      p_title: "Frontend Engineer",
      p_skills: ["Flutter", "SQL"],
    });
    const [skill] = await rest("user_skills", t, {
      user_id: id,
      skill_name: "Flutter",
      proficiency: 3,
      evidence: [{ summary: "Built a form with Flutter" }],
    });
    await rest("user_skills?id=eq." + skill.id, t, { proficiency: 4 }, "PATCH");
    await rest(
      "user_skills",
      b.t,
      { user_id: id, skill_name: "bad", proficiency: 2 },
      "POST",
      [403],
    );
    check(
      (await rest("user_skills", b.t)).length === 0,
      "own CRUD & blocked cross-account insert",
    );
    job = (await rest("opportunities", admin, {
      source_reference: id,
      status: "published",
      published_at: accounts[0].createdAt,
      source_name: "DEMO-AUDIT",
      company: "DEMO",
      title: "DEMO Flutter " + run,
      description: "Private fixture",
      requirements: [{ name: "Flutter" }],
    }))[0].id;
    check(
      (await rest("opportunities?id=eq." + job, t)).length === 1 &&
        (await rest("opportunities?id=eq." + job, b.t)).length === 0,
      "private DEMO fixture",
    );
    await rest("saved_opportunities", t, { user_id: id, opportunity_id: job });
    check(
      (await rest("saved_opportunities?select=opportunities(*)", t))[0]
        .opportunities.id === job,
      "nested save",
    );
    await rest(
      "saved_opportunities?opportunity_id=eq." + job,
      t,
      undefined,
      "DELETE",
    );
    const [draft] = await rest("applications", t, {
      user_id: id,
      opportunity_id: job,
      idempotency_key: run,
      cover_letter: "Test cover letter",
    });
    const change = (status, evidence_reference, who = t, expected) =>
      api(
        "/functions/v1/application-status",
        who,
        { application_id: draft.id, status, evidence_reference },
        "POST",
        expected,
      );
    await change("ready_to_submit", null, t, [422]);
    await change("ready_to_submit", null, b.t, [404]);
    await rest(
      "applications?id=eq." + draft.id,
      t,
      { status: "submitted" },
      "PATCH",
      [403],
    );
    const path = id + "/cv/test.pdf";
    await api(
      "/storage/v1/object/private-documents/" + path,
      t,
      "%PDF-1.4\n%%EOF",
      "POST",
      [200, 201],
      true,
    );
    files.push(path);
    await api(
      "/storage/v1/object/sign/private-documents/" + path,
      b.t,
      { expiresIn: 60 },
      "POST",
      [400, 403, 404],
    );
    await rest(
      "applications?id=eq." + draft.id,
      t,
      { resume_path: path },
      "PATCH",
    );
    await change("ready_to_submit");
    await change("submitted", null, t, [422]);
    await change("submitted", "DEMO-test-proof");
    check(
      (await rest("applications?select=*,application_events(*)", t))[0]
        .application_events.length === 3,
      "CV private, approval, evidence, history",
    );
    const health = await fn("ai-health", t);
    check(health.healthy, "Groq JSON " + health.model);
    const assessment = await fn("skill-analysis", t, {
      career_goal_id: goal.id,
    });
    check(
      assessment.items.length === 2 &&
        (await rest("skill_assessments?select=*,skill_assessment_items(*)", t))[
            0
          ].skill_assessment_items.length === 2,
      "analysis + FK",
    );
    const chat = await fn("career-agent", t, {
      message: "Gunakan get_user_skills untuk menunjukkan skill saya.",
      intent: "skills",
    });
    check(
      chat.tools.includes("get_user_skills") && chat.message.length > 0,
      "tool -> result -> response",
    );
    const roadmap = await fn("career-agent", t, {
      message:
        "Buat roadmap dua langkah berdasarkan analisis saya. Gunakan generate_career_roadmap.",
      conversation_id: chat.conversation_id,
      intent: "roadmap",
    });
    let action = roadmap.pending_actions[0];
    check(
      action?.tool_name === "generate_career_roadmap" &&
        action.arguments.career_goal_id === goal.id &&
        !(await rest("roadmaps", t)).length,
      "pending has no side effect",
    );
    const decide = (decision, who = t, expected, act = action) =>
      api(
        "/functions/v1/agent-action",
        who,
        {
          action_id: act.id,
          version: act.updated_at,
          decision,
          edited_arguments: decision === "edit"
            ? { ...act.arguments, title: "Reviewed" }
            : null,
        },
        "POST",
        expected,
      );
    await decide("approve", b.t, [404]);
    const edited = await decide("edit");
    await decide("approve", t, [409]);
    action = edited.action;
    const results = await Promise.all([decide("approve"), decide("approve")]);
    const maps = await rest("roadmaps?select=*,roadmap_milestones(*)", t);
    check(
      results.filter((r) => r.replayed).length === 1 && maps.length === 1 &&
        maps[0].title === "Reviewed",
      "edit + stale blocked + concurrent approvals execute once",
    );
    const milestone = maps[0].roadmap_milestones[0].id;
    await rest("roadmap_milestones?id=eq." + milestone, t, {
      status: "completed",
    }, "PATCH");
    check(
      (await rest("roadmap_milestones?id=eq." + milestone, t))[0].status ===
        "completed",
      "progress persisted",
    );
    const [proposal] = await rest("ai_action_requests", admin, {
      user_id: id,
      conversation_id: chat.conversation_id,
      tool_name: "save_opportunity",
      arguments: { opportunity_id: job },
      idempotency_key: run,
    });
    check(
      (await decide("reject", t, [200], proposal)).action.status ===
          "rejected" && !(await rest("saved_opportunities", t)).length,
      "reject",
    );

    const fixture = async (extra) =>
      (await rest("ai_action_requests", admin, {
        user_id: id,
        conversation_id: chat.conversation_id,
        tool_name: "save_opportunity",
        arguments: { opportunity_id: job },
        idempotency_key: randomUUID(),
        ...extra,
      }))[0];
    const expired = await fixture({
      expires_at: new Date(Date.now() - 60000).toISOString(),
    });
    await decide("approve", t, [410], expired);
    const invalid = await fixture({ tool_name: "send_email" });
    await decide("approve", t, [422], invalid);
    const fail = await fixture({
      tool_name: "update_application_status",
      arguments: { application_id: draft.id, status: "ready_to_submit" },
    });
    await decide("approve", t, [422], fail);
    check(
      (await rest("ai_action_requests?id=eq." + fail.id, t))[0].status ===
          "failed" &&
        (await rest("ai_action_requests?id=eq." + expired.id, t))[0].status ===
          "expired",
      "expired, invalid and failed actions",
    );
    await api("/functions/v1/ai-health", null, undefined, "GET", [401]);
    await rest(
      "rpc/decide_action",
      t,
      {
        p_uid: id,
        p_id: proposal.id,
        p_decision: "approve",
        p_edit: null,
        p_version: proposal.updated_at,
      },
      "POST",
      [403],
    );
    console.log("PASS authentication & no direct action RPC");
    for (
      const table of [
        "ai_conversations",
        "ai_messages",
        "ai_action_requests",
        "notifications",
        "applications",
        "application_events",
        "roadmap_milestones",
        "roadmaps",
        "skill_assessments",
        "skill_assessment_items",
        "user_skills",
        "career_goals",
      ]
    ) {
      check(
        (await rest(table, b.t)).length === 0 &&
          !!(await rest(table, t)).length,
        "isolation " + table,
      );
    }
    await rest("user_skills?id=eq." + skill.id, t, undefined, "DELETE");
    check(!(await rest("user_skills", t)).length, "delete");
    const recovery = await api("/auth/v1/admin/generate_link", admin, {
      type: "recovery",
      email: b.email,
    });
    const verified = await api("/auth/v1/verify", null, {
      type: "recovery",
      token_hash: recovery.hashed_token,
    });
    const newPass = "Temp!9" + randomUUID();
    await api(
      "/auth/v1/user",
      verified.access_token,
      { password: newPass },
      "PUT",
    );
    const relogin = await api("/auth/v1/token?grant_type=password", null, {
      email: b.email,
      password: newPass,
    });
    b.t = relogin.access_token;
    check(relogin.user.id === b.id, "password recovery and re-login");
    await rateLimit(b);
  }
} catch (e) {
  console.error("FAIL", e.message);
  process.exitCode = 1;
} finally {
  for (const path of files) {
    await api("/storage/v1/object/private-documents", admin, {
      prefixes: [path],
    }, "DELETE").catch(() => {
      console.error("cleanup storage failed");
      process.exitCode = 1;
    });
  }
  for (const a of accounts) {
    if (a.t && !process.argv.includes("--flutter")) {
      await api("/auth/v1/logout", a.t, {}).then(() =>
        console.log("PASS logout")
      ).catch(() => {
        process.exitCode = 1;
      });
    }
    await api("/auth/v1/admin/users/" + a.id, admin, undefined, "DELETE").then(
      () => console.log("PASS test user cleanup"),
    ).catch(() => {
      console.error("cleanup user failed");
      process.exitCode = 1;
    });
  }
  if (job) {
    await rest(
      "opportunities?id=eq." + job + "&source_reference=eq." + accounts[0].id,
      admin,
      undefined,
      "DELETE",
    );
  }
}
