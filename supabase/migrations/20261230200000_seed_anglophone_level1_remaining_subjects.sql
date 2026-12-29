-- MBOA LEARN 237 — Level I English-subsystem additional curriculum modules.
-- Source: MINEDUB, Cameroon Primary School Curriculum, English Subsystem,
-- Level I (Class 1 & Class 2), 2018; third-party hosted PDF.
-- Extracted from printed pages 63–78. Values are curriculum unit headings/outcomes.
-- Hours are separately recorded from the curriculum weekly allocation table.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('Class One','Social Studies',1,'Citizenship and Social Values','Citizenship values, rights and duties, respect for rules and regulations, harmonious living and social responsibility.',63,63),
('Class Two','Social Studies',1,'Citizenship and Social Values','Citizenship values, rights and duties, respect for rules and regulations, harmonious living and social responsibility.',63,63),
('Class One','Social Studies',2,'Peace and Security Education','Notions of peace and security; people and institutions that promote peace and security; safety measures. Explain peace and security; identify relevant people/institutions; report suspected acts or objects and stay away from suspicious persons or objects.',63,63),
('Class Two','Social Studies',2,'Peace and Security Education','Notions of peace and security; people and institutions that promote peace and security; safety measures. Explain peace and security; identify relevant people/institutions; report suspected acts or objects and stay away from suspicious persons or objects.',63,63),
('Class One','Arts',1,'Visual Arts: Drawing and Colouring','Draw plain shapes and other objects; colour objects with appropriate colours; develop fine motor skills.',69,69),
('Class Two','Arts',1,'Visual Arts: Drawing and Colouring','Draw plain shapes and other objects; colour objects with appropriate colours; demonstrate dexterity in handling drawing materials.',69,69),
('Class One','Arts',2,'Visual Arts: Painting','Identify painting materials; produce paint from local materials; paint objects/surfaces; appreciate beauty and colour coordination.',69,69),
('Class Two','Arts',2,'Visual Arts: Painting','Produce paint from local materials; use more than one colour; interpret artwork; appreciate colour coordination.',69,69),
('Class One','Arts',3,'Performing Arts: Music and Rhythm','Sol-fa notation, songs and musical instruments; identify traditional instruments, sing respecting musical notes and play instruments; identify beats and respect rhythm.',69,69),
('Class Two','Arts',3,'Performing Arts: Music and Rhythm','Sol-fa notation, songs and musical instruments; identify notes, sing respecting musical notes, play instruments and produce beats while respecting rhythm.',69,69),
('Class One','Arts',4,'Performing Arts: Dance','Identify dance steps, practise different steps and dance gracefully.',69,69),
('Class Two','Arts',4,'Performing Arts: Dance','Practise different dance steps and dance gracefully.',69,69),
('Class One','Physical Education and Sports',1,'Movement and Rhythmic Activities','Walking, balancing, skipping, matching, galloping, hopscotch and dodging; display rhythmic movements and perform keep-fit exercises.',70,70),
('Class Two','Physical Education and Sports',1,'Movement and Rhythmic Activities','Walking, balancing, skipping, matching, galloping, hopscotch and dodging; display rhythmic movements and perform keep-fit exercises.',70,70),
('Class One','Physical Education and Sports',2,'Relays and Sprints','Relays: touch and run, line picking, tunnel, zigzag and shuttle. Sprint distances: 20m and 50m. Outcomes: stay attentive, help others and run fast over a given distance.',70,70),
('Class Two','Physical Education and Sports',2,'Relays and Sprints','Relays: touch and run, line picking, tunnel, zigzag and shuttle. Sprint distances: 50m and 60m. Outcomes: stay attentive, help others and run fast over a given distance.',70,70),
('Class One','Physical Education and Sports',3,'Jumps and Throws','Rope jump, high jump and long jump; shot put and javelin. Outcomes: cross obstacles, push off legs, manipulate/project objects and throw with good posture.',70,71),
('Class Two','Physical Education and Sports',3,'Jumps and Throws','Rope jump, high jump and long jump; shot put and javelin. Outcomes: cross obstacles, push off legs, manipulate/project objects and throw with good posture.',70,71),
('Class One','Physical Education and Sports',4,'Team Sports and Gymnastics','Football/handball, volleyball, basketball, table tennis and lawn tennis; cartwheel, forward/backward roll and head balance. Outcomes: identify basic rules, play with others and maintain stability.',71,71),
('Class Two','Physical Education and Sports',4,'Team Sports and Gymnastics','Football/handball, volleyball, basketball, table tennis and lawn tennis; cartwheel, forward/backward roll and head balance. Outcomes: identify basic rules and player roles, play with others and maintain stability.',71,71),
('Class One','National Languages and Cultures',1,'Language and Cultural Identity','Name one’s language, identify other languages in the community and name elements of one’s culture.',72,72),
('Class Two','National Languages and Cultures',1,'Language and Cultural Identity','Name one’s language, identify other languages in the community and name elements of one’s culture.',72,72),
('Class One','National Languages and Cultures',2,'Greetings, Polite Forms and Introductions','Greet people at different times of day; respond politely; introduce oneself and others.',72,72),
('Class Two','National Languages and Cultures',2,'Greetings, Polite Forms and Introductions','Greet people at different times of day; respond politely; introduce oneself and others.',72,72),
('Class One','National Languages and Cultures',3,'Traditional Life and Family','Describe traditional games, occupations and meals/drinks; identify members of the nuclear family.',73,73),
('Class Two','National Languages and Cultures',3,'Traditional Life and Family','Describe traditional games, occupations and meals/drinks; identify members of the extended family.',73,73),
('Class One','National Languages and Cultures',4,'Oral Traditions and Performance','Recount short stories, sing songs, narrate folktales and recitations; perform sketches and lullabies.',73,73),
('Class Two','National Languages and Cultures',4,'Oral Traditions and Performance','Recount stories, sing songs, narrate folktales and sketches; entertain through oral traditions.',73,73),
('Class One','National Languages and Cultures',5,'Reading, Writing and Basic Language Structures','Read/write vowels and selected consonants of GACL; read/write one-syllable words; read/write numbers 1–10; identify simple vocabulary and sounds.',74,75),
('Class Two','National Languages and Cultures',5,'Reading, Writing and Basic Language Structures','Read/write GACL vowels and consonants; read/write one-syllable words and numbers 1–10; practise basic sounds, nouns, simple sentences and vocabulary.',74,75),
('Class One','Information and Communication Technologies (ICTs)',1,'Computer System and ICT Devices','Identify main computer components (system unit, keyboard, mouse, monitor, printer, scanner) and common ICT devices; respect privacy.',76,76),
('Class Two','Information and Communication Technologies (ICTs)',1,'Computer System and ICT Devices','Describe input, output and storage devices; explain their uses; use common ICT devices and respect privacy.',76,76),
('Class One','Information and Communication Technologies (ICTs)',2,'Communication Tools','Identify traditional and modern communication tools and describe how they facilitate communication.',76,76),
('Class Two','Information and Communication Technologies (ICTs)',2,'Communication Tools','Use traditional and modern communication tools for specific purposes.',76,76),
('Class One','Information and Communication Technologies (ICTs)',3,'Keypads and Telephone Communication','Simulate use of a communication device keypad; use devices for distance communication; handle a mobile/fixed phone or walkie-talkie.',77,77),
('Class Two','Information and Communication Technologies (ICTs)',3,'Keypads and Telephone Communication','Use a telephone/remote keypad to dial and answer calls; handle telephone conversations and communicate respectfully.',77,77),
('Class One','Information and Communication Technologies (ICTs)',4,'Remote Controls, Keyboard and Mouse','Describe/use remote controls; play with keyboard and mouse; differentiate keyboard from mouse; use ICT devices responsibly.',77,77),
('Class Two','Information and Communication Technologies (ICTs)',4,'Remote Controls, Keyboard and Mouse','Use remote controls; identify keyboard/mouse parts; navigate with mouse and type texts; use ICT devices responsibly.',77,77),
('Class One','Information and Communication Technologies (ICTs)',5,'Power Buttons and Information Sources','Identify power buttons; boot and turn off a computer; use devices cautiously; identify sources of information such as letters, films, teaching and announcements.',78,78),
('Class Two','Information and Communication Technologies (ICTs)',5,'Power Buttons and Information Sources','Describe power buttons and their importance; use devices cautiously; identify tools for sending and receiving information.',78,78)
), targets as (
select v.id version_id,s.* from seed s
join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name=s.subject_name
 and p.subsystem='anglophone' and p.education_order='primary'
 and p.source_url like '%Cameroon-Primary-School-_Level_One.pdf%'
join public.curriculum_program_versions v on v.program_id=p.id and v.version_label='Curriculum 2018 — Niveau I'
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,module_title,module_description,page_start,page_end from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);

-- Weekly hours in the source's Level I/II single-shift and double-shift tables.
update public.curriculum_program_versions v set weekly_hours=x.hours
from public.curriculum_programs p
join (values
('English Language and Literature',7.5::numeric),
('Mathematics',3::numeric),
('Science and Technology',3::numeric),
('Français',4.5::numeric),
('Social Studies',1.5::numeric),
('Vocational Studies',3::numeric),
('Arts',1.5::numeric),
('Physical Education and Sports',1.5::numeric),
('National Languages and Cultures',1.5::numeric),
('Information and Communication Technologies (ICTs)',3::numeric)
) as x(subject_name,hours) on x.subject_name=p.subject_name
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class One','Class Two')
and p.source_url like '%Cameroon-Primary-School-_Level_One.pdf%'
and v.version_label='Curriculum 2018 — Niveau I';
