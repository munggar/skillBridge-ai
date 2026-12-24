-- Existing policies still apply. New projects do not grant Data API access implicitly.
grant usage on schema public to authenticated, service_role;
grant select on public.profiles, public.career_goals, public.skills_catalog, public.user_skills,
 public.skill_assessments, public.skill_assessment_items, public.roadmaps, public.roadmap_milestones,
 public.opportunities, public.saved_opportunities, public.applications, public.application_events,
 public.ai_conversations, public.ai_messages, public.ai_action_requests, public.notifications,
 public.ai_usage, public.audit_logs to authenticated, service_role;
grant insert,update on public.ai_conversations, public.ai_action_requests, public.applications,
 public.saved_opportunities to service_role;
grant insert on public.ai_messages,public.ai_usage,public.audit_logs,public.notifications,
 public.skill_assessments,public.skill_assessment_items,public.application_events,
 public.roadmaps,public.roadmap_milestones to service_role;
grant insert,update,delete on public.opportunities, public.skills_catalog to service_role,authenticated;
grant insert,update,delete on public.user_skills, public.career_goals, public.saved_opportunities to authenticated;
revoke insert,update,delete on public.applications,public.roadmaps,public.roadmap_milestones,public.ai_conversations from authenticated;
grant update(display_name,headline,location,avatar_path,privacy) on public.profiles to authenticated;
grant update(status,completed_at) on public.roadmap_milestones to authenticated;
grant insert(user_id,opportunity_id,cover_letter,resume_path,metadata,idempotency_key),
 update(user_id,opportunity_id,cover_letter,resume_path,metadata,idempotency_key) on public.applications to authenticated;
alter policy opportunities_read on public.opportunities using (
 status='published' and published_at<=now() and (expires_at is null or expires_at>now())
 and (source_name<>'DEMO-AUDIT' or source_reference=auth.uid()::text)
 or auth.jwt()->'app_metadata'->>'role'='admin');
alter table public.opportunities add constraint publication_details check
 (status<>'published' or (published_at is not null and btrim(source_name)<>'' and btrim(company)<>'' and btrim(title)<>'' and btrim(description)<>'' and (expires_at is null or expires_at>published_at))) not valid;
alter policy applications_create_own on public.applications with check (
 user_id=auth.uid() and status='draft' and (resume_path is null or split_part(resume_path,'/',1)=auth.uid()::text)
 and exists(select 1 from public.opportunities o where o.id=opportunity_id and o.status='published'));
alter policy applications_update_draft_own on public.applications using(user_id=auth.uid() and status='draft')
 with check (user_id=auth.uid() and status='draft' and (resume_path is null or split_part(resume_path,'/',1)=auth.uid()::text)
 and exists(select 1 from public.opportunities o where o.id=opportunity_id and o.status='published'));

create function public.set_active_goal(p_title text,p_skills jsonb) returns public.career_goals
language plpgsql security invoker set search_path='' as $$
declare g public.career_goals;
begin
 perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text,0));
 update public.career_goals set is_active=false where user_id=auth.uid() and is_active;
 insert into public.career_goals(user_id,title,required_skills) values(auth.uid(),btrim(p_title),p_skills) returning * into g;
 return g;
end $$;
revoke execute on function public.set_active_goal from public,anon;
grant execute on function public.set_active_goal to authenticated;

create function public.workflow_event() returns trigger language plpgsql security definer set search_path='' as $$
declare label text;
begin
 case tg_table_name
 when 'applications' then
  insert into public.application_events(application_id,user_id,status,note) values(new.id,new.user_id,'draft','Draf dibuat.');
  label:='Draf lamaran dibuat';
 when 'roadmap_milestones' then
  if new.status=old.status then return new; end if;
  label:='Progres diperbarui · '||new.status;
 when 'skill_assessments' then label:='Analisis keterampilan selesai';
 when 'roadmaps' then label:='Roadmap disimpan';
 when 'ai_action_requests' then
  label:='Tindakan Kiko · '||new.status;
  insert into public.audit_logs(user_id,actor_id,action,resource_type,resource_id,metadata)
    values(new.user_id,new.user_id,'ai_action_'||new.status,'ai_action_request',new.id::text,jsonb_build_object('tool',new.tool_name));
 end case;
 insert into public.notifications(user_id,type,title,body,data)
 values(new.user_id,tg_table_name,label,case when tg_table_name in ('roadmaps','roadmap_milestones') then to_jsonb(new)->>'title' else 'Lihat riwayat aktivitas untuk detail.' end,jsonb_build_object('id',new.id));
 return new;
