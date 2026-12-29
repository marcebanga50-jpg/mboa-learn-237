-- MBOA LEARN 237: Francophone general History, classes 6e and 5e.
-- Source: MINESEC, Programmes d’études de 6e et 5e : Histoire, août 2014.
-- Keep entries in needs_review pending full human verification.
with src as (
 select '6e'::text class_name union all select '5e'
), newp as (
 insert into public.curriculum_programs
 (country_code,education_system,subsystem,education_order,level_name,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_issued_on,source_hosted_by,verification_status,verification_notes)
 select 'CM','Cameroon','francophone','secondary_general','Premier cycle',s.class_name,'Histoire','fr','Ministère des Enseignements Secondaires','official_ministry',
 'https://files.minesec.gov.cm/2g/HISTOIRE_6e_5e_ESG.pdf',
 'Programmes d’études de 6e et 5e : Histoire','2014-08-01','MINESEC — plateforme documentaire officielle','needs_review',
 'Extraction initiale du tableau synoptique du programme officiel. Les volumes des modules sont conservés tels que publiés. Vérification humaine complète nécessaire; le document présente des écarts entre tableau synoptique et certains volumes détaillés.'
 from src s where not exists(select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name=s.class_name and p.subject_name='Histoire' and p.source_url like '%HISTOIRE_6e_5e_ESG.pdf%')
 returning id,class_name
), programs as (
 select id,class_name from newp
 union all
 select p.id,p.class_name from public.curriculum_programs p join src s on s.class_name=p.class_name
 where p.subsystem='francophone' and p.education_order='secondary_general' and p.subject_name='Histoire' and p.source_url like '%HISTOIRE_6e_5e_ESG.pdf%'
), newv as (
 insert into public.curriculum_program_versions(program_id,version_label,declared_revision_date,annual_hours,weekly_hours,coefficient,anomalies,extracted_text_status,is_current)
 select p.id,'Août 2014','2014-08-01',120,2,2,
 '[{"type":"source_review_required","detail":"Volumes des modules du tableau synoptique et volumes détaillés du document à vérifier avant approbation."}]'::jsonb,
 'partially_checked',true
 from programs p where not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='Août 2014')
 returning id,program_id
), versions as (
 select id,program_id from newv
 union all
 select v.id,v.program_id from public.curriculum_program_versions v join programs p on p.id=v.program_id where v.version_label='Août 2014'
), module_rows as (
 select '6e'::text class_name,1 pos,'Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel' title,22::numeric hrs
 union all select '6e',2,'Le legs des civilisations anciennes d’Europe et d’Asie dans la pensée et l’édification du monde actuel',9
 union all select '6e',3,'L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',17
 union all select '5e',1,'Peuplement et organisation socio-politique du Cameroun',26
 union all select '5e',2,'L’âge d’or de l’Afrique',14
 union all select '5e',3,'Les relations entre l’Afrique et le reste du monde',20
)
insert into public.curriculum_modules(program_version_id,position,module_title,duration_hours)
select v.id,m.pos,m.title,m.hrs from versions v join programs p on p.id=v.program_id join module_rows m on m.class_name=p.class_name
where not exists(select 1 from public.curriculum_modules x where x.program_version_id=v.id and x.position=m.pos);
