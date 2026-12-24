-- Manual local seed only. Do not run as part of production migrations.
insert into public.opportunities(title, company, description, location, employment_type, source_name,source_reference,requirements, published_at,status)
select '[DEMO] Frontend Engineer','DEMO SkillBridge','Latihan lokal. Tidak menerima lamaran.','Remote','internship','DEMO','local-test-01',
'[{"name":"Flutter","importance":"Inti"},{"name":"SQL","importance":"Tambahan"}]'::jsonb,now(),'published'
where not exists(select from public.opportunities where source_reference='local-test-01');
