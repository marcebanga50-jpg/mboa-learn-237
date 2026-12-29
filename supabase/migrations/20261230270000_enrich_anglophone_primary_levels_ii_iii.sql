-- Enrich Anglophone primary Level II (Class Three/Four) and Level III
-- (Class Five/Six) with MINEDUB 2018 weekly teaching hours and topic modules.
-- Level II hours are copied from the comparative time-allocation table
-- explicitly listing Level 2 in the Level III curriculum; recheck against the
-- dedicated Level II table before final approval.

update public.curriculum_program_versions v
set weekly_hours = case p.subject_name
 when 'English Language and Literature' then case when p.class_name in ('Class Three','Class Four') then 7.5 else 6.0 end
 when 'Mathematics' then case when p.class_name in ('Class Three','Class Four') then 3.0 else 4.5 end
 when 'Science and Technology' then case when p.class_name in ('Class Three','Class Four') then 3.0 else 4.5 end
 when 'Français' then case when p.class_name in ('Class Three','Class Four') then 4.5 else 3.0 end
 when 'Social Studies' then 1.5
 when 'Vocational Studies' then 3.0
 when 'Arts' then 1.5
 when 'Physical Education and Sports' then 1.5
 when 'National Languages and Cultures' then 1.5
 when 'Information and Communication Technologies (ICTs)' then 3.0
end,
extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || case
 when p.class_name in ('Class Three','Class Four') then jsonb_build_array('Horaires Level II copiés depuis le tableau comparatif des niveaux du curriculum MINEDUB 2018 Level III; à recouper avec le tableau horaire du document Level II avant approbation.')
 else jsonb_build_array('Horaires Level III renseignés depuis le tableau officiel de répartition hebdomadaire du curriculum 2018; horaires distincts du niveau II.')
end
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class Three','Class Four','Class Five','Class Six')
and p.source_url like '%Level%';

with additions(subsystem,class_group,subject_name,position,title,description,start_page,end_page) as (
values
('anglophone','II','English Language and Literature',5,'Polite Language and Listening Comprehension','Use polite requests and responses; listen to texts, stories, songs and telephone conversations and carry out related tasks.',41,42),
('anglophone','II','English Language and Literature',6,'Reading, Handwriting and Spelling','Read age-appropriate texts; copy short passages legibly; use dictionary spelling and punctuation conventions.',43,47),
('anglophone','II','Mathematics',5,'Number and Numeration','Class Three: count, read and rank numbers 101–500; Class Four: numbers 501–1000 and multiples.',42,42),
('anglophone','II','Social Studies',4,'Human Geography and Communities','Identify groups and communities in Cameroon, describe local activities and respect cultural origins.',71,74),
('anglophone','II','National Languages and Cultures',2,'Occupations and Local Cultural Knowledge','Describe occupations and activities in the community and value national languages.',85,87),
('anglophone','II','Science and Technology',5,'Health, Drugs and Accident Prevention','Identify types of drugs, question self-medication and distinguish minor accidents such as burns and scalds.',53,60),
('anglophone','III','Mathematics',5,'Sets and Logic','Classify objects and numbers into sets; use set symbols, diagrams and logical relationships to solve problems.',51,53),
('anglophone','III','Science and Technology',5,'Environmental Health and Safety','Study health, hygiene, environmental hazards and preventive practices in daily life.',54,62),
('anglophone','III','English Language and Literature',5,'Literature and Reading Comprehension','Read and discuss adventure stories, short plays, poems and other texts; interpret meaning and relationships.',41,50),
('anglophone','III','Social Studies',4,'History','Study historical periods, early civilizations, the Renaissance, inventions, exploration and the partition of Africa.',74,76),
('anglophone','III','Social Studies',5,'Physical and Human Geography','Study plans and maps, Cameroon and Africa, planetary systems, climate, population, settlements and migration.',76,80),
('anglophone','III','Vocational Studies',2,'Making and Moulding Objects','Use materials from the environment to make ropes, balls, brooms, blinds, models, pots and other objects.',81,86),
('anglophone','III','Vocational Studies',3,'Decoration and Weaving','Create decorations and weave useful objects with locally available materials.',81,86),
('anglophone','III','Arts',3,'Visual Arts and Creative Production','Explore drawing, painting, design and visual expression through practical creative work.',87,88),
('anglophone','III','Arts',4,'Performing Arts','Explore music, rhythm, singing, movement and performance.',88,89),
('anglophone','III','Physical Education and Sports',3,'Athletics and Movement','Practise movement, athletic activities and physical coordination.',89,90),
('anglophone','III','Physical Education and Sports',4,'Games and Team Sports','Participate in games and team activities while respecting rules and cooperation.',90,91),
('anglophone','III','National Languages and Cultures',2,'Oral Traditions and Cultural Expression','Develop knowledge of national languages and cultures through oral expression and cultural practices.',91,93),
('anglophone','III','Information and Communication Technologies (ICTs)',2,'Digital Tools and Productivity','Identify and use ICT tools for basic word processing, spreadsheets and digital tasks.',95,99)
), targets as (
select v.id version_id,a.* from additions a
join public.curriculum_programs p on p.subject_name=a.subject_name
join public.curriculum_program_versions v on v.program_id=p.id
where p.subsystem=a.subsystem and p.education_order='primary'
and p.class_name in (case when a.class_group='II' then 'Class Three' else 'Class Five' end,
                     case when a.class_group='II' then 'Class Four' else 'Class Six' end)
and p.source_url like case when a.class_group='II' then '%Level2_class3-4.pdf%' else '%Level_Three_class5-6.pdf%' end
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,title,description,start_page,end_page from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);

update public.curriculum_program_versions v
set anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Les contenus spécifiques Class 3/Class 4 et Class 5/Class 6 sont présentés dans des colonnes distinctes; les modules ajoutés regroupent certains thèmes et ne constituent pas une transcription exhaustive de chaque résultat attendu.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class Three','Class Four','Class Five','Class Six')
and p.source_url like '%Level%';
