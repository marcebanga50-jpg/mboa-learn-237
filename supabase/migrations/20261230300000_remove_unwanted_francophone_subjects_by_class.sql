-- Hide only the subjects explicitly removed from the Francophone secondary classes.
-- Rows remain in the audit trail and are not physically deleted.
update public.curriculum_programs
set verification_status = 'rejected',
    rejection_reason = 'Retirée de l’affichage des matières à la demande du responsable du catalogue MBOA LEARN 237.'
where education_order = 'secondary_general'
  and subsystem = 'francophone'
  and (
    (class_name in ('6e', '5e') and subject_name in (
      'Langues nationales',
      'Cultures nationales',
      'Langues anciennes',
      'Langue vivante II',
      'Langue vivante II – Allemand',
      'Langue vivante II – Arabe',
      'Langue vivante II – Chinois',
      'Langue vivante II – Espagnol',
      'Langue vivante II – Italien',
      'Langue vivante II – Portugais'
    ))
    or
    (class_name in ('4e', '3e') and subject_name in (
      'Langues nationales',
      'Cultures nationales',
      'Langues anciennes'
    ))
  );
