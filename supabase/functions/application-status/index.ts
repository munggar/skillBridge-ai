import { serve } from "../_shared/http.ts";
import { assertInput, uuid } from "../_shared/errors.ts";
serve("application-status", false, async ({ admin, uid, body }) => {
  const { application_id, status, note = "", evidence_reference = null } = body;
  assertInput(
    uuid(application_id) && typeof status === "string" &&
      typeof note === "string" &&
      (!evidence_reference || typeof evidence_reference === "string"),
  );
  const { data } = await admin.rpc("record_application", {
    p_uid: uid,
    p_id: application_id,
    p_status: status,
    p_note: note,
    p_evidence: evidence_reference,
  }).throwOnError();
  return { application: data };
});
