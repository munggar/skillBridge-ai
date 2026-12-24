# Database schema

Migration: `supabase/migrations/20261224000000_initial_schema.sql`.

## Relasi

- `auth.users` 1:1 `profiles`; satu user memiliki banyak goals, skills, assessments, roadmaps, applications, conversations, actions, notifications, dan usage rows.
- `career_goals` berhubungan opsional dengan assessments dan roadmaps.
- `skill_assessments` memiliki banyak `skill_assessment_items`.
- `roadmaps` memiliki banyak `roadmap_milestones`.
- `opportunities` dipublikasikan oleh admin/integration dan direferensikan saved opportunities serta applications.
- `applications` memiliki banyak `application_events`.
- `ai_conversations` memiliki messages dan approval requests.

## Kebijakan

Semua tabel mengaktifkan RLS. Tabel milik pengguna membatasi query ke `auth.uid()`. `opportunities` hanya membuka row published untuk pengguna terautentikasi, sementara perubahan catalog dan opportunity membutuhkan `app_metadata.role = admin`. Tabel AI, event lamaran dan audit tidak menerima tulis bebas dari Flutter; fungsi server menulis setelah memeriksa user JWT. Klaim admin tidak mengambil `user_metadata`.

Private Storage bucket: `private-documents` (20 MB, PDF/JPEG/PNG); key diawali user UUID. Avatar bucket: `avatars` (5 MB, JPEG/PNG/WebP); upload/delete dibatasi ke folder user. Signed URL privat dibuat dari Edge/backend yang terautentikasi.

RLS isolasi data tambahan diuji pada `supabase/tests/database/rls.test.sql`.
