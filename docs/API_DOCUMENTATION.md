# API surface

All Edge Functions require the Supabase user bearer token and JSON requests; CORS OPTIONS is enabled for Flutter Web.

| Function | Input | Output |
| --- | --- | --- |
| `ai-health` | GET | provider configured/healthy/model; never returns credentials |
| `skill-analysis` | POST `{career_goal_id?}` | persisted assessment and evidence-aware items |
| `career-agent` | POST `{message, conversation_id?}` | persisted conversation reply and `pending_actions[]` |
| `agent-action` | POST `{action_id, decision, edited_arguments?}` | approval/edit/reject state and execution result |
| `application-status` | POST `{application_id,status,note?}` | updated application, history event and notification |

Flutter data services use RLS-protected PostgREST tables for profile, goals, skills, roadmaps, published opportunities, applications and notifications. Realtime is enabled for notifications. Private uploads use the `private-documents` bucket; `StorageService` checks size/MIME and exposes signed URLs.

CareerAgent tool allowlist: `get_user_profile`, `get_user_skills`, `get_career_goals`, `analyze_skill_gap`, `generate_career_roadmap`, `search_opportunities`, `match_opportunities`, `save_opportunity`, `create_application_draft`, `update_application_status`, `get_user_activities`.
