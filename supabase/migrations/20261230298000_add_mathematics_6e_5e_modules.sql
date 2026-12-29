with classes(class_name) as (values('6e'),('5e')),
programs as (
 insert into public.curriculum_programs(country_code,education_system,subsystem,education_order,class_name,subject_name,language_code,authority_name,regulatory_reference,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
 select 'CM','cameroon','francophone','secondary_general',c.class_name,'Mathématiques','fr','MINESEC','Programmes d’études de 6e et 5e : Mathématiques, août 2014','third_party_copy','https://fr.scribd.com/document/608743278/PROGRAMME-MATH-6eme-5eme','Programmes d’études de 6e et 5e : Mathématiques','Scribd (copie d’un document portant l’en-tête MINESEC)','needs_review','Copie hébergée par un tiers ; le document porte l’en-tête MINESEC / Inspection de pédagogie chargée des sciences, août 2014. À confronter à une copie officielle avant validation.'
 from classes c
 where not exists(select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name=c.class_name and p.subject_name='Mathématiques')
 returning id,class_name
),
program_ids as (
 select id,class_name from programs
 union all
 select p.id,p.class_name from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='secondary_general' and p.subject_name='Mathématiques' and p.class_name in ('6e','5e')
),
versions as (
 insert into public.curriculum_program_versions(program_id,version_label,annual_hours,weekly_hours,coefficient,source_page_count,anomalies,extracted_text_status,is_current)
 select id,'MINESEC août 2014 — copie tierce',100,4,4,49,
 jsonb_build_array('Source consultée sur Scribd, non hébergée par MINESEC. Le tableau synoptique nomme le module 3 « Configurations élémentaires du plan », tandis que le développement du module l’intitule « Configurations et transformations élémentaires du plan » ; conserver cette divergence de la source.'),
 'partially_checked',true
 from program_ids p where not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='MINESEC août 2014 — copie tierce')
 returning id,program_id
),
version_ids as (
 select id,program_id from versions
 union all
 select v.id,v.program_id from public.curriculum_program_versions v join program_ids p on p.id=v.program_id where v.version_label='MINESEC août 2014 — copie tierce'
),
mods(position,module_title,duration) as (values
(1,'Relations et opérations fondamentales dans l’ensemble des nombres décimaux et des fractions',32),
(2,'Organisation et gestion des données',11),
(3,'Configurations élémentaires du plan',46),
(4,'Solides de l’espace',11)
)
insert into public.curriculum_modules(program_version_id,position,module_title,duration_hours,module_description)
select v.id,m.position,m.module_title,m.duration,
'Module du programme MINESEC Mathématiques 6e–5e, août 2014. Durée et intitulé repris du tableau synoptique. La transcription détaillée des ressources et activités reste à poursuivre.'
from version_ids v cross join mods m
where not exists(select 1 from public.curriculum_modules cm where cm.program_version_id=v.id and cm.position=m.position);