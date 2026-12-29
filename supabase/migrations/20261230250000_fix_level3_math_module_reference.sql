-- Correct the Level III anglophone Mathematics source-page range for
-- Numbers and Operations (printed pages 51-52).
insert into public.curriculum_modules
(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select v.id,1,'Numbers and Operations',
       'Mathematics syllabus: numbers and operations.',51,52
from public.curriculum_programs p
join public.curriculum_program_versions v on v.program_id=p.id
where p.subsystem='anglophone'
  and p.education_order='primary'
  and p.class_name in ('Class Five','Class Six')
  and p.subject_name='Mathematics'
  and not exists (
    select 1 from public.curriculum_modules m
    where m.program_version_id=v.id and m.position=1
  );
