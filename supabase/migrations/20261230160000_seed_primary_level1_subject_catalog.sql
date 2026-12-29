-- MBOA LEARN 237: primary-level subject catalogue for SIL/CP and Class One/Two.
-- Curriculum editions dated 2018. Files are third-party hosted copies bearing MINEDUB ownership markings.
-- Keep records in needs_review; subject titles are catalogued, not yet fully extracted per class.
with sources as (
  select 'francophone'::text subsystem,'Niveau 1 — SIL/CP'::text level_name,
    'https://champions-edicef-cle.com/fichiers/Curriculum-SIL-CP.pdf'::text source_url,
    'Curriculum de l’enseignement primaire francophone camerounais — Niveau 1 (SIL-CP), 2018'::text source_title,
    'Champions-EDICEF CLE (copie hébergée hors du domaine ministériel)'::text hosted_by,
    'Ministère de l’Éducation de Base'::text authority,
    unnest(array['Langue française','English language','Langues et cultures nationales','Initiation aux mathématiques','Initiation aux sciences et à la technologie','Technologies de l’information et de la communication','Sciences humaines et sociales','Éducation artistique']) subject_name,
    unnest(array['fr','en','fr','fr','fr','fr','fr','fr']) language_code
  union all
  select 'anglophone','Level I — Class 1/2',
    'https://s3.eu-west-2.amazonaws.com/ebase-bucket/branding/Cameroon-Primary-School-_Level_One.pdf?v=1744208110',
    'Cameroon Primary School Curriculum — English Subsystem, Level I (Class 1 & Class 2), 2018',
    'eBASE Learning (copie hébergée hors du domaine ministériel)',
    'Ministry of Basic Education',
    unnest(array['English Language and Literature','Mathematics','Science and Technology','Français','Social Studies','Vocational Studies','Arts','Physical Education and Sports','National Languages and Cultures','Information and Communication Technologies (ICTs)']),
    unnest(array['en','en','en','fr','en','en','en','en','en','en'])
), class_map as (
  select 'francophone'::text subsystem,'SIL'::text class_name union all
  select 'francophone','CP' union all
  select 'anglophone','Class One' union all
  select 'anglophone','Class Two'
), records as (
  select s.*,c.class_name from sources s join class_map c using(subsystem)
)
insert into public.curriculum_programs
(country_code,education_system,subsystem,education_order,level_name,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
select 'CM','Cameroon',r.subsystem,'primary',r.level_name,r.class_name,r.subject_name,r.language_code,r.authority,'third_party_copy',r.source_url,r.source_title,r.hosted_by,'needs_review',
'Copie du curriculum 2018 portant les mentions de propriété MINEDUB, hébergée par un tiers. Le titre disciplinaire est relevé du sommaire officiel. Vérification complète des contenus, volumes horaires et affectation précise par classe requise avant approbation.'
from records r
where not exists(select 1 from public.curriculum_programs p where p.subsystem=r.subsystem and p.education_order='primary' and p.class_name=r.class_name and p.subject_name=r.subject_name and p.source_url=r.source_url);
