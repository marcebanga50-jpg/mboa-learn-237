-- MBOA LEARN 237 — Francophone primary Level I (SIL/CP), curriculum 2018.
-- Source document identifies itself as MINEDUB, Curriculum de l’enseignement
-- primaire francophone camerounais, Niveau 1 (SIL-CP), 2018.
-- Publicly reachable copy is hosted by a third party; it is not described as
-- an official MINEDUB-hosted download. Printed page references are retained.
-- The SIL and CP columns are distinct in the source tables. Hours are not inferred.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('SIL','Langue française',1,'Initiation à l’expression orale','Écouter et comprendre; prendre la parole dans des situations de communication liées aux centres d’intérêt; formuler des phrases; enrichir le vocabulaire et exprimer des besoins et sentiments.',25,29),
('SIL','Langue française',2,'Initiation à la lecture','Reconnaissance des voyelles et consonnes; association graphèmes-phonèmes; lecture de syllabes, mots, phrases et courts textes.',30,34),
('SIL','Langue française',3,'Initiation à l’écriture et à la production d’écrits','Tenue du crayon; graphisme et écriture des lettres; copie et production de mots ou phrases simples.',35,38),
('SIL','Langue française',4,'Initiation à l’étude de la langue','Premières notions de grammaire, vocabulaire et orthographe; emploi oral et écrit des mots et structures étudiés.',39,41),
('CP','Langue française',1,'Expression orale et communication','Écouter, comprendre et s’exprimer dans les situations de communication des huit centres d’intérêt; développer un discours oral plus précis.',25,29),
('CP','Langue française',2,'Lecture et compréhension','Lire les graphèmes simples et complexes, les syllabes, mots, phrases et textes; comprendre le sens des textes lus.',30,34),
('CP','Langue française',3,'Écriture et production d’écrits','Écrire lettres, mots et phrases; produire de courts écrits adaptés à une situation de communication.',35,38),
('CP','Langue française',4,'Grammaire, vocabulaire et orthographe','Construire et appliquer des notions grammaticales; enrichir le vocabulaire; appliquer les règles orthographiques abordées.',39,41),
('SIL','Initiation aux mathématiques',1,'Nombres et calculs','Collections et ensembles; découverte et écriture des nombres; dénombrement, comparaison, opérations et résolution de problèmes contextualisés.',67,72),
('CP','Initiation aux mathématiques',1,'Nombres et calculs','Nombres et calculs jusqu’à 100; comparaison de collections; opérations, fractions simples, calcul réfléchi et résolution de problèmes.',67,72),
('SIL','Initiation aux mathématiques',2,'Mesures et grandeurs','Grandeurs et mesures non conventionnelles; comparaison de longueurs, masses, contenances et durées; premières situations de mesure.',74,76),
('CP','Initiation aux mathématiques',2,'Mesures et grandeurs','Mesures de longueurs, masses, contenances, durées et monnaie; comparaison, estimation et résolution de problèmes de la vie courante.',74,76),
('SIL','Initiation aux mathématiques',3,'Géométrie et espace','Repérage spatial; formes et figures; déplacements et description de positions à partir de situations concrètes.',77,79),
('CP','Initiation aux mathématiques',3,'Géométrie et espace','Figures planes et solides; repérage, déplacements et codage de positions dans l’espace; résolution de problèmes.',77,79),
('SIL','Initiation aux sciences et à la technologie',1,'Sciences de la vie','Êtres vivants, corps humain, santé et hygiène; observation des plantes, animaux et milieux de vie.',83,85),
('CP','Initiation aux sciences et à la technologie',1,'Sciences de la vie','Caractériser les êtres vivants, leurs milieux et leurs besoins; santé, hygiène et prévention.',83,85),
('SIL','Initiation aux sciences et à la technologie',2,'Sciences physiques et chimiques','Découverte des propriétés de la matière, de l’eau, de l’air, de la lumière, du son et des phénomènes physiques courants.',86,88),
('CP','Initiation aux sciences et à la technologie',2,'Sciences physiques et chimiques','Observer et décrire les propriétés de la matière et les phénomènes physiques et chimiques simples.',86,88),
('SIL','Initiation aux sciences et à la technologie',3,'Technologies','Outils, objets techniques, usages et règles élémentaires de sécurité; observation et manipulation.',89,90),
('CP','Initiation aux sciences et à la technologie',3,'Technologies','Identifier et utiliser des objets et outils techniques; comprendre leurs fonctions et respecter les règles de sécurité.',89,90),
('SIL','Initiation aux sciences et à la technologie',4,'Sciences agropastorales et piscicoles','Découverte des activités agricoles, élevage, pêche et soins aux plantes et animaux.',91,92),
('CP','Initiation aux sciences et à la technologie',4,'Sciences agropastorales et piscicoles','Pratiques simples de culture, élevage et pisciculture; soin des plantes et des animaux.',91,92),
('SIL','Initiation aux sciences et à la technologie',5,'Environnement et développement durable','Milieux de vie; eau, énergie et déchets; gestes de protection de l’environnement.',93,95),
('CP','Initiation aux sciences et à la technologie',5,'Environnement et développement durable','Préserver les milieux de vie; économiser l’eau et l’énergie; trier et gérer les déchets.',93,95),
('SIL','Technologies de l’information et de la communication',1,'Environnements informatiques de travail','Découverte de l’ordinateur, des composants et des usages élémentaires des environnements informatiques.',98,100),
('CP','Technologies de l’information et de la communication',1,'Environnements informatiques de travail','Identifier les composants et utiliser un environnement informatique pour des tâches simples.',98,100),
('SIL','Technologies de l’information et de la communication',2,'Santé, sécurité et éthique','Adopter les règles de santé, de sécurité et de comportement responsable lors de l’usage des TIC.',100,100),
('CP','Technologies de l’information et de la communication',2,'Santé, sécurité et éthique','Appliquer les règles de santé, de sécurité, de respect de la vie privée et d’éthique numérique.',100,100),
('SIL','Sciences humaines et sociales',1,'Éducation morale','Valeurs morales, respect de soi, des autres et de la communauté; comportements responsables.',103,104),
('CP','Sciences humaines et sociales',1,'Éducation morale','Comprendre et appliquer les valeurs morales dans les relations avec autrui et la communauté.',103,104),
('SIL','Sciences humaines et sociales',2,'Droits et devoirs de l’enfant','Découvrir les droits de l’enfant et les devoirs liés à la vie familiale, scolaire et communautaire.',105,106),
('CP','Sciences humaines et sociales',2,'Droits et devoirs de l’enfant','Identifier les droits de l’enfant et exercer ses responsabilités dans les milieux de vie.',105,106),
('SIL','Sciences humaines et sociales',3,'Éducation à la paix et à la sécurité','Vivre ensemble, prévenir les conflits et adopter des comportements de sécurité.',107,108),
('CP','Sciences humaines et sociales',3,'Éducation à la paix et à la sécurité','Résoudre pacifiquement les conflits et appliquer des règles de sécurité.',107,108),
('SIL','Sciences humaines et sociales',4,'Éducation à la citoyenneté','Identité, appartenance, symboles et participation à la vie de la communauté.',109,110),
('CP','Sciences humaines et sociales',4,'Éducation à la citoyenneté','Connaître les symboles et valeurs citoyens et participer à la vie collective.',109,110),
('SIL','Sciences humaines et sociales',5,'Règles et règlements','Règles de la maison, de l’école et de la communauté; respect des consignes.',111,112),
('CP','Sciences humaines et sociales',5,'Règles et règlements','Comprendre l’utilité des règles et les appliquer dans différents milieux de vie.',111,112),
('SIL','Éducation artistique',1,'Arts visuels','Observer, dessiner, colorier, découper et créer à partir de matériaux disponibles.',115,115),
('CP','Éducation artistique',1,'Arts visuels','Réaliser des productions visuelles en mobilisant formes, couleurs et matériaux.',115,115),
('SIL','Éducation artistique',2,'Musique','Écouter, reproduire des sons, chanter et découvrir rythmes et chants.',116,117),
('CP','Éducation artistique',2,'Musique','Chanter et reproduire des rythmes; développer l’écoute et l’expression musicale.',116,117),
('SIL','Éducation artistique',3,'Arts dramatiques','Jeux de rôles, expression corporelle et petites mises en scène.',118,118),
('CP','Éducation artistique',3,'Arts dramatiques','Interpréter des rôles et participer à de courtes représentations.',118,118),
('SIL','Éducation artistique',4,'Danse','Découvrir les mouvements, rythmes et danses du milieu culturel.',118,118),
('CP','Éducation artistique',4,'Danse','Coordonner les mouvements et exécuter des danses adaptées aux rythmes.',118,118),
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
('SIL','Langues et cultures nationales',1,'Langues et cultures nationales','Découverte des langues du milieu, salutations, expressions usuelles et éléments de culture locale.',58,64),
('CP','Langues et cultures nationales',1,'Langues et cultures nationales','Utiliser des expressions simples dans une langue nationale et reconnaître les éléments culturels du milieu.',58,64)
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
