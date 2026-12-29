-- Register 2018 MINEDUB primary Level II and III source editions.
-- These URLs are third-party resource hosts, not ministry-hosted originals.
with editions(subsystem,class_name,subject_name,language_code,source_url,source_title,source_hosted_by,page_count) as (
select 'francophone',c.class_name,s.subject_name,'fr',
case when c.class_name in ('CE1','CE2') then 'https://champions-edicef-cle.com/fichiers/Curriculum-CE.pdf' else 'https://s3.eu-west-2.amazonaws.com/ebase-bucket/branding/pages/curriculum-cm1-cm2-niveau-031-2.pdf?v=1745409675' end,
case when c.class_name in ('CE1','CE2') then 'Curriculum de l’enseignement primaire francophone camerounais — Niveau 2 (CE1-CE2), 2018' else 'Curriculum de l’enseignement primaire francophone camerounais — Niveau 3 (CM1-CM2), 2018' end,
case when c.class_name in ('CE1','CE2') then 'Copie consultée sur champions-edicef-cle.com; document portant l’en-tête MINEDUB.' else 'Copie consultée sur eBASE/S3; document portant l’en-tête MINEDUB.' end,
case when c.class_name in ('CE1','CE2') then 171 else 195 end
from (values ('CE1'),('CE2'),('CM1'),('CM2')) c(class_name)
cross join (values ('Français et littérature'),('English language'),('Langues et cultures nationales'),('Mathématiques'),('Sciences et technologies'),('Technologies de l’information et de la communication'),('Sciences humaines et sociales'),('Éducation artistique'),('Éducation physique et sportive'),('Développement personnel')) s(subject_name)
union all
select 'anglophone',c.class_name,s.subject_name,'en',
case when c.class_name in ('Class Three','Class Four') then 'https://s3.eu-west-2.amazonaws.com/ebase-bucket/branding/pages/Cameroon-Primary-School_English-Subsystem_Level2_class3-4.pdf?v=1744208191' else 'https://s3.eu-west-2.amazonaws.com/ebase-bucket/branding/Cameroon-Primary-School-_Level_Three_class5-6.pdf?v=1744208135' end,
case when c.class_name in ('Class Three','Class Four') then 'Cameroon Primary School Curriculum — English Subsystem, Level II: Class 3 & Class 4, 2018' else 'Cameroon Primary School Curriculum — English Subsystem, Level III: Class 5 & Class 6, 2018' end,
'Copie consultée sur eBASE/S3; document portant l’en-tête Ministry of Basic Education (MINEDUB).',
case when c.class_name in ('Class Three','Class Four') then 99 else 104 end
from (values ('Class Three'),('Class Four'),('Class Five'),('Class Six')) c(class_name)
cross join (values ('English Language and Literature'),('Mathematics'),('Science and Technology'),('Français'),('Social Studies'),('Vocational Studies'),('Arts'),('Physical Education and Sports'),('National Languages and Cultures'),('Information and Communication Technologies (ICTs)')) s(subject_name)
)
insert into public.curriculum_programs
(subsystem,education_order,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
select e.subsystem,'primary',e.class_name,e.subject_name,e.language_code,'Ministère de l’Éducation de Base (MINEDUB)','third_party_copy',
e.source_url,e.source_title,e.source_hosted_by,'needs_review',
'Source documentaire 2018 enregistrée. Les contenus détaillés, horaires et compétences doivent être extraits et vérifiés avant approbation.'
from editions e
where not exists(select 1 from public.curriculum_programs p where p.subsystem=e.subsystem and p.education_order='primary' and p.class_name=e.class_name and p.subject_name=e.subject_name and p.source_url=e.source_url);

with source_programs as (
select p.id,
case when p.class_name in ('CE1','CE2') then 171 when p.class_name in ('CM1','CM2') then 195 when p.class_name in ('Class Three','Class Four') then 99 else 104 end page_count,
case when p.class_name in ('CE1','CE2') then 'Niveau 2 — Curriculum 2018' when p.class_name in ('CM1','CM2') then 'Niveau 3 — Curriculum 2018' when p.class_name in ('Class Three','Class Four') then 'Level II — Curriculum 2018' else 'Level III — Curriculum 2018' end label
from public.curriculum_programs p
where p.education_order='primary' and p.class_name in ('CE1','CE2','CM1','CM2','Class Three','Class Four','Class Five','Class Six')
and p.verification_status='needs_review'
)
insert into public.curriculum_program_versions(program_id,version_label,source_page_count,anomalies,extracted_text_status,is_current)
select id,label,page_count,
jsonb_build_array('Source PDF consulté via un hébergeur tiers; provenance d’hébergement distincte de l’autorité éditrice MINEDUB.','Extraction des contenus et vérification des horaires à compléter.'),
'not_started',true
from source_programs sp
where not exists(select 1 from public.curriculum_program_versions v where v.program_id=sp.id and v.version_label=sp.label);

update public.curriculum_program_versions v
set source_page_count=136,
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Correction métadonnée : le PDF SIL-CP consulté comporte 136 pages, et non 135.')
from public.curriculum_programs p
where v.program_id=p.id and p.source_url like '%Curriculum-SIL-CP.pdf%' and v.source_page_count=135;
