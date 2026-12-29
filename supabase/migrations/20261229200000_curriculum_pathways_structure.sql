-- MBOA LEARN 237: curriculum pathway structure.
-- Source-backed class labels are stored separately from subject-level curriculum records.
-- All rows remain needs_review until the corresponding syllabus is checked.
create table if not exists public.curriculum_pathways (
  id uuid primary key default gen_random_uuid(),
  country_code text not null default 'CM' check (country_code = 'CM'),
  subsystem text not null check (subsystem in ('francophone','anglophone')),
  education_order text not null check (education_order in ('primary','secondary_general','secondary_technical')),
  level_position integer not null check (level_position between 1 and 12),
  class_name text not null,
  stream_group text,
  stream_code text,
  specialty_name text,
  source_title text not null,
  source_url text not null,
  verification_status text not null default 'needs_review'
    check (verification_status in ('draft','needs_review','verified','approved','rejected','superseded')),
  created_at timestamptz not null default now()
);
create index if not exists curriculum_pathways_lookup_idx
  on public.curriculum_pathways (subsystem, education_order, level_position);
alter table public.curriculum_pathways enable row level security;
grant select on public.curriculum_pathways to anon, authenticated;
create policy "mboa_admin_all_pathways"
  on public.curriculum_pathways for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'platform_admin')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'platform_admin');
create policy "mboa_public_read_approved_pathways"
  on public.curriculum_pathways for select to anon, authenticated
  using (verification_status = 'approved');

-- 6 primary levels in both subsystems; 7 general and technical secondary levels.
-- The labels follow the official MINEDUB/MINESEC system descriptions and the product's
-- explicit requirement for technical years 1-7.
insert into public.curriculum_pathways
(subsystem, education_order, level_position, class_name, source_title, source_url)
select s.subsystem, e.education_order, n.pos, n.class_name, s.source_title, s.source_url
from (values
  ('francophone','MINEDUB - Rapport d’analyse 2022-2023','https://www.minedub.cm/download/411/rapport-analyse/7403/rapport_analyse_minedub_2022-2023_fr-2.pdf'),
  ('anglophone','MINEDUB - Rapport d’analyse 2022-2023','https://www.minedub.cm/download/411/rapport-analyse/7403/rapport_analyse_minedub_2022-2023_fr-2.pdf')
) s(subsystem,source_title,source_url)
cross join (values
  ('primary',1,'SIL'),('primary',2,'CP'),('primary',3,'CE1'),('primary',4,'CE2'),('primary',5,'CM1'),('primary',6,'CM2')
) n(education_order,pos,class_name)
where s.subsystem='francophone'
union all
select s.subsystem, 'primary', n.pos, n.class_name, s.source_title, s.source_url
from (values ('anglophone','MINEDUB - Rapport d’analyse 2022-2023','https://www.minedub.cm/download/411/rapport-analyse/7403/rapport_analyse_minedub_2022-2023_fr-2.pdf')) s(subsystem,source_title,source_url)
cross join (values
  (1,'Class One'),(2,'Class Two'),(3,'Class Three'),(4,'Class Four'),(5,'Class Five'),(6,'Class Six')
) n(pos,class_name)
union all
select 'francophone','secondary_general',n.pos,n.class_name,
  'MINESEC - Offre de formation, sous-système francophone',
  'https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-francophone'
from (values (1,'6e'),(2,'5e'),(3,'4e'),(4,'3e'),(5,'Seconde'),(6,'Première'),(7,'Terminale')) n(pos,class_name)
union all
select 'anglophone','secondary_general',n.pos,n.class_name,
  'MINESEC - English sub-system training offer',
  'https://www.minesec.gov.cm/web/index.php/en/systeme-educatif-en/offre-de-formation-en/sous-systeme-anglophone-en'
from (values (1,'Form 1'),(2,'Form 2'),(3,'Form 3'),(4,'Form 4'),(5,'Form 5'),(6,'Lower Sixth'),(7,'Upper Sixth')) n(pos,class_name)
union all
select 'francophone','secondary_technical',n.pos,n.class_name,
  'MINESEC - Offre de formation, sous-système francophone',
  'https://www.minesec.gov.cm/web/index.php/fr/systeme-educatif/offre-de-formation/sous-systeme-francophone'
from (values (1,'1re année'),(2,'2e année'),(3,'3e année'),(4,'4e année'),(5,'5e année'),(6,'6e année'),(7,'7e année')) n(pos,class_name)
union all
select 'anglophone','secondary_technical',n.pos,n.class_name,
  'MINESEC - English sub-system training offer',
  'https://www.minesec.gov.cm/web/index.php/en/systeme-educatif-en/offre-de-formation-en/sous-systeme-anglophone-en'
from (values (1,'First Year'),(2,'Second Year'),(3,'Third Year'),(4,'Fourth Year'),(5,'Fifth Year'),(6,'Sixth Year'),(7,'Seventh Year')) n(pos,class_name);
