-- Seed source-grounded lesson/action items from the MINESEC 2014
-- Sciences (PCT et SVTEEHB), 6e/5e programme, pages 15-17.
with source_rows(class_name,module_title,position,title,description,page_start,page_end) as (
 values
 ('6e','Le monde vivant',1,'Amélioration de la production végétale et animale','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','Le monde vivant',2,'Gestion des ressources naturelles, alimentaires et médicinales.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','La matière : ses propriétés et ses transformations',1,'Détermination des caractéristiques physiques et chimiques d’un corps.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’énergie : ses sources et sa gestion.',1,'Utilisation de quelques formes d’énergie.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à la santé',1,'Lutte contre les grossesses précoces.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à la santé',2,'Lutte contre les pratiques culturelles néfastes à la santé et la reproduction','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à la santé',3,'Hygiène des appareils reproducteurs.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à la santé',4,'Lutte contre les maladies par carence et par excès alimentaires.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à l’environnement et au développement durable',1,'Lutte contre la pollution de l’air.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à l’environnement et au développement durable',2,'Lutte contre la dégradation des sols.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','L’éducation à l’environnement et au développement durable',3,'Lutte contre la pollution de l’eau.','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('6e','Technologie',1,'Réalisation d’un projet technique et/ou économique simple','Catégorie d’action indiquée dans le tableau synoptique officiel.',15,16),
 ('5e','Le monde vivant',1,'Amélioration de la production végétale et animale','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','La matière : ses propriétés et ses transformations',1,'Lecture et exploitation des inscriptions sur les produits de consommation.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’énergie : ses sources et sa gestion.',1,'Organisation d’un voyage.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à la santé',1,'Lutte contre les comportements émergeants néfastes à la santé et la reproduction.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à la santé',2,'Lutte contre les intoxications alimentaires.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à la santé',3,'Hygiène des appareils reproducteurs.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à la santé',4,'Lutte contre les maladies par carence et par excès alimentaires.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à l’environnement et au développement durable',1,'Limitation du réchauffement climatique.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à l’environnement et au développement durable',2,'Limitation de la destruction de la couche d’ozone.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','L’éducation à l’environnement et au développement durable',3,'Lutte contre la pollution des sols.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','Technologie',1,'Réalisation d’un projet technique et /ou économique.','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17),
 ('5e','Technologie',2,'Maintenance des systèmes mécaniques simples','Catégorie d’action indiquée dans le tableau synoptique officiel.',16,17)
)
insert into public.curriculum_learning_items(module_id,item_type,position,title,description,source_page_start,source_page_end)
select m.id,'lesson',s.position,s.title,s.description,s.page_start,s.page_end
from source_rows s
join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name='Sciences (PCT et SVTEEHB)' and p.subsystem='francophone' and p.education_order='secondary_general'
join public.curriculum_program_versions v on v.program_id=p.id and v.is_current=true
join public.curriculum_modules m on m.program_version_id=v.id and m.module_title=s.module_title
where not exists (
 select 1 from public.curriculum_learning_items li
 where li.module_id=m.id and li.item_type='lesson' and li.position=s.position and li.title=s.title
);
update public.curriculum_program_versions v
set extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Catégories d’action du tableau synoptique MINESEC retranscrites comme éléments de leçon; contenu détaillé des séances et évaluations reste à extraire. Source : pages 15-17 du PDF.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='secondary_general'
and p.class_name in ('6e','5e') and p.subject_name='Sciences (PCT et SVTEEHB)';