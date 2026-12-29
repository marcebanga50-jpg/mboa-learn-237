-- MBOA LEARN 237: official general streams and technical families.
-- All records remain needs_review until subject syllabi and class applicability are checked.
insert into public.curriculum_pathways
(subsystem,education_order,level_position,class_name,stream_group,stream_code,specialty_name,source_title,source_url,verification_status)
select 'francophone','secondary_general',p.pos,p.cls,'Séries générales',v.code,v.name,
'MINESEC - Sous système francophone','https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-francophone','needs_review'
from (values (5,'Seconde'),(6,'Première'),(7,'Terminale')) p(pos,cls)
cross join (values
('A1','Lettres, Latin et Grec'),('A2','Lettres, Latin et Langue Vivante II'),('A3','Lettres et Latin'),
('A4','Lettres, Langue Vivante II et Philosophie'),('A5','Langues Vivantes II et III'),('AC','Art Cinématographique'),
('D','Sciences de la vie et de la terre et mathématique'),('C','Mathématique et physique'),
('TI','Technologie de l’information'),('BIL','Bilingue Français-Anglais et English-French')
) v(code,name)
union all
select 'anglophone','secondary_general',p.pos,p.cls,v.grp,v.code,v.name,
'MINESEC - English sub-system training offer','https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-anglophone','needs_review'
from (values (6,'Lower Sixth'),(7,'Upper Sixth')) p(pos,cls)
cross join (values
('Arts','A1','French, Literature and History'),('Arts','A2','Geography, Economics and History'),
('Arts','A3','Literature, History and Economics'),('Arts','A4','Geography, Economics and Mathematics'),
('Arts','A5','Literature, Philosophy and Mathematics'),('Arts','A6','Literature, French, and 1 Foreign Language'),
('Arts','A7','Literature, Cinematography and Computer Science'),('Arts','A8','Arts and Craft and National Language and Culture'),
('Sciences','S1','Chemistry, Physics and Mathematics'),('Sciences','S2','Chemistry, Physics and Biology'),
('Sciences','S3','Biology, Chemistry and Physics'),('Sciences','S4','Biology, Chemistry and Geology/Geography')
) v(grp,code,name)
union all
select s.subsystem,'secondary_technical',p.pos,
case when s.subsystem='francophone' then p.frcls else p.encls end,
v.grp,null,null,
case when s.subsystem='francophone' then 'MINESEC - Sous système francophone' else 'MINESEC - English sub-system training offer' end,
case when s.subsystem='francophone' then 'https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-francophone' else 'https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-anglophone' end,
'needs_review'
from (values ('francophone'),('anglophone')) s(subsystem)
cross join (values
(1,'1re année','First Year'),(2,'2e année','Second Year'),(3,'3e année','Third Year'),(4,'4e année','Fourth Year'),
(5,'5e année','Fifth Year'),(6,'6e année','Sixth Year'),(7,'7e année','Seventh Year')
) p(pos,frcls,encls)
cross join (values ('STT'),('IND')) v(grp);
