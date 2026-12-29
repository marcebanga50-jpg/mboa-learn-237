-- Correct primary Level I hours and document duplicate Francophone source records.
-- Francophone values are from the SIL-CP 2018 curriculum, full-time regime.
update public.curriculum_program_versions v
set weekly_hours = case
 when p.subject_name='Développement personnel' then 1.0
 when p.subject_name='Éducation artistique' then 1.0
 when p.subject_name='Éducation physique et sportive' then 1.0
 when p.subject_name='English language' then 9.0
 when p.subject_name='Langue française' then 9.0
 when p.subject_name='Français' then null
 when p.subject_name='Initiation aux mathématiques' then 4.0
 when p.subject_name='Mathématiques' then null
 when p.subject_name='Initiation aux sciences et à la technologie' then 1.5
 when p.subject_name='Sciences humaines et sociales' then 1.5
 when p.subject_name='Langues et cultures nationales' then 1.0
 when p.subject_name='Technologies de l’information et de la communication' then 1.0
end,
extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || case
 when p.subject_name in ('Français','Mathématiques') then jsonb_build_array('Enregistrement redondant issu du rapport PASEC utilisé comme référence secondaire; le curriculum disciplinaire SIL-CP est enregistré séparément sous Langue française / Initiation aux mathématiques. Quota non dupliqué.')
 else jsonb_build_array('Quota horaire du curriculum SIL-CP 2018, régime plein temps. Le régime mi-temps est distinct; le quota annuel doit être conservé séparément.')
end
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='francophone' and p.education_order='primary'
and p.class_name in ('SIL','CP');

-- Anglophone Level I: table 4, single-shift weekly learning hours.
update public.curriculum_program_versions v
set weekly_hours = case p.subject_name
 when 'English Language and Literature' then 7.5
 when 'Mathematics' then 3.0
 when 'Science and Technology' then 3.0
 when 'Français' then 4.5
 when 'Social Studies' then 1.5
 when 'Vocational Studies' then 3.0
 when 'Arts' then 1.5
 when 'Physical Education and Sports' then 1.5
 when 'National Languages and Cultures' then 1.5
 when 'Information and Communication Technologies (ICTs)' then 3.0
end,
extracted_text_status='partially_checked',
anomalies=coalesce(v.anomalies,'[]'::jsonb) || jsonb_build_array('Horaires hebdomadaires Level I issus du tableau 4 du curriculum anglophone 2018, régime single shift. Le tableau double shift donne des quotas distincts.')
from public.curriculum_programs p
where v.program_id=p.id and p.subsystem='anglophone' and p.education_order='primary'
and p.class_name in ('Class One','Class Two');

-- All four class catalogues remain in needs_review pending a human content review.
