begin;
select plan(4);

insert into auth.users (id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values
 ('00000000-0000-0000-0000-000000000101','authenticated','authenticated','rls-a@example.test','test',now(),'{}','{}',now(),now()),
 ('00000000-0000-0000-0000-000000000102','authenticated','authenticated','rls-b@example.test','test',now(),'{}','{}',now(),now());
insert into public.career_goals(user_id,title) values
 ('00000000-0000-0000-0000-000000000101','Goal A'),
 ('00000000-0000-0000-0000-000000000102','Goal B');
insert into public.opportunities(id,title,company,source_name,status,description,published_at)
values ('00000000-0000-0000-0000-000000000201','Test opportunity','Test org','pgTAP','published','Test fixture',now());

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
select is((select count(*)::integer from public.career_goals), 1, 'user reads only their own goals');
select is((select count(*)::integer from public.career_goals where title = 'Goal B'), 0, 'user cannot read another user goal');
select throws_ok($$insert into public.career_goals(user_id,title) values ('00000000-0000-0000-0000-000000000102','cross account')$$, '42501', null, 'user cannot create data for another account');
select throws_ok($$insert into public.applications(user_id,opportunity_id,status) values ('00000000-0000-0000-0000-000000000101','00000000-0000-0000-0000-000000000201','submitted')$$, '42501', null, 'direct insert cannot bypass draft-only application status');
select * from finish();
rollback;
