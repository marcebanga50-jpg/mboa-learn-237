-- MBOA LEARN 237: Francophone general geography, classes 6e and 5e.
-- Source: MINESEC, Programmes d’études de 6e et 5e : Géographie, août 2014.
-- Keep entries in needs_review until a human verifies the complete source.
with source_rows as (
  select '6e'::text as class_name
  union all select '5e'
), ins_programs as (
  insert into public.curriculum_programs
  (country_code,education_system,subsystem,education_order,level_name,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_issued_on,source_hosted_by,verification_status,verification_notes)
  select 'CM','Cameroon','francophone','secondary_general','Premier cycle',s.class_name,'Géographie','fr','Ministère des Enseignements Secondaires','official_ministry',
  'https://files.minesec.gov.cm/2f/GEOGRAPHIE_6e_5e_ESG.pdf',
  'Programmes d’études de 6e et 5e : Géographie','2014-08-01','MINESEC — plateforme documentaire officielle','needs_review',
  'Extraction initiale des modules et durées visibles dans le programme officiel d’août 2014. Vérification humaine complète du PDF nécessaire. Le document indique 120 h au total (90 h enseignement/apprentissage et 30 h évaluation-correction-remédiation), alors que les durées des cinq modules récapitulés totalisent 86 h; anomalie conservée sans correction.'
  from source_rows s
  where not exists (select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name=s.class_name and p.subject_name='Géographie' and p.source_url like '%GEOGRAPHIE_6e_5e_ESG.pdf%')
  returning id,class_name
), programs as (
  select id,class_name from ins_programs
  union all
  select p.id,p.class_name from public.curriculum_programs p join source_rows s on s.class_name=p.class_name
  where p.subsystem='francophone' and p.education_order='secondary_general' and p.subject_name='Géographie' and p.source_url like '%GEOGRAPHIE_6e_5e_ESG.pdf%'
), versions as (
  insert into public.curriculum_program_versions
  (program_id,version_label,declared_revision_date,annual_hours,weekly_hours,coefficient,source_page_count,anomalies,extracted_text_status,is_current)
  select p.id,'Août 2014','2014-08-01',120,2,2,23,
  '[{"type":"duration_mismatch","detail":"Le document annonce 90 h d’enseignement/apprentissage et 30 h d’évaluation-correction-remédiation (120 h au total), tandis que les cinq durées de modules du tableau synoptique totalisent 86 h. Aucune répartition manquante n’a été inventée."}]'::jsonb,
  'partially_checked',true
  from programs p where not exists (select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='Août 2014')
  returning id,program_id
), all_versions as (
  select id,program_id from versions
  union all
  select v.id,v.program_id from public.curriculum_program_versions v join programs p on p.id=v.program_id where v.version_label='Août 2014'
), module_rows as (
  select '6e'::text class_name,1 position,'La Terre dans l’Univers' title,12::numeric hours,12::int page_start,13::int page_end
  union all select '6e',2,'Préservons notre environnement',14,13,14
  union all select '6e',3,'Protégeons-nous des colères de la nature',17,14,16
  union all select '5e',1,'L’Homme dans son milieu de vie',27,16,20
  union all select '5e',2,'L’occupation du milieu',16,20,22
)
insert into public.curriculum_modules(program_version_id,position,module_title,duration_hours,source_page_start,source_page_end)
select av.id,m.position,m.title,m.hours,m.page_start,m.page_end
from all_versions av join programs p on p.id=av.program_id join module_rows m on m.class_name=p.class_name
where not exists (select 1 from public.curriculum_modules cm where cm.program_version_id=av.id and cm.position=m.position);
