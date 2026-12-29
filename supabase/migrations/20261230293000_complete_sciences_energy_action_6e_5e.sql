insert into public.curriculum_learning_items(module_id,item_type,position,title,description,source_page_start,source_page_end)
select m.id,'lesson',1,'Utilisation de quelques formes d’énergie.','Catégorie d’action indiquée dans le tableau synoptique officiel pour la 6e et la 5e.',15,17
from public.curriculum_programs p
join public.curriculum_program_versions v on v.program_id=p.id and v.is_current=true
join public.curriculum_modules m on m.program_version_id=v.id
where p.subsystem='francophone' and p.education_order='secondary_general'
and p.subject_name='Sciences (PCT et SVTEEHB)' and p.class_name in ('6e','5e')
and m.module_title='L’énergie : ses sources et sa gestion'
and not exists(select 1 from public.curriculum_learning_items li where li.module_id=m.id and li.item_type='lesson' and li.title='Utilisation de quelques formes d’énergie.');