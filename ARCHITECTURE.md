# SkillBridge AI architecture · Phase 2

## App shell and state lifetime

`SkillBridgeApp` creates one `ProductWorkflowStore` for the app session and injects it through `SkillBridgeRoutes.onGenerateRoute`. The store owns repository interfaces and coordinates cross-screen actions. The current implementations are intentionally in-memory: app restart clears saved opportunities, drafts, decisions, and mission progress.

## Feature boundaries

| Layer | Location | Responsibility |
|---|---|---|
| Domain models | `lib/features/*/domain/` | Opportunity, evidence, match criteria, application statuses/history, approval decisions, missions |
| Repository contracts | `lib/features/*/domain/*_repository.dart` | Async operations independent of storage provider |
| Local repositories | `lib/features/*/data/local_*_repository.dart` | Clearly labeled local fixtures and session-only state |
| Presentation | `lib/features/*/presentation/` | Search/details/forms/approval/tracking/missions and loading/empty/error views |
| Shared UI/store | `lib/features/shared/` | SkillBridge palette, typography, navigation, reusable widgets, app-session coordinator |
| Agent boundary | `lib/features/agent/careerbridge_agent_service.dart` | Typed input and recommendation contract only; no implementation or simulated AI result |

Presentation screens call the store/repositories; repository business rules remain outside widgets. `ProductWorkflowStore` coordinates action sequences such as approving an application draft (mark local record ready) or approving a mission (start it), without claiming remote effects.

## Data trust rules

- Opportunity fixtures distinguish a Figma snapshot from synthetic, non-active examples.
- Skill Match is criterion-based. Evidence records reference an artifact, date, summary, and direct/related strength; missing evidence remains missing. No verified competency score or acceptance probability is calculated.
- Application draft and ready states are user-local events. Later employer states require a non-empty external evidence reference at repository boundary.
- Mission approval grants permission to start a local exercise. Evidence submission is separate, and completion is a user claim labeled unverified.
- Approval records retain the human decision (`pending`, `edited`, `approved`, `rejected`) and rejection rationale. Fixtures are marked as sample origin.
- Agent recommendations cannot be requested until an actual `CareerBridgeAgentService` implementation is configured. No fake implementation is registered.

## Routes

See [`NAVIGATION_AUDIT.md`](NAVIGATION_AUDIT.md) for the user-facing navigation matrix. Product routes require a typed `ProductRouteArgs`; unknown/missing route arguments go to the unknown-destination screen instead of silently fabricating an entity.

## Future integration requirements

1. Implement authenticated API/database repositories and persistence/migrations.
2. Add real job source/search ingestion, provenance, freshness, and terms/compliance review; do not promote fixtures as active listings.
3. Implement secure document selection/upload, consent, storage retention/deletion, malware scanning, and scoped authorization.
4. Add employer submission integration only after the user reviews the final draft and explicitly authorizes that action; preserve idempotency and submission receipts.
5. Add source-backed employer status sync (email/ATS integration or user-entered proof), audit timestamps, and evidence validation.
6. Implement agent service with consent-aware minimal context, explainable citations, safety controls, timeouts/errors, evaluation, and human approval before consequential actions.
7. Persist approval decisions and mission evidence with audit history, conflict handling, and user data export/deletion.
