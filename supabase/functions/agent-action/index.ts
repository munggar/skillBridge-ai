import { serve } from "../_shared/http.ts";
import { assertInput, Failure, uuid } from "../_shared/errors.ts";
serve("agent-action", false, async ({ uid, body, admin, log }) => {
  const { action_id, decision, edited_arguments, version } = body;
  assertInput(
    uuid(action_id) &&
      ["approve", "edit", "reject"].includes(String(decision)) &&
      typeof version === "string" && Number.isFinite(Date.parse(version)),
  );
  if (decision === "edit") {
    assertInput(
      edited_arguments && typeof edited_arguments === "object" &&
        !Array.isArray(edited_arguments),
    );
  }
  const { data } = await admin.rpc("decide_action", {
    p_uid: uid,
    p_id: action_id,
    p_decision: decision,
    p_edit: edited_arguments ?? null,
    p_version: version,
  }).throwOnError();
  log("decide_action", data.action.status);
  if (data.action.status === "expired") throw new Failure(410, "expired");
  if (data.action.status === "failed") throw new Failure(422, data.result.code);
  return data;
});
