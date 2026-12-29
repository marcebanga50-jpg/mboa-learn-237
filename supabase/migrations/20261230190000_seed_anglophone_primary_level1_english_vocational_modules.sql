-- MBOA LEARN 237: Level I English Language and Vocational Studies modules.
-- Source: MINEDUB-owned Cameroon Primary School Curriculum, English Subsystem,
-- Level I (2018), third-party-hosted copy. Extracted pages 47, 65–68.
-- Hours intentionally omitted: no per-module hour allocations were extracted.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('Class One','English Language and Literature',1,'The Sentence','Simple sentences. Outcomes: construct simple sentences and follow instructions.',47,47),
('Class One','English Language and Literature',2,'Spelling and Pronunciation','Sound and word building. Outcomes: build one-, two- and three-syllable words; manipulate letter-sounds; spell and pronounce words correctly. Phonic method.',47,47),
('Class Two','English Language and Literature',1,'The Sentence','Simple sentences. Outcomes: construct simple sentences and follow instructions.',47,47),
('Class Two','English Language and Literature',2,'Spelling and Pronunciation','Sound and word building. Outcomes: build one-, two- and three-syllable words; manipulate letter-sounds; spell and pronounce words correctly. Phonic method.',47,47),
('Class One','Vocational Studies',1,'Arts and Crafts','Natural, found and recyclable materials; craftsman tools; folding objects including fans, kites, planes, caps, canoes and envelopes. Outcomes: identify materials/tools; follow environmental rules; produce folded objects.',65,65),
('Class Two','Vocational Studies',1,'Arts and Crafts','Materials; toolbox (hammer, nails, pincers); occupations and tools; folding objects. Outcomes: use materials, produce articles, demonstrate tools and create objects from plane shapes.',65,65),
('Class One','Vocational Studies',2,'Creative Practice Sessions','Ropes, balls, brooms and blinds; threading beads and chains; moulding models, pots, cups and bowls; structures. Outcomes: produce designs and objects; mix dough; construct structures.',66,66),
('Class Two','Vocational Studies',2,'Creative Practice Sessions','Ropes, balls, brooms and blinds; threading designs; moulding models, pots, cups and bowls; structures. Outcomes: produce objects and designs; mix dough; construct structures.',66,66),
('Class One','Vocational Studies',3,'Colours and Decoration','Primary and secondary colours; decoration using papers, flowers and ropes. Outcomes: produce/combine colours, colour objects, create decorations and decorate classroom.',67,67),
('Class Two','Vocational Studies',3,'Colours and Decoration','Primary and secondary colours; decoration of tables, chairs, walls and bottles. Outcomes: produce/combine colours, colour objects, create decorations and decorate classroom.',67,67),
('Class One','Vocational Studies',4,'Weaving and Pasting','Weaving mats, ropes and caps; pasting designs using curves, circles, triangles and tables. Outcomes: weave objects and paste different designs.',67,67),
('Class Two','Vocational Studies',4,'Weaving and Pasting','Weaving mats, ropes and caps; pasting designs including cars, houses, tables, pots and balls. Outcomes: weave objects and produce designs using varied materials.',67,67),
('Class One','Vocational Studies',5,'Agro-Pastoral Farming','Agricultural tools; gardening (watering, weeding); soil enrichment with manure; livestock and animal care. Outcomes: use tools safely; select seeds; care for garden plants; use manure; feed and care for domestic animals.',68,68),
('Class Two','Vocational Studies',5,'Agro-Pastoral Farming','Agricultural tools; gardening procedures, planting distances, mulching and thinning; soil enrichment; livestock and animal care. Outcomes: plant seeds; care for plants and animals; use manure and tools safely.',68,68)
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
