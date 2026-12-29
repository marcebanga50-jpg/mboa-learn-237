-- MBOA LEARN 237: CP Francophone language and mathematics domains.
-- Secondary reference only: PASEC2019 report summarizing the 2018-2019 curriculum.
-- This is NOT the original official curriculum. No hours or missing curriculum details inferred.
with rows as (
 select 'Français'::text subject_name, 'Langue'::text level_name union all
 select 'Mathématiques','Domaine disciplinaire'
), ins as (
 insert into public.curriculum_programs
 (country_code,education_system,subsystem,education_order,level_name,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
 select 'CM','Cameroon','francophone','primary',r.level_name,'CP',r.subject_name,'fr','CONFEMEN / PASEC','independent_reference',
 'https://www.minedub.cm/wp-content/uploads/2023/06/Cameroun_Rapport_PASEC2019_Fr.pdf#page=37',
 'Évaluation PASEC2019 — Présentation du système éducatif et caractérisation du pilotage de la qualité',
 'MINEDUB — hébergement du rapport PASEC','needs_review',
 'Source secondaire d’analyse du curriculum primaire 2018-2019, et non le curriculum officiel original. Utilisée uniquement pour repérer les domaines explicitement décrits au CP. Aucun volume horaire ou programme officiel complet n’est inféré.'
 from rows r where not exists(select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='primary' and p.class_name='CP' and p.subject_name=r.subject_name and p.source_url like '%Cameroun_Rapport_PASEC2019_Fr.pdf%')
 returning id,subject_name
), programs as (
 select id,subject_name from ins
 union all
 select p.id,p.subject_name from public.curriculum_programs p join rows r on r.subject_name=p.subject_name
 where p.subsystem='francophone' and p.education_order='primary' and p.class_name='CP' and p.source_url like '%Cameroun_Rapport_PASEC2019_Fr.pdf%'
), vers as (
 insert into public.curriculum_program_versions(program_id,version_label,anomalies,extracted_text_status,is_current)
 select p.id,'Référence PASEC 2019 — curriculum 2018-2019','[]'::jsonb,'partially_checked',true
 from programs p where not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='Référence PASEC 2019 — curriculum 2018-2019')
 returning id,program_id
), allv as (
 select id,program_id from vers
 union all
 select v.id,v.program_id from public.curriculum_program_versions v join programs p on p.id=v.program_id where v.version_label='Référence PASEC 2019 — curriculum 2018-2019'
), modules as (
 select 'Français'::text subject_name,1 pos,'Lecture' title
 union all select 'Français',2,'Compréhension écrite'
 union all select 'Français',3,'Expression écrite'
 union all select 'Français',4,'Orthographe, grammaire et synthèse'
 union all select 'Français',5,'Compréhension de l’oral'
 union all select 'Français',6,'Expression orale'
 union all select 'Mathématiques',1,'Numération et opérations'
 union all select 'Mathématiques',2,'Géométrie et repérage dans l’espace'
 union all select 'Mathématiques',3,'Mesure'
 union all select 'Mathématiques',4,'Résolution de problèmes'
)
insert into public.curriculum_modules(program_version_id,position,module_title)
select v.id,m.pos,m.title from allv v join programs p on p.id=v.program_id join modules m on m.subject_name=p.subject_name
where not exists(select 1 from public.curriculum_modules x where x.program_version_id=v.id and x.position=m.pos);
