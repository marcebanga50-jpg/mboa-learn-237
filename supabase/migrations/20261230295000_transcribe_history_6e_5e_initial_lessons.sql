-- Add History 6e/5e lesson labels transcribed from the official
-- MINESEC "Programmes d'études de 6e et 5e : Histoire", August 2014.
-- Source page positions are left null because PDF viewer page offsets and
-- printed page numbers were not reliably reconciled in this extraction.
with source_rows(class_name,module_title,position,title,description) as (
 values
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',1,'Introduction à l’étude de l’Histoire','Qu’est-ce que l’histoire ? Sources de l’histoire et temporalité propre à l’Afrique.'),
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',2,'L’Afrique berceau de l’humanité','Les premiers hommes, leurs aires de peuplement, leurs modes de vie et leurs migrations.'),
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',3,'La civilisation du néolithique','Naissance de l’agriculture et de l’élevage, sédentarisation et conséquences.'),
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',4,'L’Égypte : une société structurée','L’Égypte, le Nil, le Pharaon, les groupes sociaux, les paysans et les esclaves.'),
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',5,'Les avancées scientifiques et techniques dans l’Égypte ancienne','Sciences, techniques, écriture, irrigation, arts et architecture.'),
 ('6e','Le legs des civilisations anciennes d’Afrique dans la pensée et l’édification du monde actuel',6,'La religion de l’Égypte ancienne','Polythéisme, rôle des prêtres, croyances et place de la religion dans la vie quotidienne.'),
 ('6e','Le legs des civilisations anciennes d’Europe et d’Asie dans la pensée et l’édification du monde actuel',1,'La Grèce antique','L’expérience démocratique et les apports grecs : démocratie, littérature, sciences, arts et Jeux olympiques.'),
 ('6e','Le legs des civilisations anciennes d’Europe et d’Asie dans la pensée et l’édification du monde actuel',2,'La Chine ancienne','Essor des sciences et des techniques, vie culturelle et religieuse.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',1,'Le judaïsme et le christianisme','Origines, fondements et livres saints.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',2,'L’expansion du christianisme en Afrique','Points de départ, modes et zones de diffusion du christianisme en Afrique.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',3,'Les apports du judaïsme et du christianisme dans le monde actuel','Héritages culturel, artistique et spirituel.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',4,'L’Islam','Origines, fondements et livre saint.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',5,'L’expansion de l’Islam en Afrique','Points de départ, modes et zones de diffusion de l’Islam en Afrique.'),
 ('6e','L’apport des religions monothéistes dans la pensée et l’édification du monde actuel',6,'L’apport de l’Islam dans le monde actuel','Héritages culturel, artistique et spirituel.'),
 ('5e','Peuplement et organisation socio-politique du Cameroun',1,'Les Pygmées et les Sao','Localisation, organisation sociale et mode de vie des premiers peuplements présentés dans le programme.')
)
insert into public.curriculum_learning_items(module_id,item_type,position,title,description)
select m.id,'lesson',s.position,s.title,s.description
from source_rows s
join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name='Histoire' and p.subsystem='francophone' and p.education_order='secondary_general'
join public.curriculum_program_versions v on v.program_id=p.id and v.is_current=true
join public.curriculum_modules m on m.program_version_id=v.id and m.module_title=s.module_title
where not exists(select 1 from public.curriculum_learning_items li where li.module_id=m.id and li.item_type='lesson' and li.title=s.title);

update public.curriculum_program_versions v
set extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Leçons transcrites depuis le programme officiel MINESEC Histoire 6e/5e, août 2014. Cette extraction initiale ne comprend pas encore tous les dossiers, travaux dirigés, savoir-faire, savoir-être, critères d’évaluation ni toutes les leçons de 5e.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='secondary_general'
and p.class_name in ('6e','5e') and p.subject_name='Histoire';