-- SIWES / IT course bundle. Applied by hand (SQL editor or execute_sql), like academy.sql.
-- Adds a nullable additional course so existing enrolments remain valid. Safe to run again.

alter table public.academy_enrolments
  add column if not exists free_course text;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'academy_enrolments_free_course_check'
      and conrelid = 'public.academy_enrolments'::regclass
  ) then
    alter table public.academy_enrolments
      add constraint academy_enrolments_free_course_check
      check (
        free_course is null
        or (
          siwes
          and free_course in ('fe', 'da', 'ux', 'cs', 'dm')
          and free_course <> course
        )
      );
  end if;
end;
$$;
