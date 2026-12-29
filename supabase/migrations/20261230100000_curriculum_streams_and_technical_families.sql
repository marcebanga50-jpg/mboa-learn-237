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

-- Anglophone technical specialties, grouped by the MINESEC cycle classification.
-- Cycle 1 maps to First-Fourth Year; Cycle 2 maps to Fifth-Seventh Year.
insert into public.curriculum_pathways
(subsystem,education_order,level_position,class_name,stream_group,stream_code,specialty_name,source_title,source_url,verification_status)
select 'anglophone','secondary_technical',p.level_position,p.class_name,v.family,v.code,v.name, 
'MINESEC - English sub-system training offer','https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-anglophone','needs_review'
from (values
('STT','ESF','Home Economics',1),('STT','ESF','Home Economics',2),
('STT','ACA','Secretariat Administration and Communication',2),('STT','ACC','Marketing',2),('STT','CG','Accounting',2),
('IND','CAPA','Automobile Body Work and Spraying',1),('IND','COOM','Metallic Framework Construction',1),
('IND','MAEL','Automobile Electrical Works',1),('IND','MAIN','Diesel (Injection) Engine Mechanics',1),
('IND','MARE','Automobile Repair Mechanics',1),('IND','MEFA','Manufacturing Mechanics',1),('IND','MEFE','Sheet Metal Work',1),
('IND','BIJO','Jewellery',2),('IND','E','Mathematics and Mechanics',2),('IND','F1','Manufacturing Mechanics',2),
('IND','MA','Automobile Mechanics',2),('IND','MEM','Electro-Mechanical Maintenance',2),('IND','MF/CM','Sheet Metal Work and Metallic Construction',2),
('IND','AICB','Bio-Chemical Industry Assistant',1),('IND','AICI','Chemical Industry Assistant',1),
('IND','ELEQ','Electrical Installation',1),('IND','ELME','Electro-Mechanics',1),('IND','ELNI','Electronics',1),('IND','FRCL','Refrigeration and Air Conditioning',1),
('IND','CI','Industrial Chemistry',2),('IND','F2','Electronics',2),('IND','F3','Electrical Technology',2),('IND','F5','Refrigeration and Air Conditioning',2),
('IND','F7','Biological and Medico-Sanitary Science and Technology',2),('IND','F8','Social Health Sciences and Technology',2),('IND','MEHB','Hospital and Biomedical Equipment Maintenance',2),('IND','MISE','Maintenance and Installation of Electronics Systems',2),
('IND','CARR','Tile Laying',1),('IND','DEBA','Draftsmanship',1),('IND','MACO','Masonry (Building Construction)',1),('IND','MENU','Wood Work',1),
('IND','EF','Forestry Exploitation',2),('IND','F4BA','Building Construction',2),('IND','F4BE','Draftsmanship',2),('IND','F4TP','Public Works',2),('IND','GTTO','Surveys - Topography Option',2),('IND','IB','Wood Processing Industry',2),('IND','IS','Sanitary Equipment Installation',2),('IND','MEB','Carpentry / Furniture (Wood Work)',2),
('IND','COME','Bespoke Tailoring',1),('IND','DECOR','Decoration',1),('IND','ESCO','Esthetics and Hair Dressing',1),('IND','IH','Clothing Industry',2)
) v(family,code,name,cycle)
join public.curriculum_pathways p
  on p.subsystem='anglophone' and p.education_order='secondary_technical'
 and p.stream_group=v.family
 and ((v.cycle=1 and p.level_position between 1 and 4) or (v.cycle=2 and p.level_position between 5 and 7))
where p.verification_status='needs_review';

-- Anglophone technical specialties by official cycle grouping.
insert into public.curriculum_pathways
(subsystem,education_order,level_position,class_name,stream_group,stream_code,specialty_name,source_title,source_url,verification_status)
select 'anglophone','secondary_technical',p.level_position,p.class_name,v.family,v.code,v.name,
'MINESEC - English sub-system training offer','https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-anglophone','needs_review'
from (values
('STT','ESF','Home Economics',1),('STT','ESF','Home Economics',2),('STT','ACA','Secretariat Administration and Communication',2),('STT','ACC','Marketing',2),('STT','CG','Accounting',2),
('IND','CAPA','Automobile Body Work and Spraying',1),('IND','COOM','Metallic Framework Construction',1),('IND','MAEL','Automobile Electrical Works',1),('IND','MAIN','Diesel (Injection) Engine Mechanics',1),('IND','MARE','Automobile Repair Mechanics',1),('IND','MEFA','Manufacturing Mechanics',1),('IND','MEFE','Sheet Metal Work',1),
('IND','BIJO','Jewellery',2),('IND','E','Mathematics and Mechanics',2),('IND','F1','Manufacturing Mechanics',2),('IND','MA','Automobile Mechanics',2),('IND','MEM','Electro-Mechanical Maintenance',2),('IND','MF/CM','Sheet Metal Work and Metallic Construction',2),
('IND','AICB','Bio-Chemical Industry Assistant',1),('IND','AICI','Chemical Industry Assistant',1),('IND','ELEQ','Electrical Installation',1),('IND','ELME','Electro-Mechanics',1),('IND','ELNI','Electronics',1),('IND','FRCL','Refrigeration and Air Conditioning',1),
('IND','CI','Industrial Chemistry',2),('IND','F2','Electronics',2),('IND','F3','Electrical Technology',2),('IND','F5','Refrigeration and Air Conditioning',2),('IND','F7','Biological and Medico-Sanitary Science and Technology',2),('IND','F8','Social Health Sciences and Technology',2),('IND','MEHB','Hospital and Biomedical Equipment Maintenance',2),('IND','MISE','Maintenance and Installation of Electronics Systems',2),
('IND','CARR','Tile Laying',1),('IND','DEBA','Draftsmanship',1),('IND','MACO','Masonry (Building Construction)',1),('IND','MENU','Wood Work',1),('IND','EF','Forestry Exploitation',2),('IND','F4BA','Building Construction',2),('IND','F4BE','Draftsmanship',2),('IND','F4TP','Public Works',2),('IND','GTTO','Surveys - Topography Option',2),('IND','IB','Wood Processing Industry',2),('IND','IS','Sanitary Equipment Installation',2),('IND','MEB','Carpentry / Furniture (Wood Work)',2),
('IND','COME','Bespoke Tailoring',1),('IND','DECOR','Decoration',1),('IND','ESCO','Esthetics and Hair Dressing',1),('IND','IH','Clothing Industry',2)
) v(family,code,name,cycle)
join public.curriculum_pathways p on p.subsystem='anglophone' and p.education_order='secondary_technical' and p.stream_group=v.family
 and ((v.cycle=1 and p.level_position between 1 and 4) or (v.cycle=2 and p.level_position between 5 and 7))
where p.verification_status='needs_review';
