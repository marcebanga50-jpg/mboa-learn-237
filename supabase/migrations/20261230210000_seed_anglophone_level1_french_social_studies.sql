-- MBOA LEARN 237 — French and Social Studies syllabus units.
-- Source: MINEDUB Cameroon Primary School Curriculum, English Subsystem,
-- Level I, 2018, printed pages 56–63. No invented workload values.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('Class One','Français',1,'Compréhension et expression orales','Sons du français; salutations; présentations; demandes polies d’informations; instructions de base; poèmes, comptines et chants; expression des sentiments; repérage dans le temps et l’espace; nombres 1 à 20; activités quotidiennes.',56,57),
('Class Two','Français',1,'Compréhension et expression orales','Sons du français; salutations; présentations; demandes polies; instructions; poèmes, comptines et chants; expression des sensations; repérage temporel et spatial; nombres 1 à 50; fréquence des activités.',56,57),
('Class One','Français',2,'Compréhension écrite et lecture','Supports écrits; voyelles Aa, Oo, Ii, Uu, Ee; consonnes l, m, n, p, t, r, v, d, b, s, k, ç, j, f; mots usuels; formation des syllabes; lecture d’instructions, de phrases et de courts textes.',58,59),
('Class Two','Français',2,'Compréhension écrite et lecture','Supports écrits variés; voyelles È, É, Ê; graphèmes complexes; mots usuels; formation de syllabes; lecture d’instructions, de courts textes et repérage d’informations.',58,59),
('Class One','Français',3,'Production d’écrits','Tenue du crayon et écriture des lettres; copie de mots; écriture de mots et phrases; ponctuation de base; courts textes narratifs et descriptifs de 1 à 2 phrases.',60,60),
('Class Two','Français',3,'Production d’écrits','Copie et écriture de mots et phrases simples; majuscules et ponctuation; courts textes narratifs, descriptifs et informatifs de 2 à 3 phrases.',60,60),
('Class One','Français',4,'Grammaire, conjugaison et vocabulaire','Noms communs; genre et nombre; pronoms personnels je/tu/il/elle; déterminants; prépositions de lieu; présent et futur simple; accords simples; types de phrases; vocabulaire usuel et contraires.',60,61),
('Class Two','Français',4,'Grammaire, conjugaison et vocabulaire','Noms communs et propres; genre et nombre; pronoms personnels; articles et adjectifs démonstratifs; prépositions; présent, futur simple et passé composé; accords; types de phrases; bases morphologiques et vocabulaire.',60,61),
('Class One','Français',5,'Orthographe','Homophones usuels (leur/leurs, son/sont, et/est, la/là, a/as/à, ce/se, ou/où); graphies des phonèmes français.',62,62),
('Class Two','Français',5,'Orthographe','Homophones usuels (leur/leurs, son/sont, la/là/l’a/l’as, ou/où, peu/peut/peux, a/à/as, sa/ça, ce/se, ces/c’est, et/est); graphies des phonèmes français.',62,62),
('Class One','Social Studies',3,'Civics','National emblems; personalities and authorities in the community; home, school and community rules; universal values including respect, obedience, love, tolerance, honesty and sharing.',63,63),
('Class Two','Social Studies',3,'Civics','National emblems; state and local personalities including the President and Minister in charge of Basic Education; home, school and community rules; universal values and respect.',63,63),
('Class One','Social Studies',4,'Moral Education and Human Rights','Commandments of God; rights of the child including education, identity and health; identify rights and duties and cooperate with others.',63,63),
('Class Two','Social Studies',4,'Moral Education and Human Rights','Commandments of God; rights of the child including education, identity and health; explain children’s rights and responsibilities and cooperate with others.',63,63)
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
