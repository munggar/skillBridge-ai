-- SkillBridge AI initial schema. Safe to re-run; policy and trigger definitions
-- are replaced in place. Run with `supabase db reset` for a local project.
create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '', avatar_path text,
  headline text, location text, privacy jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.career_goals (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (length(title) between 2 and 160), description text not null default '',
  target_date date, required_skills jsonb not null default '[]'::jsonb check (jsonb_typeof(required_skills) = 'array'), is_active boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.skills_catalog (
  id uuid primary key default gen_random_uuid(), name text not null unique,
  category text not null default 'general', description text not null default '',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.user_skills (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  skill_id uuid references public.skills_catalog(id) on delete set null, skill_name text not null,
  proficiency smallint not null check (proficiency between 1 and 5), experience_months integer not null default 0 check (experience_months >= 0),
  evidence jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (user_id, skill_name)
);
create table if not exists public.skill_assessments (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  career_goal_id uuid references public.career_goals(id) on delete set null,
  status text not null default 'queued' check (status in ('queued','running','completed','failed')),
  summary text not null default '', provider text, usage_tokens integer not null default 0,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.skill_assessment_items (
  id uuid primary key default gen_random_uuid(), assessment_id uuid not null references public.skill_assessments(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, skill_name text not null,
  level smallint check (level between 1 and 5), coverage text not null default 'unknown' check (coverage in ('supported','partial','missing','unknown')),
  evidence jsonb not null default '[]'::jsonb,
  feedback text not null default '', created_at timestamptz not null default now()
);
create table if not exists public.roadmaps (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  career_goal_id uuid references public.career_goals(id) on delete set null,
  title text not null, summary text not null default '', status text not null default 'active' check (status in ('active','completed','archived')),
  source text not null default 'user', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.roadmap_milestones (
  id uuid primary key default gen_random_uuid(), roadmap_id uuid not null references public.roadmaps(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, title text not null, description text not null default '',
  sequence integer not null check (sequence > 0), due_date date, status text not null default 'planned' check (status in ('planned','in_progress','completed','blocked')),
  completed_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique (roadmap_id, sequence)
);
create table if not exists public.opportunities (
  id uuid primary key default gen_random_uuid(), title text not null, company text not null,
  description text not null default '', location text not null default '', employment_type text not null default 'full_time',
  source_name text not null, source_url text, source_reference text, requirements jsonb not null default '[]'::jsonb,
  published_at timestamptz, expires_at timestamptz, status text not null default 'draft' check (status in ('draft','published','closed')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.saved_opportunities (
  user_id uuid not null references auth.users(id) on delete cascade,
  opportunity_id uuid not null references public.opportunities(id) on delete cascade,
  created_at timestamptz not null default now(), primary key (user_id, opportunity_id)
);
create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  opportunity_id uuid not null references public.opportunities(id) on delete restrict,
  status text not null default 'draft' check (status in ('draft','ready_to_submit','submitted','under_review','interview','accepted','rejected','withdrawn')),
  cover_letter text not null default '', resume_path text, metadata jsonb not null default '{}'::jsonb,
  idempotency_key text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);
create table if not exists public.application_events (
  id uuid primary key default gen_random_uuid(), application_id uuid not null references public.applications(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade, status text not null, note text not null default '', evidence_reference text,
  created_at timestamptz not null default now()
);
create table if not exists public.ai_conversations (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'CareerBridge', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.ai_messages (
  id uuid primary key default gen_random_uuid(), conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('user','assistant','tool')), content text not null,
  tool_name text, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);
create table if not exists public.ai_action_requests (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  conversation_id uuid references public.ai_conversations(id) on delete set null,
  tool_name text not null, arguments jsonb not null, edited_arguments jsonb,
  status text not null default 'pending_approval' check (status in ('pending_approval','approved','rejected','edited','executed','failed','expired')),
  idempotency_key text not null, result jsonb, expires_at timestamptz not null default now() + interval '24 hours',
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique (user_id, idempotency_key)
);
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  type text not null, title text not null, body text not null default '', data jsonb not null default '{}'::jsonb,
  read_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(), user_id uuid references auth.users(id) on delete set null,
  actor_id uuid references auth.users(id) on delete set null, action text not null, resource_type text not null,
  resource_id text, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);
create table if not exists public.ai_usage (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null, model text not null, input_tokens integer not null default 0,
  output_tokens integer not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.ai_rate_buckets (
  user_id uuid not null references auth.users(id) on delete cascade,
  window_start timestamptz not null, request_count integer not null default 0,
  primary key (user_id, window_start)
);
alter table public.ai_rate_buckets enable row level security;
revoke all on public.ai_rate_buckets from anon, authenticated;
create or replace function public.consume_ai_rate_limit(p_user_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_window timestamptz := date_trunc('minute', now()); v_count integer;
begin
  delete from public.ai_rate_buckets where window_start < now() - interval '2 days';
  insert into public.ai_rate_buckets(user_id, window_start, request_count)
  values (p_user_id, v_window, 1)
  on conflict (user_id, window_start) do update
    set request_count = public.ai_rate_buckets.request_count + 1
    where public.ai_rate_buckets.request_count < 15
  returning request_count into v_count;
  return v_count is not null;
end $$;
revoke all on function public.consume_ai_rate_limit(uuid) from public, anon, authenticated;
grant execute on function public.consume_ai_rate_limit(uuid) to service_role;

create index if not exists career_goals_owner_idx on public.career_goals(user_id, is_active);
create index if not exists user_skills_owner_idx on public.user_skills(user_id);
create index if not exists assessments_owner_time_idx on public.skill_assessments(user_id, created_at desc);
create index if not exists assessment_items_owner_idx on public.skill_assessment_items(user_id, assessment_id);
create index if not exists roadmaps_owner_idx on public.roadmaps(user_id, updated_at desc);
create index if not exists milestones_owner_idx on public.roadmap_milestones(user_id, roadmap_id, sequence);
create index if not exists opportunities_search_idx on public.opportunities using gin (to_tsvector('simple', title || ' ' || company || ' ' || description));
create index if not exists opportunities_status_time_idx on public.opportunities(status, published_at desc);
create index if not exists applications_owner_time_idx on public.applications(user_id, updated_at desc);
create index if not exists application_events_owner_time_idx on public.application_events(user_id, created_at desc);
create index if not exists ai_messages_conversation_idx on public.ai_messages(user_id, conversation_id, created_at);
create index if not exists ai_actions_pending_idx on public.ai_action_requests(user_id, status, expires_at);
create index if not exists notifications_unread_idx on public.notifications(user_id, created_at desc) where read_at is null;
create index if not exists ai_usage_owner_time_idx on public.ai_usage(user_id, created_at desc);

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at before update on public.profiles for each row execute function public.set_updated_at();
do $$ declare t text; begin
  foreach t in array array['career_goals','skills_catalog','user_skills','skill_assessments','roadmaps','roadmap_milestones','opportunities','applications','ai_conversations','ai_action_requests'] loop
    execute format('drop trigger if exists %I on public.%I', t || '_updated_at', t);
    execute format('create trigger %I before update on public.%I for each row execute function public.set_updated_at()', t || '_updated_at', t);
  end loop;
end $$;

-- A new authenticated identity receives its own profile row. The trigger is
-- SECURITY DEFINER with a fixed search_path; privileges are not sourced from metadata.
create or replace function public.create_profile_for_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id, display_name) values (new.id, coalesce(new.raw_user_meta_data->>'name','')) on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists auth_user_profile on auth.users;
create trigger auth_user_profile after insert on auth.users for each row execute function public.create_profile_for_user();

do $$ declare t text; begin
  foreach t in array array['profiles','career_goals','skills_catalog','user_skills','skill_assessments','skill_assessment_items','roadmaps','roadmap_milestones','opportunities','saved_opportunities','applications','application_events','ai_conversations','ai_messages','ai_action_requests','notifications','audit_logs','ai_usage'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

drop policy if exists profiles_select_own on public.profiles; create policy profiles_select_own on public.profiles for select to authenticated using (id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists profiles_update_own on public.profiles; create policy profiles_update_own on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
drop policy if exists goals_own on public.career_goals; create policy goals_own on public.career_goals for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists skills_catalog_read on public.skills_catalog; create policy skills_catalog_read on public.skills_catalog for select to authenticated using (true);
drop policy if exists skills_catalog_admin on public.skills_catalog; create policy skills_catalog_admin on public.skills_catalog for all to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists user_skills_own on public.user_skills; create policy user_skills_own on public.user_skills for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists assessments_own on public.skill_assessments;
drop policy if exists assessments_read_own on public.skill_assessments; create policy assessments_read_own on public.skill_assessments for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists assessment_items_own on public.skill_assessment_items;
drop policy if exists assessment_items_read_own on public.skill_assessment_items; create policy assessment_items_read_own on public.skill_assessment_items for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists roadmaps_own on public.roadmaps; create policy roadmaps_own on public.roadmaps for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists milestones_own on public.roadmap_milestones; create policy milestones_own on public.roadmap_milestones for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()) and exists (select 1 from public.roadmaps p where p.id = roadmap_id and p.user_id = (select auth.uid())));
drop policy if exists opportunities_read on public.opportunities; create policy opportunities_read on public.opportunities for select to authenticated using (status = 'published' or (select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists opportunities_admin on public.opportunities; create policy opportunities_admin on public.opportunities for all to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin') with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists saves_own on public.saved_opportunities; create policy saves_own on public.saved_opportunities for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()) and exists (select 1 from public.opportunities p where p.id = opportunity_id and p.status = 'published'));
drop policy if exists applications_own on public.applications;
drop policy if exists applications_read_own on public.applications; create policy applications_read_own on public.applications for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists applications_create_own on public.applications;
drop policy if exists applications_published_opportunity on public.applications;
create policy applications_create_own on public.applications for insert to authenticated with check (user_id = (select auth.uid()) and status in ('draft','ready_to_submit') and exists (select 1 from public.opportunities p where p.id = opportunity_id and p.status = 'published'));
drop policy if exists applications_update_draft_own on public.applications; create policy applications_update_draft_own on public.applications for update to authenticated using (user_id = (select auth.uid()) and status in ('draft','ready_to_submit')) with check (user_id = (select auth.uid()) and status in ('draft','ready_to_submit'));
drop policy if exists application_events_read_own on public.application_events; create policy application_events_read_own on public.application_events for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists conversations_own on public.ai_conversations; create policy conversations_own on public.ai_conversations for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists messages_own on public.ai_messages; create policy messages_own on public.ai_messages for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists actions_own_read on public.ai_action_requests; create policy actions_own_read on public.ai_action_requests for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists notifications_own on public.notifications; create policy notifications_own on public.notifications for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists notifications_update_own on public.notifications; create policy notifications_update_own on public.notifications for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
revoke update on public.notifications from authenticated;
grant update (read_at) on public.notifications to authenticated;
drop policy if exists audit_read_own on public.audit_logs; create policy audit_read_own on public.audit_logs for select to authenticated using (user_id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists usage_read_own on public.ai_usage; create policy usage_read_own on public.ai_usage for select to authenticated using (user_id = (select auth.uid()));

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('avatars','avatars',true,5242880,array['image/jpeg','image/png','image/webp']),
       ('private-documents','private-documents',false,20971520,array['application/pdf','image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
drop policy if exists avatar_read on storage.objects; create policy avatar_read on storage.objects for select using (bucket_id = 'avatars');
drop policy if exists avatar_insert_own on storage.objects; create policy avatar_insert_own on storage.objects for insert to authenticated with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists avatar_update_own on storage.objects; create policy avatar_update_own on storage.objects for update to authenticated using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text) with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists avatar_delete_own on storage.objects; create policy avatar_delete_own on storage.objects for delete to authenticated using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
drop policy if exists private_documents_own on storage.objects; create policy private_documents_own on storage.objects for all to authenticated using (bucket_id = 'private-documents' and (storage.foldername(name))[1] = (select auth.uid())::text) with check (bucket_id = 'private-documents' and (storage.foldername(name))[1] = (select auth.uid())::text);

alter table public.notifications replica identity full;
do $$ begin alter publication supabase_realtime add table public.notifications; exception when duplicate_object then null; when undefined_object then null; end $$;
