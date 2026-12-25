import test from "node:test";
import assert from "node:assert/strict";
import { drafts, draftSql } from "./catalog.mjs";
const fixture = {
  source_reference: "fixture",
  source_name: "Local test",
  company: "Test",
  title: "Mock",
  location: "Remote",
  employment_type: "internship",
  requirements: ["SQL"],
  source_url: "https://careers.sample.org/listing",
  expires_at: "2099-01-01T00:00:00Z",
  description: "Local fixture's description",
  status: "published",
};
test("catalog input cannot select publication status or add arbitrary fields", () => {
  assert.equal(drafts([fixture])[0].status, undefined);
  const sql = draftSql([fixture]);
  assert.match(sql, /'draft'/);
  assert.doesNotMatch(sql, /published|description'\x73/);
});
test("reject missing skills, duplicate records, expired jobs and untrusted URL schemes", () => {
  assert.throws(() => drafts([fixture, fixture]));
  for (
    const override of [
      { requirements: [] },
      { source_url: "http://invalid.local" },
      { source_name: "DEMO-AUDIT" },
      { expires_at: "2020-01-01T00:00:00Z" },
    ]
  ) {
    assert.throws(() => drafts([{ ...fixture, ...override }]));
  }
});
