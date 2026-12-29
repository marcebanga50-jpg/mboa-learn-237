with rows(module_title,title,description,hours) as (values
('Peuplement et organisation socio-politique du Cameroun','Les migrations anciennes : les Paléo-Soudanais et la première vague des Bantous','Localisation, migrations, zones de savane et de forêt, couloirs de migration.',2),
('Peuplement et organisation socio-politique du Cameroun','Les migrations récentes','Les Néo-Soudanais, les Peuls, les Arabes Choa et la deuxième vague des Bantous.',2),
('Peuplement et organisation socio-politique du Cameroun','Enquête sur les origines et les migrations des peuples de la localité','Travail dirigé : identifier les peuples de la localité, leurs origines, migrations, sites actuels et formes de cohabitation.',2),
('L’âge d’or de l’Afrique','Le Ghana du IXe au Xe siècle','Situation dans le temps et l’espace ; éléments de grandeur intellectuelle, politique, culturelle, diplomatique et économique.',1),
('L’âge d’or de l’Afrique','Le Mali','Situation dans le temps et l’espace ; éléments de grandeur intellectuelle, politique, diplomatique et économique.',2),
('L’âge d’or de l’Afrique','Les cités yoroubas','Situation dans le temps et l’espace ; éléments de grandeur intellectuelle, culturelle, politique, diplomatique et économique.',1),
('L’âge d’or de l’Afrique','Le Congo','Situation dans le temps et l’espace ; éléments de grandeur intellectuelle, culturelle, politique, diplomatique et économique.',2),
('L’âge d’or de l’Afrique','Étude optionnelle : Zimbabwe, royaumes Mossi, États Haoussa ou Songhaï','Étude au choix selon le plan des leçons précédentes.',2),
('L’âge d’or de l’Afrique','Les héros africains','Dossier consacré notamment à Kankou Moussa, Soundiata Keïta, Anna Zingha et Sonniali Ber.',1),
('L’âge d’or de l’Afrique','L’art africain','Définition, aires artistiques, formes d’art, usages et symboles.',2),
('L’âge d’or de l’Afrique','Enquête sur l’art au Cameroun','Travaux dirigés : formes d’art régionales, matériaux utilisés, usages et symboles.',1),
('L’âge d’or de l’Afrique','Les facteurs de déclin des empires africains','Dossier sur les facteurs internes et externes du déclin des empires africains.',1),
('Les relations entre l’Afrique et le reste du monde','Les contacts de l’Afrique occidentale et soudanaise avec le monde arabe et l’Europe','Situation dans l’espace ; échanges, routes caravanières et conséquences.',2)
)
insert into public.curriculum_learning_items(module_id,item_type,position,title,description,duration_hours,source_page_start,source_page_end)
select m.id,'lesson',
row_number() over(partition by m.id order by r.title)::int,
r.title,r.description,r.hours,null,null
from rows r
join public.curriculum_programs p on p.class_name='5e' and p.subject_name='Histoire' and p.subsystem='francophone' and p.education_order='secondary_general'
join public.curriculum_program_versions v on v.program_id=p.id and v.is_current=true
join public.curriculum_modules m on m.program_version_id=v.id and m.module_title=r.module_title
where not exists(select 1 from public.curriculum_learning_items li where li.module_id=m.id and li.title=r.title);
update public.curriculum_program_versions v
set anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Leçons et dossiers de 5e complétés partiellement depuis les pages indexées du programme MINESEC Histoire (pages imprimées 31 à 38). Les références de page source des items restent nulles jusqu’à réconciliation des pages imprimées et des pages PDF.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='secondary_general' and p.class_name='5e' and p.subject_name='Histoire';