end $$;
revoke execute on function public.workflow_event from public,anon,authenticated;
create trigger draft_created after insert on public.applications for each row execute function public.workflow_event();
create trigger milestone_changed after update of status on public.roadmap_milestones for each row execute function public.workflow_event();
create trigger assessment_created after insert on public.skill_assessments for each row execute function public.workflow_event();
create trigger roadmap_created after insert on public.roadmaps for each row execute function public.workflow_event();
create trigger action_changed after insert or update of status on public.ai_action_requests for each row execute function public.workflow_event();

create function public.record_application(p_uid uuid,p_id uuid,p_status text,p_note text,p_evidence text)
returns public.applications language plpgsql security definer set search_path='' as $$
declare a public.applications; prev text;
begin
 select * into a from public.applications where id=p_id and user_id=p_uid for update;
 if not found then raise exception 'not_found'; end if;
 prev:=a.status;
 if not (
  (prev='draft' and p_status='ready_to_submit') or
  (prev='ready_to_submit' and p_status='submitted') or
  (prev='submitted' and p_status='under_review') or
  (prev in ('submitted','under_review') and p_status='interview') or
  (prev in ('submitted','under_review','interview') and p_status in ('accepted','rejected')) or
  (prev not in ('accepted','rejected','withdrawn') and p_status='withdrawn')
 ) or p_status is null then raise exception 'transition_conflict'; end if;
 if p_status='ready_to_submit' and (btrim(a.cover_letter)='' or not exists(
 select 1 from storage.objects where bucket_id='private-documents' and name=a.resume_path and split_part(name,'/',1)=p_uid::text
 )) then raise exception 'resume_required'; end if;
 if p_status not in ('ready_to_submit','withdrawn') and coalesce(btrim(p_evidence),'')='' then raise exception 'evidence_required'; end if;
 update public.applications set status=p_status where id=p_id returning * into a;
 insert into public.application_events(application_id,user_id,status,note,evidence_reference)
 values(p_id,p_uid,p_status,left(coalesce(p_note,''),1000),left(p_evidence,500));
 insert into public.notifications(user_id,type,title,body,data) values(p_uid,'application_status','Status lamaran diperbarui',p_status,jsonb_build_object('application_id',p_id));
 insert into public.audit_logs(user_id,actor_id,action,resource_type,resource_id,metadata)
 values(p_uid,p_uid,'application_status_changed','application',p_id::text,jsonb_build_object('from',prev,'to',p_status));
 return a;
end $$;

create function public.store_analysis(p_uid uuid,p_goal uuid,p_summary text,p_items jsonb,p_provider text,p_model text,p_input int,p_output int)
returns public.skill_assessments language plpgsql security invoker set search_path='' as $$
declare a public.skill_assessments;
begin
 if not exists(select 1 from public.career_goals where id=p_goal and user_id=p_uid and is_active)
 or coalesce(jsonb_array_length(p_items),0) not between 1 and 40 then raise exception 'invalid_analysis'; end if;
 insert into public.skill_assessments(user_id,career_goal_id,status,summary,provider,usage_tokens)
 values(p_uid,p_goal,'completed',p_summary,p_provider,p_input+p_output) returning * into a;
 insert into public.skill_assessment_items(assessment_id,user_id,skill_name,level,coverage,feedback,evidence)
 select a.id,p_uid,i.skill_name,i.level,i.coverage,i.feedback,i.evidence from jsonb_to_recordset(p_items)
 as i(skill_name text,level smallint,coverage text,feedback text,evidence jsonb);
 insert into public.ai_usage(user_id,provider,model,input_tokens,output_tokens) values(p_uid,p_provider,p_model,p_input,p_output);
 return a;
