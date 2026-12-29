-- Francophone primary Levels II and III: official 2018 weekly timetable
-- and missing National Languages & Cultures learning-unit records.
update public.curriculum_program_versions v
set weekly_hours = case p.subject_name
 when 'Mathématiques' then 5.0
 when 'Sciences et technologies' then 4.0
 when 'Sciences humaines et sociales' then 3.0
 when 'Français et littérature' then 5.0
 when 'English language' then 3.0
 when 'Langues et cultures nationales' then 2.0
 when 'Éducation artistique' then 1.0
 when 'Développement personnel' then 3.0
 when 'Éducation physique et sportive' then 2.0
 when 'Technologies de l’information et de la communication' then 2.0
end,
extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Horaires hebdomadaires du régime plein temps (30 h d’enseignement) relevés dans le tableau 2.1 du curriculum MINEDUB 2018 du niveau correspondant. Le régime mi-temps possède des quotas distincts; les valeurs ne doivent pas être utilisées pour un établissement à mi-temps.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='primary'
and p.class_name in ('CE1','CE2','CM1','CM2');

with units(class_group,position,title,description,page_start,page_end) as (
values
('II',1,'La maison','Famille et membres; alphabet général des langues camerounaises, syllabes et mots; description des types de maisons, de leurs parties et des matériaux de construction.',68,69),
('II',2,'Le village et la ville','Salutations et formules de politesse, demandes de service, jeux traditionnels, rites et communication en milieu multilingue.',69,70),
('II',3,'L’école','Décrire une journée scolaire et raconter les activités de l’école en mobilisant les formes temporelles prévues.',70,70),
('II',4,'Les métiers','Décrire les activités des artisans et comparer les activités des différents métiers de la communauté.',70,70),
('II',5,'Les voyages','Nommer les moyens de locomotion et expliquer le choix d’un moyen de déplacement avec le vocabulaire approprié.',70,70),
('II',6,'La santé','Nommer des maladies contagieuses liées à certaines pratiques et expliquer les modes de prévention.',70,71),
('II',7,'Les jeux','Nommer les jeux traditionnels, en expliquer les règles et décrire les jeux pratiqués dans la localité.',71,71),
('II',8,'Les communications','Identifier les outils traditionnels de communication et mettre en scène des situations de communication à distance ou de proximité.',71,72),
('III',1,'La nature','Développer la communication orale et écrite en langue nationale à partir du centre d’intérêt de la nature.',62,66),
('III',2,'Le village, la ville','Décrire les traditions, les pratiques communautaires et les réalités du village et de la ville.',62,66),
('III',3,'L’école','Mobiliser les ressources linguistiques et culturelles dans les situations de communication liées à l’environnement scolaire.',62,66),
('III',4,'Les métiers','Développer le vocabulaire et les échanges autour des métiers et des activités de la communauté.',62,66),
('III',5,'Les voyages','Communiquer autour des déplacements, des voyages et des moyens de locomotion.',62,66),
('III',6,'La santé','Mobiliser les ressources langagières et culturelles dans les situations liées à la santé.',62,66),
('III',7,'Sports et loisirs','Soutenir de brèves conversations et lire ou produire de courts textes liés aux sports et loisirs.',62,66),
('III',8,'Dans l’espace','Développer la communication écrite et orale dans les situations relatives à l’espace et à l’environnement.',62,66)
), targets as (
select v.id version_id,p.class_name,u.* from units u
join public.curriculum_programs p on p.subject_name='Langues et cultures nationales'
join public.curriculum_program_versions v on v.program_id=p.id
where p.subsystem='francophone' and p.education_order='primary'
and p.class_name in (case when u.class_group='II' then 'CE1' else 'CM1' end,
                     case when u.class_group='II' then 'CE2' else 'CM2' end)
and ((u.class_group='II' and p.source_url like '%Curriculum-CE.pdf%')
  or (u.class_group='III' and p.source_url like '%curriculum-cm1-cm2-niveau-031-2.pdf%'))
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,title,description,page_start,page_end from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);

update public.curriculum_program_versions v
set anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Les modules LCN sont organisés selon les huit centres d’intérêt du curriculum. Les objectifs communs et les différences CE1/CE2 ou CM1/CM2 doivent être détaillés dans les leçons; ces modules ne remplacent pas la transcription complète des tableaux de savoirs-faire.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='primary'
and p.class_name in ('CE1','CE2','CM1','CM2') and p.subject_name='Langues et cultures nationales';
