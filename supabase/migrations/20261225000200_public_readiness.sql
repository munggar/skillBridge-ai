-- No row rewrites. Existing and new clients can run during the function rollout.
set lock_timeout = '4s';

create index if not exists ai_rate_expiry_idx on public.ai_rate_buckets(window_start);
create index if not exists ai_recent_idx on public.ai_messages(user_id, created_at desc);
create index if not exists notifications_recent_idx on public.notifications(user_id, created_at desc);
create index if not exists active_goal_analysis_idx on public.skill_assessments(user_id, career_goal_id, created_at desc);
create index if not exists active_goal_roadmap_idx on public.roadmaps(user_id, career_goal_id, created_at desc);
create index if not exists opportunities_feed_idx on public.opportunities(published_at desc,id) where status='published';

-- The caller is the authenticated Edge Function. A failed turn must leave no
-- orphan question, conversation, notification, or pending write in the inbox.
create or replace function public.save_agent_turn(
  p_user uuid, p_conversation uuid, p_new boolean, p_question text, p_answer text,
  p_tools jsonb, p_actions jsonb, p_goal uuid
) returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  item jsonb;
  proposal public.ai_action_requests;
  pending jsonb := '[]';
  t timestamptz;
begin
  if p_question is null or length(btrim(p_question)) not between 1 and 4000
    or p_answer is null or length(btrim(p_answer)) not between 1 and 32000
    or jsonb_typeof(p_actions) is distinct from 'array'
    or jsonb_typeof(p_tools) is distinct from 'array'
    or jsonb_array_length(p_actions)>4 or jsonb_array_length(p_tools)>30
  then raise exception 'invalid_action'; end if;
  if p_new then
    insert into public.ai_conversations(id,user_id,title)
      values(p_conversation,p_user,left(p_question,80));
  end if;
  perform 1 from public.ai_conversations where id=p_conversation and user_id=p_user for update;
  if not found then raise exception 'not_found'; end if;

  t := clock_timestamp();
  insert into public.ai_messages(user_id,conversation_id,role,content,metadata,created_at)
  values (p_user,p_conversation,'user',p_question,'{}',t),
    (p_user,p_conversation,'assistant',p_answer,jsonb_build_object('tools',p_tools),t+interval '1 microsecond');

  for item in select * from jsonb_array_elements(p_actions) loop
    if coalesce(item->>'tool_name','') not in (
      'generate_career_roadmap','create_application_draft','save_opportunity','update_application_status'
    ) or jsonb_typeof(item->'arguments') is distinct from 'object'
      or not (p_tools ? (item->>'tool_name'))
    then raise exception 'invalid_action'; end if;
    if item->>'tool_name'='generate_career_roadmap' then
      perform pg_advisory_xact_lock(hashtextextended(p_user::text,0));
      if not exists(select 1 from public.career_goals where user_id=p_user and id=p_goal and is_active)
        then raise exception 'goal_changed'; end if;
      item := jsonb_set(item,'{arguments,career_goal_id}',to_jsonb(p_goal));
    end if;
    insert into public.ai_action_requests(user_id,conversation_id,tool_name,arguments,idempotency_key)
      values(p_user,p_conversation,item->>'tool_name',item->'arguments',item->>'idempotency_key')
      returning * into proposal;
    pending := pending || jsonb_build_array(to_jsonb(proposal));
  end loop;
  update public.ai_conversations set updated_at=clock_timestamp() where id=p_conversation and user_id=p_user;
  return jsonb_build_object('message',p_answer,'conversation_id',p_conversation,
    'pending_actions',pending,'tools',p_tools);
end $$;
revoke all on function public.save_agent_turn from public,anon,authenticated;
grant execute on function public.save_agent_turn to service_role;

-- Anchor the approval to the original goal, even after editing the proposal.
-- Older pending requests must still match the goal active at creation.
create or replace function public.guard_roadmap_goal() returns trigger
language plpgsql security definer set search_path='' as $$
declare current_goal public.career_goals;
begin
  perform pg_advisory_xact_lock(hashtextextended(old.user_id::text,0));
  select * into current_goal from public.career_goals where user_id=old.user_id
    and is_active order by created_at desc limit 1 for update;
  if not found or current_goal.created_at > old.created_at
     or (old.arguments ? 'career_goal_id' and
        (old.arguments->>'career_goal_id') is distinct from current_goal.id::text)
  then raise exception 'goal_changed'; end if;
  return new;
end $$;
revoke all on function public.guard_roadmap_goal from public,anon,authenticated;
drop trigger if exists guard_roadmap_goal on public.ai_action_requests;
create trigger guard_roadmap_goal before update of status on public.ai_action_requests
  for each row when (new.status='approved' and old.tool_name='generate_career_roadmap')
  execute function public.guard_roadmap_goal();
notify pgrst,'reload schema';