end $$;
create function public.decide_action(p_uid uuid,p_id uuid,p_decision text,p_edit jsonb,p_version timestamptz)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare a public.ai_action_requests; x jsonb; out_id uuid; payload jsonb; new_state text; goal uuid;
begin
 select * into a from public.ai_action_requests where id=p_id and user_id=p_uid for update;
 if not found then raise exception 'not_found'; end if;
 if a.status='executed' and p_decision='approve' then
  return jsonb_build_object('action',to_jsonb(a),'result',a.result,'replayed',true);
 end if;
 if a.status not in ('pending_approval','edited') or p_decision not in ('approve','edit','reject') or p_decision is null
 then raise exception 'transition_conflict'; end if;
 if a.expires_at<=clock_timestamp() then new_state:='expired';
 elsif p_version is distinct from a.updated_at then raise exception 'transition_conflict';
 elsif p_decision='reject' then new_state:='rejected';
 else
  x:=case when p_decision='edit' then p_edit else coalesce(a.edited_arguments,a.arguments) end;
  if jsonb_typeof(x) is distinct from 'object' or not coalesce(case a.tool_name
    when 'generate_career_roadmap' then length(btrim(x->>'title')) between 1 and 160
     and jsonb_array_length(x->'milestones') between 1 and 20
     and not exists(select from jsonb_array_elements(x->'milestones') m where length(btrim(coalesce(m->>'title',''))) not between 1 and 160)
    when 'save_opportunity' then x->>'opportunity_id' is not null
    when 'create_application_draft' then length(btrim(x->>'cover_letter')) between 1 and 6000
    when 'update_application_status' then x->>'status' in ('ready_to_submit','withdrawn')
      and exists(select from public.applications where id=(x->>'application_id')::uuid and user_id=p_uid)
    else false end,false)
  then raise exception 'invalid_action'; end if;
  if a.tool_name in ('create_application_draft','save_opportunity') and not exists(
    select from public.opportunities where id=(x->>'opportunity_id')::uuid and status='published' and published_at<=now()
     and (expires_at is null or expires_at>now()) and (source_name<>'DEMO-AUDIT' or source_reference=p_uid::text)
  ) then raise exception 'invalid_action'; end if;
  if p_decision='edit' then new_state:='edited';
  else
   update public.ai_action_requests set status='approved' where id=p_id;
   begin
    case a.tool_name
     when 'generate_career_roadmap' then
      select id into goal from public.career_goals where user_id=p_uid and is_active order by created_at desc limit 1;
      if goal is null then raise exception 'goal_required'; end if;
      insert into public.roadmaps(user_id,career_goal_id,title,summary,source)
      values(p_uid,goal,x->>'title',left(coalesce(x->>'summary',''),2000),'career_agent_approved') returning id into out_id;
      insert into public.roadmap_milestones(roadmap_id,user_id,title,description,sequence)
       select out_id,p_uid,m->>'title',left(coalesce(m->>'description',''),1000),n
       from jsonb_array_elements(x->'milestones') with ordinality t(m,n);
     when 'save_opportunity' then
      out_id:=(x->>'opportunity_id')::uuid;
      insert into public.saved_opportunities(user_id,opportunity_id) values(p_uid,out_id) on conflict do nothing;
     when 'create_application_draft' then
      insert into public.applications(user_id,opportunity_id,cover_letter,idempotency_key)
      values(p_uid,(x->>'opportunity_id')::uuid,x->>'cover_letter','flutter-'||p_uid||'-'||(x->>'opportunity_id')) returning id into out_id;
     when 'update_application_status' then
      out_id:=(x->>'application_id')::uuid;
      perform public.record_application(p_uid,out_id,x->>'status',x->>'note',null);
    end case;
    new_state:='executed'; payload:=jsonb_build_object('id',out_id,'tool',a.tool_name);
   exception when others then
    new_state:='failed'; payload:=jsonb_build_object('code',case when sqlerrm in ('goal_required','resume_required','transition_conflict') then sqlerrm when sqlstate='23505' then 'duplicate' else 'execution_failed' end);
   end;
  end if;
 end if;
 update public.ai_action_requests set status=new_state, result=payload,
  edited_arguments=case when new_state='edited' then x else edited_arguments end where id=p_id returning * into a;
 insert into public.ai_messages(user_id,conversation_id,role,content)
 values(p_uid,a.conversation_id,'assistant','Kiko · '||a.tool_name||' · '||new_state);
 return jsonb_build_object('action',to_jsonb(a),'result',payload,'requires_confirmation',new_state='edited');
end $$;
revoke execute on function public.record_application,public.store_analysis,public.decide_action from public,anon,authenticated;
grant execute on function public.record_application,public.store_analysis,public.decide_action to service_role;
notify pgrst,'reload schema';
