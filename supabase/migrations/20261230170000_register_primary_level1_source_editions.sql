-- MBOA LEARN 237: register reviewed source editions for primary Level I.
-- Source documents are third-party-hosted copies bearing MINEDUB ownership markings.
-- Do not invent workload values or module rows before extracting the discipline tables.
insert into public.curriculum_program_versions
(program_id,version_label,source_page_count,anomalies,extracted_text_status,is_current)
select p.id,'Curriculum 2018 — Niveau I',
case when p.subsystem='francophone' then 135 else 86 end,
jsonb_build_array(
  'Document complet repéré et table des matières consultée.',
  'Extraction détaillée par discipline et validation humaine encore nécessaires.',
  'Aucun volume horaire n’est renseigné à ce stade.'
),
'partially_checked',true
from public.curriculum_programs p
where p.education_order='primary'
and (
 (p.subsystem='francophone' and p.class_name in ('SIL','CP') and p.source_url like '%Curriculum-SIL-CP.pdf%')
 or
 (p.subsystem='anglophone' and p.class_name in ('Class One','Class Two') and p.source_url like '%Cameroon-Primary-School-_Level_One.pdf%')
)
and not exists (
 select 1 from public.curriculum_program_versions v
 where v.program_id=p.id and v.version_label='Curriculum 2018 — Niveau I'
);
