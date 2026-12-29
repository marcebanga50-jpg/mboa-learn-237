-- Enrich Anglophone primary Level III (Class Five and Class Six)
-- from the 2018 MINEDUB curriculum PDF. Source URL is an eBASE/S3 copy;
-- the document itself identifies MINEDUB as the issuing authority.
update public.curriculum_program_versions v
set weekly_hours = case p.subject_name
 when 'English Language and Literature' then 6.0
 when 'Mathematics' then 4.5
 when 'Science and Technology' then 4.5
 when 'Français' then 3.0
 when 'Social Studies' then 1.5
 when 'Vocational Studies' then 3.0
 when 'Arts' then 1.5
 when 'Physical Education and Sports' then 1.5
 when 'National Languages and Cultures' then 1.5
 when 'Information and Communication Technologies (ICTs)' then 3.0
end,
extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Horaires Level III renseignés depuis le tableau officiel de répartition hebdomadaire du curriculum 2018; horaires distincts du niveau II.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class Five','Class Six')
and p.source_url like '%Level_Three_class5-6.pdf%';

with additions(subject_name,position,title,description,start_page,end_page) as (
values
('Mathematics',5,'Sets and Logic','Classify objects and numbers into sets; use set symbols, diagrams and logical relationships to solve problems.',51,53),
('Science and Technology',5,'Environmental Health and Safety','Study health, hygiene, environmental hazards and preventive practices in daily life.',54,62),
('English Language and Literature',5,'Literature and Reading Comprehension','Read and discuss adventure stories, short plays, poems and other texts; interpret meaning and relationships.',41,50),
('Social Studies',4,'History','Study historical periods, early civilizations, the Renaissance, inventions, exploration and the partition of Africa.',74,76),
('Social Studies',5,'Physical and Human Geography','Study plans and maps, Cameroon and Africa, planetary systems, climate, population, settlements and migration.',76,80),
('Vocational Studies',2,'Making and Moulding Objects','Use materials from the environment to make ropes, balls, brooms, blinds, models, pots and other objects.',81,86),
('Vocational Studies',3,'Decoration and Weaving','Create decorations and weave useful objects with locally available materials.',81,86),
('Arts',3,'Visual Arts and Creative Production','Explore drawing, painting, design and visual expression through practical creative work.',87,88),
('Arts',4,'Performing Arts','Explore music, rhythm, singing, movement and performance.',88,89),
('Physical Education and Sports',3,'Athletics and Movement','Practise movement, athletic activities and physical coordination.',89,90),
('Physical Education and Sports',4,'Games and Team Sports','Participate in games and team activities while respecting rules and cooperation.',90,91),
('National Languages and Cultures',2,'Oral Traditions and Cultural Expression','Develop knowledge of national languages and cultures through oral expression and cultural practices.',91,93),
('Information and Communication Technologies (ICTs)',2,'Digital Tools and Productivity','Identify and use ICT tools for basic word processing, spreadsheets and digital tasks.',95,99)
), targets as (
select v.id version_id,a.* from additions a
join public.curriculum_programs p on p.subject_name=a.subject_name
join public.curriculum_program_versions v on v.program_id=p.id
where p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class Five','Class Six')
and p.source_url like '%Level_Three_class5-6.pdf%'
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,title,description,start_page,end_page from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);

update public.curriculum_program_versions v
set extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Level III source includes class-specific Class 5 and Class 6 content columns; module summary records common topic groupings and is not a verbatim transcription of every learning outcome.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class Five','Class Six')
and p.source_url like '%Level_Three_class5-6.pdf%';
