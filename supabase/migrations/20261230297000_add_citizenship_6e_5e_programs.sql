with program_rows(class_name) as (values ('6e'),('5e')),
ins_programs as (
 insert into public.curriculum_programs(country_code,education_system,subsystem,education_order,class_name,subject_name,language_code,authority_name,regulatory_reference,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
 select 'CM','cameroon','francophone','secondary_general',class_name,'Éducation à la citoyenneté','fr','MINESEC','Programme d’études de 6e et 5e : Éducation à la citoyenneté, août 2014','third_party_copy','https://www.scribd.com/document/771881600/ENS-20-0456-1','Programmes d’études de 6e et 5e : Éducation à la citoyenneté','Scribd (copie d’un document portant l’en-tête MINESEC)', 'needs_review','Copie hébergée par un tiers. Le document porte l’en-tête MINESEC / Inspection de pédagogie chargée de l’enseignement des sciences humaines, août 2014. À confronter à une copie officielle avant validation.'
 from program_rows r
 where not exists(select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name=r.class_name and p.subject_name='Éducation à la citoyenneté')
 returning id,class_name
),
program_ids as (
 select id,class_name from ins_programs
 union all
 select p.id,p.class_name from public.curriculum_programs p
 where p.subsystem='francophone' and p.education_order='secondary_general' and p.subject_name='Éducation à la citoyenneté' and p.class_name in ('6e','5e')
),
ins_versions as (
 insert into public.curriculum_program_versions(program_id,version_label,annual_hours,weekly_hours,coefficient,anomalies,extracted_text_status,is_current)
 select id,'MINESEC août 2014 — copie tierce',72,1,2,
 jsonb_build_array('Volume horaire global annoncé : 72 h, dont 50 h enseignement/apprentissage et 22 h évaluation-correction-remédiation. Source consultée via une copie tierce, pas le serveur officiel MINESEC.'),
 'partially_checked',true
 from program_ids p
 where not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='MINESEC août 2014 — copie tierce')
 returning id,program_id
),
version_ids as (
 select id,program_id from ins_versions
 union all
 select v.id,v.program_id from public.curriculum_program_versions v join program_ids p on p.id=v.program_id
 where v.version_label='MINESEC août 2014 — copie tierce'
),
module_rows(class_name,position,module_title,duration) as (values
('6e',1,'La vie familiale et scolaire',15),
('6e',2,'Faire face aux conflits',5),
('6e',3,'Les atteintes à la personne humaine',5),
('5e',1,'La promotion de l’intégration nationale',7),
('5e',2,'Les lieux d’intégration nationale',12),
('5e',3,'Les mass-média',6)
)
insert into public.curriculum_modules(program_version_id,position,module_title,duration_hours,module_description)
select v.id,m.position,m.module_title,m.duration,
'Module obligatoire selon le tableau synoptique du programme d’études MINESEC 6e–5e, août 2014. Durée telle qu’indiquée dans la copie consultée.'
from module_rows m join program_ids p on p.class_name=m.class_name join version_ids v on v.program_id=p.id
where not exists(select 1 from public.curriculum_modules cm where cm.program_version_id=v.id and cm.position=m.position);