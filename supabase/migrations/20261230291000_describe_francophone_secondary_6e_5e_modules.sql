-- Add concise teaching descriptions to the existing Francophone 6e/5e
-- Geography, History and Science module catalogue.
update public.curriculum_modules m
set module_description = case
 when p.subject_name='Géographie' and p.class_name='6e' and m.position=1 then 'Situer la Terre dans le système solaire et dans l’Univers; identifier les principaux repères astronomiques et géographiques.'
 when p.subject_name='Géographie' and p.class_name='6e' and m.position=2 then 'Comprendre les composantes de l’environnement, les interactions humaines et les gestes de protection des milieux.'
 when p.subject_name='Géographie' and p.class_name='6e' and m.position=3 then 'Identifier les risques naturels, comprendre leurs manifestations et adopter des comportements de prévention et de protection.'
 when p.subject_name='Géographie' and p.class_name='5e' and m.position=1 then 'Étudier les relations entre les populations et leur milieu de vie, les ressources, les activités et les conditions d’habitat.'
 when p.subject_name='Géographie' and p.class_name='5e' and m.position=2 then 'Analyser l’occupation et l’organisation de l’espace par les sociétés humaines.'
 when p.subject_name='Histoire' and p.class_name='6e' and m.position=1 then 'Étudier les héritages des civilisations anciennes d’Afrique et leur contribution aux sociétés et au monde actuels.'
 when p.subject_name='Histoire' and p.class_name='6e' and m.position=2 then 'Étudier les héritages des civilisations anciennes d’Europe et d’Asie dans la pensée et l’organisation du monde actuel.'
 when p.subject_name='Histoire' and p.class_name='6e' and m.position=3 then 'Comprendre les apports historiques et culturels des religions monothéistes dans la formation du monde actuel.'
 when p.subject_name='Histoire' and p.class_name='5e' and m.position=1 then 'Étudier les peuplements du Cameroun et les formes d’organisation politique et sociale des communautés.'
 when p.subject_name='Histoire' and p.class_name='5e' and m.position=2 then 'Découvrir les grands ensembles politiques, économiques et culturels de l’Afrique médiévale et leurs réalisations.'
 when p.subject_name='Histoire' and p.class_name='5e' and m.position=3 then 'Analyser les relations historiques entre l’Afrique et les autres régions du monde.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=1 then 'Observer les êtres vivants, leurs caractéristiques, leur diversité et leurs relations avec le milieu.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=2 then 'Décrire les propriétés de la matière et comprendre quelques transformations physiques et chimiques.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=3 then 'Identifier les formes et sources d’énergie, leurs usages et les principes de gestion responsable.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=4 then 'Développer les connaissances et comportements favorables à la santé individuelle et collective.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=5 then 'Comprendre les enjeux environnementaux et les pratiques favorables au développement durable.'
 when p.subject_name='Sciences (PCT et SVTEEHB)' and m.position=6 then 'Découvrir les objets et systèmes techniques, leurs fonctions, usages et principes de fonctionnement.'
 else m.module_description end
from public.curriculum_program_versions v
join public.curriculum_programs p on p.id=v.program_id
where m.program_version_id=v.id and p.education_order='secondary_general'
and p.class_name in ('6e','5e');

update public.curriculum_program_versions v
set extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Descriptions pédagogiques synthétiques ajoutées aux modules; elles ne remplacent pas l’extraction complète des compétences, situations-problèmes, ressources et critères d’évaluation du programme officiel.')
from public.curriculum_programs p
where v.program_id=p.id and p.education_order='secondary_general'
and p.class_name in ('6e','5e');

update public.curriculum_program_versions v
set source_page_count=23,
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Nombre de pages PDF contrôlé : 23.')
from public.curriculum_programs p
where v.program_id=p.id and p.subject_name='Histoire'
and p.class_name in ('6e','5e') and v.source_page_count is null;
