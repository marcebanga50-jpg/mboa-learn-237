-- MBOA LEARN 237 — Extracted English-subsystem Level I modules (Class One/Two).
-- Source: Cameroon Primary School Curriculum, English Subsystem, Level I (2018),
-- third-party-hosted PDF bearing MINEDUB ownership markings.
-- Extracted pages 48–55. No hours were added because the cited pages do not state them.
with seed(class_name,subject_name,position,module_title,module_description,page_start,page_end) as (
values
('Class One','Mathematics',1,'Sets and Logic','Objects and sets. Outcomes: identify sets; differentiate objects by attributes; arrange things neatly.',48,48),
('Class One','Mathematics',2,'Numbers and Operations','Numbers 0–100; operation symbols; four operations; tens and units; fractions. Outcomes: associate numbers and quantities; write numbers in figures and words; solve problems; build multiplication tables.',48,48),
('Class One','Mathematics',3,'Measurement and Size','Calendar, time and money. Outcomes: identify days and months; relate days to events; associate activities with periods of the day; manage money up to 100 francs; respect schedules.',49,49),
('Class One','Mathematics',4,'Geometry and Space','2D patterns (triangles, rectangles, squares and circles); curves and lines. Outcomes: complete patterns; manipulate and construct shapes; locate points on a number line up to 20.',49,49),
('Class One','Mathematics',5,'Data, Ranking, Tallying and Graphs','Data; ranking; tallying; graphs. Outcomes: represent data with graphs; order numbers; tally in 2s and 3s; present data orally.',50,50),
('Class Two','Mathematics',1,'Sets and Logic','Objects; sets; Venn diagrams; set symbols. Outcomes: classify objects using at least three attributes; represent sets with Venn diagrams.',48,48),
('Class Two','Mathematics',2,'Numbers and Operations','Numbers 100–200; addition, subtraction, multiplication and division; hundreds, tens and units; fractions. Outcomes: count/read numbers; write figures and words; solve problems; state place value.',48,48),
('Class Two','Mathematics',3,'Measurement and Size','Natural units and indicators; metric system; calendar; time; money. Outcomes: compare and estimate dimensions and capacity; read clock; identify currency and manage money up to 200 francs.',49,49),
('Class Two','Mathematics',4,'Geometry and Space','2D patterns (triangles, rectangles and squares); curves and lines. Outcomes: manipulate patterns; construct shapes; differentiate curves and lines; locate points on a number line up to 50.',49,49),
('Class Two','Mathematics',5,'Graphs and Statistics','Data; ranking; tallying; graphs. Outcomes: represent data; order numbers 100–200; tally in 4s and 5s; present data graphically.',50,50),
('Class One','Science and Technology',1,'Plants','Types of plants and flowers; care for plants. Outcomes: identify plants and flowers; plant trees and flowers; care for them.',54,54),
('Class One','Science and Technology',2,'Matter: Water and Water Sources','Water; sources of water; care for water sources. Outcomes: identify and protect water sources.',54,54),
('Class One','Science and Technology',3,'Pollution, Waste Management and Environmental Hazards','Pollution; waste management; environmental hazards and care. Outcomes: identify pollution and hazards; prevent pollution; use dustbins; protect environment; use clean water.',54,54),
('Class One','Science and Technology',4,'Health, Diseases, Toilets and First Aid','Local diseases, symptoms and prevention; toilets; health habits; minor accidents and first aid; vaccinations and public health. Outcomes: identify common diseases; practise prevention and hygiene; use toilets responsibly; identify first-aid items; explain health hazards and vaccines.',52,52),
('Class One','Science and Technology',5,'Technology and Engineering','Machines; materials and handling; construction and manufacturing; electrical devices and dangers. Outcomes: identify local tools; recycle materials; construct miniature objects; recognize electrical dangers and seek adult help.',55,55),
('Class Two','Science and Technology',1,'Plants','Types of plants; flowers and their uses. Outcomes: describe plants and flowers; plant trees and flowers; care for them.',54,54),
('Class Two','Science and Technology',2,'Matter: Water and Water Sources','Water; good and bad sources; care of water sources. Outcomes: describe states of matter; distinguish and protect water sources.',54,54),
('Class Two','Science and Technology',3,'Pollution, Waste Management and Environmental Hazards','Types of pollution; prevention; waste management; local hazards. Outcomes: differentiate pollution; prevent it; use dustbins; prevent hazards and protect environment.',54,54),
('Class Two','Science and Technology',4,'Health, Diseases, Toilets and First Aid','Common diseases including malaria, cholera, common cold and chicken pox; symptoms and prevention; toilets; health habits; first aid; vaccines. Outcomes: relate diseases to symptoms; practise prevention; use toilets properly; distinguish healthy habits; use first-aid items; discuss vaccines.',52,52),
('Class Two','Science and Technology',5,'Technology and Engineering','Local machines; materials and handling; construction and manufacturing; electrical devices and dangers. Outcomes: describe machines; use materials to construct objects; build miniature bridge/houses; discuss electrical dangers and ask adults for help.',55,55)
), targets as (
 select v.id version_id,s.* from seed s
 join public.curriculum_programs p on p.class_name=s.class_name and p.subject_name=s.subject_name
  and p.subsystem='anglophone' and p.education_order='primary'
  and p.source_url like '%Cameroon-Primary-School-_Level_One.pdf%'
 join public.curriculum_program_versions v on v.program_id=p.id and v.version_label='Curriculum 2018 — Niveau I'
)
insert into public.curriculum_modules(program_version_id,position,module_title,module_description,source_page_start,source_page_end)
select version_id,position,module_title,module_description,page_start,page_end from targets
where not exists(select 1 from public.curriculum_modules m where m.program_version_id=targets.version_id and m.position=targets.position);
