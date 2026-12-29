-- Supplemental Level I SIL/CP subjects missing from the initial catalogue.
-- MINEDUB 2018 curriculum source copy hosted by a third party.
insert into public.curriculum_programs
(subsystem,education_order,class_name,subject_name,language_code,authority_name,source_type,source_url,source_title,source_hosted_by,verification_status,verification_notes)
select 'francophone','primary',c.class_name,s.subject_name,'fr','Ministère de l’Éducation de Base','third_party_copy',
'https://champions-edicef-cle.com/fichiers/Curriculum-SIL-CP.pdf',
'Curriculum de l’enseignement primaire francophone camerounais — Niveau 1 (SIL-CP), 2018',
'Copie hébergée par un tiers; le document porte l’en-tête MINEDUB.','needs_review',
'Matière identifiée dans la table des matières du curriculum SIL-CP 2018; extraction détaillée à poursuivre.'
from (values ('SIL'),('CP')) c(class_name)
cross join (values ('Éducation physique et sportive'),('Développement personnel')) s(subject_name)
where not exists(select 1 from public.curriculum_programs p where p.subsystem='francophone' and p.education_order='primary' and p.class_name=c.class_name and p.subject_name=s.subject_name and p.source_url like '%Curriculum-SIL-CP.pdf%');

insert into public.curriculum_program_versions(program_id,version_label,source_page_count,anomalies,extracted_text_status,is_current)
select p.id,'Curriculum 2018 — Niveau I',136,
jsonb_build_array('Document SIL-CP commun aux deux classes; les tableaux distinguent explicitement les colonnes SIL et CP.','Volume horaire non recopié dans cette extraction.','Copie consultée hébergée par un tiers, document portant l’en-tête MINEDUB.'),
'partially_checked',true
from public.curriculum_programs p
where p.subsystem='francophone' and p.education_order='primary'
and p.subject_name in ('Éducation physique et sportive','Développement personnel')
and p.source_url like '%Curriculum-SIL-CP.pdf%'
and not exists(select 1 from public.curriculum_program_versions v where v.program_id=p.id and v.version_label='Curriculum 2018 — Niveau I');

-- Modules for the additional disciplines and English language.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('SIL','Éducation physique et sportive',1,'Activités athlétiques','Courir, sauter et lancer dans des situations ludiques adaptées.',122,122),
('CP','Éducation physique et sportive',1,'Activités athlétiques','Développer les habiletés de course, saut et lancer.',122,122),
('SIL','Éducation physique et sportive',2,'Sports collectifs','Jeux collectifs simples; coopération, respect des règles et des partenaires.',123,123),
('CP','Éducation physique et sportive',2,'Sports collectifs','Participer à des jeux collectifs en respectant règles, rôles et partenaires.',123,123),
('SIL','Éducation physique et sportive',3,'Techniques élémentaires d’autodéfense','Postures et gestes élémentaires de protection adaptés à l’âge.',124,124),
('CP','Éducation physique et sportive',3,'Techniques élémentaires d’autodéfense','Appliquer des gestes élémentaires de protection et de sécurité.',124,124),
('SIL','Développement personnel',1,'Artisanat et créations artistiques','Manipulation de matériaux et réalisation de créations manuelles simples.',127,128),
('CP','Développement personnel',1,'Artisanat et créations artistiques','Concevoir et réaliser des objets et créations à partir de matériaux du milieu.',127,128),
('SIL','Développement personnel',2,'Activités agropastorales','Découverte des activités agricoles et d’élevage; soin des plantes et animaux.',129,130),
('CP','Développement personnel',2,'Activités agropastorales','Participer à des activités de culture et d’élevage et prendre soin du vivant.',129,130),
('SIL','Développement personnel',3,'Activités domestiques','Gestes élémentaires de vie quotidienne, hygiène, rangement et entretien.',131,131),
('CP','Développement personnel',3,'Activités domestiques','Développer l’autonomie dans les activités domestiques et l’entretien du cadre de vie.',131,131),
('SIL','English language',1,'Listening and Speaking','Listen to and understand simple oral messages; participate in greetings, introductions, classroom exchanges, songs and short conversations.',45,47),
('SIL','English language',2,'Reading','Recognise letters and sounds; read familiar words and short simple sentences.',48,50),
('SIL','English language',3,'Writing','Trace and write letters and familiar words; copy and produce short written forms.',51,52),
('SIL','English language',4,'Grammar and Vocabulary','Acquire everyday vocabulary; use basic nouns, plurals and simple sentence patterns orally.',53,55),
('CP','English language',1,'Listening and Speaking','Listen, understand and respond in familiar situations; participate in short conversations and follow instructions.',45,47),
('CP','English language',2,'Reading','Read words, sentences and short texts; use sound-letter correspondences and understand meaning.',48,50),
('CP','English language',3,'Writing','Write letters, words and simple sentences in familiar contexts.',51,52),
('CP','English language',4,'Grammar and Vocabulary','Use basic parts of speech, plurals, verbs, adjectives and vocabulary to communicate.',53,55)
), targets as (
select v.id version_id,s.* from seed s
join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name=s.subject_name
 and p.subsystem='francophone' and p.education_order='primary'
 and p.source_url like '%Curriculum-SIL-CP.pdf%'
join public.curriculum_program_versions v on v.program_id=p.id and v.version_label='Curriculum 2018 — Niveau I'
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,module_title,module_description,page_start,page_end from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);
