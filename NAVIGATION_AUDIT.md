# SkillBridge AI — navigation audit and repair

Figma file: `SkillBridge AI - UI Design System & Prototype` (`vYH3nWheaQ3ppZGkGLB1Xk`). The routes below follow the inspected Figma prototype connections. New screens use local demo data only; no authentication, database, AI agent, or job-search service is connected.

## Repaired primary flow

| Source | Control | Destination | Flutter behavior |
|---|---|---|---|
| Splash `3:91` | Mulai perjalanan | Onboarding `3:97` | Opens the onboarding introduction |
| Onboarding `3:97` | Buat akun | Sign up `3:103` | Opens local sign-up form |
| Onboarding | Sudah punya akun? Masuk | Login `3:109` | Opens local login form |
| Sign up `3:103` | Kembali | Onboarding `3:97` | Pops to onboarding or replaces root |
| Sign up | Sudah punya akun? Masuk | Login `3:109` | Opens Login |
| Sign up | Daftar & lanjut | Email Verification `138:37` | Opens six-digit demo-code screen; no message is sent |
| Login `3:109` | Masuk ke demo | Profile Setup `3:115` | Opens the already-tested screen |
| Email Verification `138:37` | Verifikasi & lanjut | Profile Setup `3:115` | Advances the local demo; no account is created |
| Profile Setup `3:115` | Lanjut / Tinjau bukti awal | Initial Evidence Review `184:18` | Existing CTA and back behavior preserved |
| Initial Evidence Review `184:18` | Lanjutkan pemeriksaan bukti | Career Goal Selection `3:121` | Marks local sample evidence, then opens Career Goal |
| Career Goal `3:121` | Pilih peran ini | Skill Analysis `3:128` | Opens evidence summary |
| Skill Analysis `3:128` | Lihat kesenjangan keterampilan | Skill Gap Analysis `3:134` | Opens criterion-level evidence comparison |
| Skill Gap Analysis `3:134` | Buka peta karier | Roadmap `3:140` | Opens the four-stage sample roadmap |

Splash and Onboarding were added to make the registration route usable from the app entry point. Skill Gap Analysis is a supporting Figma frame needed to connect Skill Analysis to Roadmap.

## Main section navigation

All five destinations are reachable through the bottom navigation on the main screens and from Initial Evidence Review:

| Tab | Destination | State / content |
|---|---|---|
| Beranda | Home `3:2` | Readiness score and timeline, transparent criteria, agent explanation |
| Peta Karier | Roadmap `3:140` | Four sample stages, focus duration, recommendation rationale |
| Peluang | Opportunities `3:171` | `Semua`, `Magang`, and `Penuh waktu` filters; full-time empty state |
| Aktivitas | Activity Center `3:214` | Sample agent event history, pending status, pause and empty state |
| Profil | Profile & Privacy `3:220` | Data-use notice, local consent/pause controls, reset confirmation |

Category and privacy/activity controls update local screen state. The sample opportunity is labeled with source and check date; tapping the source opens the public company careers page. No application is submitted.

## Protected screens

- `ProfileSetupScreen` source and composition were not changed during this continuation. Its existing golden and behavior tests still pass.
- `InitialEvidenceReviewScreen` layout, content, dimensions, and visual assets were not changed. Only the Continue and bottom-navigation callbacks now route to the Figma destinations. Its existing golden still passes.

## Phase 2 workflow routes

Routes are in `lib/skillbridge_route_names.dart` and receive one app-scoped `ProductWorkflowStore` from `SkillBridgeApp`.

| Source | Control | Destination | State and guardrail |
|---|---|---|---|
| Peluang tab/card | Cari & filter peluang | Opportunity Search | Search title/company/skill; type, location, category and saved filters; labeled local sample data |
| Opportunity Search | Lihat detail peluang | Opportunity Detail `3:189` | Company, role, requirements, deadline, application method, source state, save action |
| Opportunity Detail | Lihat Skill Match | Skill Match `40:2` | Criterion-by-criterion evidence; no fabricated percentage/verified score |
| Opportunity Detail / Skill Match | Siapkan draf | Application Assistant `3:195` | Validates local draft and document labels; no file upload or external send |
| Application Assistant | Tinjau persetujuan | Application Approval `3:201` | Approve saves local draft and marks ready; edit returns to form; reject decision is retained |
| Application Approval | Edit usulan | Approval Edit | Edits the recommendation fixture; decision returns to edited/pending before approve or reject |
| Activity Center | Persetujuan draf | Application Approval | Opens the explicit sample recommendation; no application record is fabricated |
| Application Approval | Setujui & simpan draf | Application Tracking `3:207` | Tracks only local Draft/Ready states; employer states require external evidence reference |
| Roadmap / Activity Center | Open or review mission | Mission Detail `3:146` | Objectives, evidence criteria, progress, local alternatives |
| Mission Detail | Tinjau usulan misi | Mission Approval `3:152` | Approve opens the mission; edit preserves `edited`; reject preserves reason |
| Mission Approval | Edit catatan | Approval Edit `3:158` | Revision remains pending a human decision |
| Mission Detail | Submit evidence / mark complete | Mission Detail | Evidence submission and user's completion claim are separate; completion is unverified |
| Workflow screens | Bottom navigation | Five main tabs | Retains the original SVG icon set and named tab routes |

## Status and data boundary

- Search, saved items, drafts, approvals, and mission progress live in in-memory local repositories for one app session.
- Opportunity examples identify the Figma snapshot versus synthetic fixtures. The snapshot is not a live listing and must be rechecked at the company source.
- `Submitted`, `Under review`, `Interview`, `Accepted`, and `Rejected` can only be recorded through the repository method with a non-empty external evidence reference. The UI never claims these states occurred.
- CareerBridge Agent is an interface only. Activity Center now states that the agent service is not connected; its timeline fixture explains the audit shape without claiming a real run.
- No login backend, database, external opportunity search, document upload, employer submission, real AI response, or employer status integration is implemented.

Phase 2 visual captures at 390×844 are in [`screenshots/phase2`](screenshots/phase2): search, opportunity detail, Skill Match, application assistant/approval, empty/ready tracking, mission detail, and mission approval.

## Additions from latest blue Figma reference

- Onboarding offers `Demo Nadia · tanpa daftar` and opens the Home tab.
- Activity opens Notifications and Evidence History. Notification tiles route to analysis, activity, opportunity search, or the related human approval screen.
- Login/registration/recovery/email-code flows validate against local demo rules. Demo credentials: `nadia.putri@example.com` / `skillbridge`; verification and recovery code: `482915`.
- Home and Activity expose a deterministic local CareerBridge mock conversation. Error/retry states and user-controlled edit/approve/reject decisions are covered by widget tests.
- App-wide primary, canvas, text, surface, and navigation colors now use the blue Figma palette.

## Protected screens

- `ProfileSetupScreen` composition is untouched.
- `InitialEvidenceReviewScreen` layout and assets are untouched; only earlier navigation callbacks remain wired.
