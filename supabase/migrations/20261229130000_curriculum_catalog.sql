-- MBOA LEARN 237 — administrator curriculum catalog
-- Apply only after reviewing the access model and provisioning the first platform admin.
-- Admin authorization must be assigned by trusted server-side code in app_metadata.

create extension if not exists pgcrypto;

create table if not exists public.curriculum_programs (
  id uuid primary key default gen_random_uuid(),
  country_code text not null default 'CM',
  education_system text not null default 'cameroon',
  subsystem text not null check (subsystem in ('francophone','anglophone')),
  education_order text not null check (education_order in ('nursery','primary','secondary_general','secondary_technical','vocational')),
  level_name text,
  class_name text not null,
  stream_name text,
  specialty_name text,
  subject_name text not null,
  language_code text not null check (language_code in ('fr','en','bilingual')),
  authority_name text,
  regulatory_reference text,
  application_start_year integer,
  application_end_year integer,
  source_type text not null check (source_type in (
    'official_ministry','official_exam_board','official_regulation',
    'third_party_copy','school_progression','independent_reference'
  )),
  source_url text,
  source_storage_path text,
  source_title text,
  source_issued_on date,
  source_hosted_by text,
  verification_status text not null default 'draft' check (verification_status in (
    'draft','needs_review','verified','approved','rejected','superseded'
  )),
  verification_notes text,
  rejection_reason text,
  last_verified_at timestamptz,
  last_verified_by uuid references auth.users(id),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.curriculum_program_versions (
  id uuid primary key default gen_random_uuid(),
  program_id uuid not null references public.curriculum_programs(id) on delete restrict,
  version_label text not null,
  school_year_label text,
  declared_revision_date date,
  annual_hours numeric(8,2),
  weekly_hours numeric(6,2),
  coefficient numeric(6,2),
  timetable_regime text,
  source_sha256 text,
  source_page_count integer,
  anomalies jsonb not null default '[]'::jsonb,
  extracted_text_status text not null default 'not_started'
    check (extracted_text_status in ('not_started','extracted','partially_checked','checked')),
  is_current boolean not null default true,
  approved_at timestamptz,
  approved_by uuid references auth.users(id),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique (program_id, version_label)
);

create table if not exists public.curriculum_modules (
  id uuid primary key default gen_random_uuid(),
  program_version_id uuid not null references public.curriculum_program_versions(id) on delete restrict,
  position integer not null,
  module_title text not null,
  module_description text,
  duration_hours numeric(8,2),
  source_page_start integer,
  source_page_end integer,
  unique (program_version_id, position)
);

create table if not exists public.curriculum_learning_items (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.curriculum_modules(id) on delete restrict,
  parent_item_id uuid references public.curriculum_learning_items(id) on delete restrict,
  item_type text not null check (item_type in ('chapter','lesson','competency','objective','assessment')),
  position integer not null default 1,
  title text not null,
  description text,
  duration_hours numeric(8,2),
  source_page_start integer,
  source_page_end integer
);

create table if not exists public.curriculum_audit_log (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id),
  action text not null,
  entity_type text not null,
  entity_id uuid not null,
  version_id uuid references public.curriculum_program_versions(id),
  reason text,
  before_data jsonb,
  after_data jsonb,
  request_id text,
  created_at timestamptz not null default now()
);

create index if not exists curriculum_programs_filters_idx
  on public.curriculum_programs (subsystem, education_order, class_name, subject_name, verification_status);
create index if not exists curriculum_versions_program_idx
  on public.curriculum_program_versions (program_id, created_at desc);
create index if not exists curriculum_modules_version_idx
  on public.curriculum_modules (program_version_id, position);
create index if not exists curriculum_learning_items_module_idx
  on public.curriculum_learning_items (module_id, position);
create index if not exists curriculum_audit_entity_idx
  on public.curriculum_audit_log (entity_type, entity_id, created_at desc);

-- The role claim is controlled by trusted server-side admin provisioning.
-- SECURITY INVOKER keeps this helper subject to the caller's privileges.
create or replace function public.is_mboa_platform_admin()
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'platform_admin', false);
$$;

revoke all on function public.is_mboa_platform_admin() from public;
grant execute on function public.is_mboa_platform_admin() to authenticated;

alter table public.curriculum_programs enable row level security;
alter table public.curriculum_program_versions enable row level security;
alter table public.curriculum_modules enable row level security;
alter table public.curriculum_learning_items enable row level security;
alter table public.curriculum_audit_log enable row level security;

-- Explicit table privileges; RLS remains the row-level authorization boundary.
grant select, insert, update, delete on public.curriculum_programs to authenticated;
grant select, insert, update, delete on public.curriculum_program_versions to authenticated;
grant select, insert, update, delete on public.curriculum_modules to authenticated;
grant select, insert, update, delete on public.curriculum_learning_items to authenticated;
grant select, insert on public.curriculum_audit_log to authenticated;

-- Initial access model: platform administrators only.
-- Student/teacher read policies will be added after their access model is designed and tested.
create policy "mboa_admin_all_programs"
  on public.curriculum_programs for all to authenticated
  using ((select public.is_mboa_platform_admin()))
  with check ((select public.is_mboa_platform_admin()));

create policy "mboa_admin_all_versions"
  on public.curriculum_program_versions for all to authenticated
  using ((select public.is_mboa_platform_admin()))
  with check ((select public.is_mboa_platform_admin()));

create policy "mboa_admin_all_modules"
  on public.curriculum_modules for all to authenticated
  using ((select public.is_mboa_platform_admin()))
  with check ((select public.is_mboa_platform_admin()));

create policy "mboa_admin_all_learning_items"
  on public.curriculum_learning_items for all to authenticated
  using ((select public.is_mboa_platform_admin()))
  with check ((select public.is_mboa_platform_admin()));

create policy "mboa_admin_read_audit"
  on public.curriculum_audit_log for select to authenticated
  using ((select public.is_mboa_platform_admin()));

create policy "mboa_admin_insert_audit"
  on public.curriculum_audit_log for insert to authenticated
  with check ((select public.is_mboa_platform_admin()));
