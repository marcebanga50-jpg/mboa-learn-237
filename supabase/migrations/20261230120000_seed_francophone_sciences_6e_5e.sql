-- Seed the exact MINESEC 6e/5e science syllabus modules and official workload values.
-- Imported records deliberately remain needs_review; publication requires human validation.
with syllabus(class_name,annual_hours,weekly_hours,coefficient,modules) as (
 values
 ('6e',50::numeric,2::numeric,2::numeric,
 '[{"position":1,"title":"Le monde vivant","hours":10},{"position":2,"title":"La matière : ses propriétés et ses transformations","hours":4},{"position":3,"title":"L’énergie : ses sources et sa gestion","hours":14},{"position":4,"title":"L’éducation à la santé","hours":5.5},{"position":5,"title":"L’éducation à l’environnement et au développement durable","hours":6.5},{"position":6,"title":"Technologie","hours":10}]'::jsonb),
 ('5e',50::numeric,2::numeric,2::numeric,
 '[{"position":1,"title":"Le monde vivant","hours":12},{"position":2,"title":"La matière : ses propriétés et ses transformations","hours":2},{"position":3,"title":"L’énergie : ses sources et sa gestion","hours":3},{"position":4,"title":"L’éducation à la santé","hours":7},{"position":5,"title":"L’éducation à l’environnement et au développement durable","hours":7},{"position":6,"title":"Technologie","hours":19}]'::jsonb)
), inserted_programs as (
 insert into public.curriculum_programs
 (country_code,education_system,subsystem,education_order,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
 select 'CM','cameroon','francophone','secondary_general',s.class_name,
 'Sciences (PCT et SVTEEHB)','fr','Ministère des Enseignements Secondaires','official_ministry',
 'https://files.minesec.gov.cm/2d/sciences.pdf?download_token=e906ba864264924cbb698d1dbfbc4c26dc7a5d9f3bc900e1ffa95426444c9120','Programmes de Sciences — classes de 6e et 5e (PCT et SVTEEHB), août 2014','MINESEC — plateforme documentaire officielle','needs_review',
 'Extraction initiale des modules, volumes et références de pages. Vérification humaine complète du PDF requise avant publication.'
 from syllabus s
 where not exists (select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name=s.class_name and p.subject_name='Sciences (PCT et SVTEEHB)' and p.source_url='https://files.minesec.gov.cm/2d/sciences.pdf?download_token=e906ba864264924cbb698d1dbfbc4c26dc7a5d9f3bc900e1ffa95426444c9120')
 returning id,class_name
), programs as (
 select id,class_name from inserted_programs
 union all
 select p.id,p.class_name from public.curriculum_programs p
 where p.subsystem='francophone' and p.education_order='secondary_general'
 and p.subject_name='Sciences (PCT et SVTEEHB)' and p.source_url='https://files.minesec.gov.cm/2d/sciences.pdf?download_token=e906ba864264924cbb698d1dbfbc4c26dc7a5d9f3bc900e1ffa95426444c9120'
), versions as (
 insert into public.curriculum_program_versions
 (program_id,version_label,annual_hours,weekly_hours,coefficient,source_page_count,anomalies,extracted_text_status,is_current)
 select p.id,'Août 2014',s.annual_hours,s.weekly_hours,s.coefficient,23,'[]'::jsonb,'partially_checked',true
 from programs p join syllabus s using(class_name)
 where not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='Août 2014')
 returning id,program_id
), all_versions as (
 select id,program_id from versions
 union all
 select v.id,v.program_id from public.curriculum_program_versions v
 join programs p on p.id=v.program_id where v.version_label='Août 2014'
)
insert into public.curriculum_modules(program_version_id,position,module_title,duration_hours,source_page_start,source_page_end)
select v.id,(m->>'position')::int,m->>'title',(m->>'hours')::numeric,12,13
from all_versions v join programs p on p.id=v.program_id
join syllabus s using(class_name)
cross join lateral jsonb_array_elements(s.modules) m
where not exists(select 1 from public.curriculum_modules cm where cm.program_version_id=v.id and cm.position=(m->>'position')::int);
