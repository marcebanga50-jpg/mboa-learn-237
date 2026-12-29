-- Transcribe geography lesson/activity labels visible in the MINESEC
-- "Programmes d'études de 6e et 5e : Géographie" (August 2014).
-- Keep the original source wording; these are lesson/activity labels,
-- not newly authored lesson content.
with source_rows(class_name,module_title,position,title,description,page_start,page_end) as (
 values
 ('6e','La Terre dans l’Univers',1,'1-la géographie','Définition, domaines, méthodes et utilité. Savoir-faire mentionnés : lire une carte, définir, observer, classer, identifier et schématiser.',12,13),
 ('6e','La Terre dans l’Univers',2,'2-Notre planète la terre','La Terre dans le système solaire; formes, dimensions et repères. Notions : système solaire et coordonnées géographiques.',12,13),
 ('6e','La Terre dans l’Univers',3,'TP 3 : les formes de représentation de la terre','Identifier les formes de représentation de la Terre; éléments constitutifs d’une carte; échelle, orientation, coordonnées géographiques, signes conventionnels; lire et interpréter une carte; calculer une distance sur la carte.',13,14),
 ('6e','La Terre dans l’Univers',4,'TP 4 : La carte du relief du Cameroun','Remplir le fond de carte du Cameroun; lire et interpréter la carte du relief; identifier les formes de relief de sa localité.',13,14),
 ('6e','Préservons notre environnement',1,'6-La notion de l’environnement','Définition de l’environnement naturel, composition et définition de l’écosystème. Notions : environnement, ressources, écosystème, climat, végétation, faune et sol.',13,14),
 ('6e','Préservons notre environnement',2,'TP 5: Observation du temps','Présenter les instruments de mesure du temps; lire la température sur un thermomètre; lire les précipitations sur un pluviomètre; décrire le temps dans sa localité.',13,14),
 ('6e','Préservons notre environnement',3,'DOSSIER 2 : fleuves et rivières du Cameroun','Réseau hydrographique dense; utilité; problèmes.',13,14),
 ('6e','Préservons notre environnement',4,'7-Les milieux bioclimatiques du Cameroun','Milieux équatorial et tropical : localisation, caractéristiques et relations climat/végétation. Savoir-faire : identifier, localiser, comparer et lire une carte.',14,15),
 ('6e','Préservons notre environnement',5,'8-Les agressions contre les milieux bioclimatiques du Cameroun','Types d’agressions, causes, manifestations, conséquences et solutions. Notions : agression du milieu, pollution et gestion durable.',14,15),
 ('6e','Préservons notre environnement',6,'TP 7 : Les agressions contre les milieux de la localité où se trouve l’établissement','Observer le milieu, identifier les agressions et les expliquer.',14,15),
 ('6e','Préservons notre environnement',7,'TP 8 : La gestion des déchets','Collecte des ordures; tri sélectif des déchets biodégradables et non biodégradables; gestion, incinération, compost et conservation des déchets non biodégradables.',14,15),
 ('6e','Protégeons-nous des colères de la nature',1,'9-L’atmosphère','Définition, composition, structure et circulation atmosphérique. Notions : atmosphère, couche d’ozone et centre d’action.',15,16),
 ('6e','Protégeons-nous des colères de la nature',2,'10-Les perturbations atmosphériques','Définition, types de nuages, types de perturbations, localisation et conséquences.',15,16),
 ('6e','Protégeons-nous des colères de la nature',3,'Dossier 3 : Les perturbations atmosphériques au Cameroun','Identification, manifestations, conséquences et mesures d’adaptation.',15,16),
 ('6e','Protégeons-nous des colères de la nature',4,'TP 9 : les mécanismes de la pluie','Schématiser les étapes de la formation de la pluie et d’une pluie orographique.',15,16),
 ('6e','Protégeons-nous des colères de la nature',5,'13-Les conséquences de l’instabilité de l’écorce terrestre','Les séismes et le volcanisme; localiser les zones sismiques et volcaniques; identifier les signes avant-coureurs et les matériaux projetés.',15,16),
 ('6e','Protégeons-nous des colères de la nature',6,'TP 10 : Les manifestations sismiques et volcaniques au Cameroun','Lire et identifier les régions sismiques et volcaniques; situer les phénomènes récents.',15,16),
 ('6e','Protégeons-nous des colères de la nature',7,'DOSSIER 7: Que faire en cas de séisme ou d’éruption volcanique ?','Mesures de prévention à envisager.',15,16),
 ('5e','L’Homme dans son milieu de vie',1,'I–la croissance rapide de la population mondiale','Évolution de la population mondiale; mouvements internes; implications de la croissance de la population sur les ressources naturelles. Savoir-faire : lire les courbes et calculer les taux de natalité, mortalité et accroissement naturel.',16,17),
 ('5e','L’occupation du milieu',1,'7 -Les campagnes d’Afrique','Paysage agraire, habitat rural et aspects attractifs et répulsifs; le programme demande d’insister sur les aspects attractifs de la campagne.',20,21),
 ('5e','L’occupation du milieu',2,'TP 5: L’habitat rural en Afrique','Identifier les types d’habitat rural à partir d’une carte topographique ou de photos; les représenter; représenter et décrire la case rurale de sa localité.',20,21),
 ('5e','L’occupation du milieu',3,'8-Les villes d’Afrique','Paysage urbain et problèmes des villes africaines. Notions : ville, paysage urbain, secteur informel et mégapole.',21,22),
 ('5e','L’occupation du milieu',4,'TP 6 : Les paysages urbains','Lire la carte des villes d’Afrique et localiser les mégapoles; schématiser les plans des villes; décrire son quartier.',21,22),
 ('5e','L’occupation du milieu',5,'Dossier 5: Les petits métiers','Identification, caractéristiques et problèmes.',21,22),
 ('5e','L’occupation du milieu',6,'TP7 : Localisation des chefs-lieux des régions du Cameroun et des chefs-lieux des départements de sa région','Localisation cartographique des chefs-lieux régionaux et départementaux.',21,22),
 ('5e','L’occupation du milieu',7,'DOSSIER 6: La gestion des nuisances urbaines au Cameroun','Types de nuisances, réglementation et solutions pratiques.',21,22),
 ('5e','L’occupation du milieu',8,'9-Les relations ville-campagne','Flux économiques et socioculturels. Savoir-faire : identifier, lire une carte des flux et représenter les flux ville-campagne.',21,22),
 ('5e','L’occupation du milieu',9,'DOSSIER 7: Ravitaillement des grandes villes du Cameroun en produits vivriers','Zones de provenance, nature des produits transportés, rôle du buyam-sellam, problèmes et solutions.',21,22)
)
insert into public.curriculum_learning_items(module_id,item_type,position,title,description,source_page_start,source_page_end)
select m.id,'lesson',s.position,s.title,s.description,s.page_start,s.page_end
from source_rows s
join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name='Géographie' and p.subsystem='francophone' and p.education_order='secondary_general'
join public.curriculum_program_versions v on v.program_id=p.id and v.is_current=true
join public.curriculum_modules m on m.program_version_id=v.id and m.module_title=s.module_title
where not exists(select 1 from public.curriculum_learning_items li where li.module_id=m.id and li.item_type='lesson' and li.title=s.title);
update public.curriculum_program_versions v
set extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Leçons et activités retranscrites depuis les tableaux du programme MINESEC Géographie 6e/5e, août 2014. Le document présente une divergence de libellé : tableau synoptique « L’occupation de l’espace », section détaillée « L’occupation du milieu ». Les deux formulations sont conservées comme anomalie de source; aucune harmonisation n’est imposée.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='secondary_general'
and p.class_name in ('6e','5e') and p.subject_name='Géographie';