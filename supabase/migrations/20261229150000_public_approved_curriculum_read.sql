-- Public learner access is limited to approved curriculum records.
-- Drafts, review notes, audit events and administrator-only metadata remain protected.

grant select on public.curriculum_programs to anon, authenticated;

create policy "mboa_public_read_approved_programs"
  on public.curriculum_programs for select to anon, authenticated
  using (verification_status = 'approved');
