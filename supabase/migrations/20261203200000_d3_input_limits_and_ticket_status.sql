-- D3 input limits and ticket status rules, enforced in the database so a
-- request that skips the web page is refused as well.
--
-- Scope: only d3_* tables and D3 functions. b2_register (MID) is not altered;
-- the profile RPC checks the values before it writes there.
--
-- Supersedes 20261120090000_d3_input_length_guards.sql, which was never applied
-- to the shared project (checked 2026-12-03). Constraint names are reused and
-- every step drops before it adds, so running this after that file is safe.
--
-- Constraints are added NOT VALID (new and changed rows are checked at once)
-- and then validated where existing rows already fit (checked 2026-12-03). The
-- one exception is d3_attendance_closings.reason: one existing row holds
-- 373,014 characters, so that constraint stays NOT VALID until the row is
-- shortened by its owner.

begin;

-- 1. Text length limits (same values as the web forms) --------------------

-- Feedback & Reward
alter table public.d3_employee_feedback
  drop constraint if exists d3_feedback_text_length,
  drop constraint if exists d3_feedback_follow_up_length,
  drop constraint if exists d3_feedback_progress_note_length,
  add constraint d3_feedback_text_length check (char_length(feedback_text) <= 2000) not valid,
  add constraint d3_feedback_follow_up_length check (follow_up_text is null or char_length(follow_up_text) <= 1000) not valid,
  add constraint d3_feedback_progress_note_length check (progress_note is null or char_length(progress_note) <= 1000) not valid;
alter table public.d3_employee_feedback validate constraint d3_feedback_title_length;
alter table public.d3_employee_feedback validate constraint d3_feedback_text_length;
alter table public.d3_employee_feedback validate constraint d3_feedback_follow_up_length;
alter table public.d3_employee_feedback validate constraint d3_feedback_progress_note_length;

alter table public.d3_employee_rewards
  drop constraint if exists d3_reward_description_length,
  drop constraint if exists d3_reward_reason_length,
  drop constraint if exists d3_reward_approval_reason_length,
  drop constraint if exists d3_reward_evidence_path_length,
  add constraint d3_reward_description_length check (description is null or char_length(description) <= 2000) not valid,
  add constraint d3_reward_reason_length check (reason is null or char_length(reason) <= 2000) not valid,
  add constraint d3_reward_approval_reason_length check (approval_reason is null or char_length(approval_reason) <= 500) not valid,
  add constraint d3_reward_evidence_path_length check (evidence_path is null or char_length(evidence_path) <= 300) not valid;
alter table public.d3_employee_rewards validate constraint d3_reward_title_length;
alter table public.d3_employee_rewards validate constraint d3_reward_name_length;
alter table public.d3_employee_rewards validate constraint d3_reward_description_length;
alter table public.d3_employee_rewards validate constraint d3_reward_reason_length;
alter table public.d3_employee_rewards validate constraint d3_reward_approval_reason_length;
alter table public.d3_employee_rewards validate constraint d3_reward_evidence_path_length;

alter table public.d3_feedback_reward_audit_log
  drop constraint if exists d3_fr_audit_reason_length,
  add constraint d3_fr_audit_reason_length check (reason is null or char_length(reason) <= 500) not valid;
alter table public.d3_feedback_reward_audit_log validate constraint d3_fr_audit_reason_length;

-- Attendance History & Correction, Attendance Closing
alter table public.d3_attendances
  drop constraint if exists d3_attendance_notes_length,
  add constraint d3_attendance_notes_length check (notes is null or char_length(notes) <= 500) not valid;
alter table public.d3_attendances validate constraint d3_attendance_notes_length;

alter table public.d3_attendance_corrections
  drop constraint if exists d3_attendance_correction_reason_length,
  drop constraint if exists d3_attendance_correction_review_note_length,
  add constraint d3_attendance_correction_reason_length check (reason is null or char_length(btrim(reason)) between 10 and 1000) not valid,
  add constraint d3_attendance_correction_review_note_length check (review_note is null or char_length(review_note) <= 500) not valid;
alter table public.d3_attendance_corrections validate constraint d3_attendance_correction_reason_length;
alter table public.d3_attendance_corrections validate constraint d3_attendance_correction_review_note_length;

alter table public.d3_attendance_closings
  drop constraint if exists d3_attendance_closing_reason_length,
  add constraint d3_attendance_closing_reason_length check (reason is null or char_length(reason) <= 500) not valid;
-- Not validated: one existing row is longer (see the note at the top).

-- Employee Report & Ticket: tighten to the web limits (existing rows fit).
alter table public.d3_tickets
  drop constraint if exists d3_tickets_title_check,
  drop constraint if exists d3_tickets_description_check,
  add constraint d3_tickets_title_check check (char_length(btrim(title)) between 3 and 120) not valid,
  add constraint d3_tickets_description_check check (char_length(btrim(description)) between 10 and 2000) not valid;
alter table public.d3_tickets validate constraint d3_tickets_title_check;
alter table public.d3_tickets validate constraint d3_tickets_description_check;

alter table public.d3_ticket_followups
  drop constraint if exists d3_ticket_followups_note_check,
  add constraint d3_ticket_followups_note_check check (char_length(btrim(note)) between 3 and 1000) not valid;
alter table public.d3_ticket_followups validate constraint d3_ticket_followups_note_check;

alter table public.d3_ticket_history
  drop constraint if exists d3_ticket_history_note_length,
  add constraint d3_ticket_history_note_length check (note is null or char_length(note) <= 1000) not valid;
alter table public.d3_ticket_history validate constraint d3_ticket_history_note_length;

-- Employee Profile
alter table public.d3_employee
  drop constraint if exists d3_employee_identity_number_length,
  add constraint d3_employee_identity_number_length check (identity_number is null or char_length(identity_number) <= 30) not valid;
alter table public.d3_employee validate constraint d3_employee_identity_number_length;

alter table public.d3_employee_skills
  drop constraint if exists d3_employee_skill_evidence_length,
  add constraint d3_employee_skill_evidence_length check (evidence_notes is null or char_length(evidence_notes) <= 500) not valid;
alter table public.d3_employee_skills validate constraint d3_employee_skill_evidence_length;

alter table public.d3_employee_directory_hidden
  drop constraint if exists d3_directory_hidden_reason_length,
  add constraint d3_directory_hidden_reason_length check (char_length(reason) <= 300) not valid;
alter table public.d3_employee_directory_hidden validate constraint d3_directory_hidden_reason_length;

-- 2. Ticket status rules (same as lib/ticket-status.ts) ---------------------
-- Forward: PENDING -> TODO/IN_PROGRESS/REJECTED, TODO -> IN_PROGRESS/REJECTED,
-- IN_PROGRESS -> RESOLVED/REJECTED. Back: IN_PROGRESS -> TODO and
-- RESOLVED -> IN_PROGRESS, at most two steps back per ticket in total.
-- Nothing returns to PENDING and REJECTED is final. The rest of the function
-- is unchanged from the live version.
create or replace function private.d3_protect_ticket_update()
returns trigger
language plpgsql
security definer
set search_path to ''
as $function$
declare
  steps_back integer;
  is_step_back boolean;
begin
  if new.ticket_code is distinct from old.ticket_code
     or new.employee_id is distinct from old.employee_id
     or new.title is distinct from old.title
     or new.category is distinct from old.category
     or new.description is distinct from old.description
     or new.occurred_at is distinct from old.occurred_at
     or new.created_at is distinct from old.created_at then
    raise exception 'Only ticket workflow fields may be updated after creation';
  end if;

  if new.status is not distinct from old.status
     and new.priority is not distinct from old.priority
     and new.due_at is not distinct from old.due_at then
    raise exception 'At least one ticket workflow field must change when updating a ticket';
  end if;

  if new.status is distinct from old.status then
    is_step_back := (old.status::text = 'IN_PROGRESS' and new.status::text = 'TODO')
      or (old.status::text = 'RESOLVED' and new.status::text = 'IN_PROGRESS');

    if not (
      (old.status::text = 'PENDING' and new.status::text in ('TODO', 'IN_PROGRESS', 'REJECTED'))
      or (old.status::text = 'TODO' and new.status::text in ('IN_PROGRESS', 'REJECTED'))
      or (old.status::text = 'IN_PROGRESS' and new.status::text in ('RESOLVED', 'REJECTED'))
      or is_step_back
    ) then
      raise exception 'Ticket status cannot change from % to %', old.status, new.status
        using errcode = '22023';
    end if;

    if is_step_back then
      select count(*) into steps_back
      from public.d3_ticket_history history
      where history.ticket_id = old.id
        and history.event_type = 'STATUS_CHANGED'
        and ((history.from_status::text = 'IN_PROGRESS' and history.to_status::text = 'TODO')
          or (history.from_status::text = 'RESOLVED' and history.to_status::text = 'IN_PROGRESS'));
      if steps_back >= 2 then
        raise exception 'This ticket has already gone back two steps'
          using errcode = '22023';
      end if;
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$function$;

-- 3. Profile RPC: length checks before it writes to b2_register and d3_employee.
-- Same body as the live version plus the block marked "Limits". A name longer
-- than 55 characters is refused only when it is being changed, so existing
-- long names can still be saved while other fields are edited.
create or replace function public.d3_update_b2_employee_profile(p_b2_register_id uuid, p_full_name text, p_email text, p_phone text, p_position_id uuid, p_department_id uuid, p_work_location text)
returns table(employee_id text)
language plpgsql
security definer
set search_path to 'pg_catalog', 'public'
as $function$
declare v_employee_id text; v_d3_employee_id uuid; v_d3_email text; v_current_name text; v_current_location text;
begin
  select b2.employee_id, source.employee_id, b2.full_name into v_employee_id, v_d3_employee_id, v_current_name
  from public.b2_register b2
  join public.d3_b2_employee_sources source on source.b2_register_id = b2.id
  where b2.id = p_b2_register_id and b2.is_active is true
  for update;
  if not found then raise exception 'B2 employee was not found' using errcode = 'P0002'; end if;
  if auth.uid() is null or not private.d3_can_manage_employee_profile(v_d3_employee_id) then
    raise exception 'Only HR or the direct manager may update this employee profile' using errcode = '42501';
  end if;
  if nullif(btrim(coalesce(p_full_name, '')), '') is null
     or nullif(btrim(coalesce(p_email, '')), '') is null
     or p_position_id is null or p_department_id is null
     or nullif(btrim(coalesce(p_work_location, '')), '') is null then
    raise exception 'Employee profile fields are incomplete' using errcode = '22023';
  end if;
  -- Limits (same as the web form).
  select employee.work_location into v_current_location from public.d3_employee employee where employee.id = v_d3_employee_id;
  if btrim(p_full_name) is distinct from btrim(coalesce(v_current_name, '')) and char_length(btrim(p_full_name)) > 55 then
    raise exception 'Employee name is too long' using errcode = '22001';
  end if;
  if char_length(btrim(p_email)) > 254 or char_length(btrim(coalesce(p_phone, ''))) > 20 then
    raise exception 'Email or phone is too long' using errcode = '22001';
  end if;
  if btrim(p_work_location) not in ('Jakarta', 'Semarang', 'Surabaya', 'Balikpapan')
     and btrim(p_work_location) is distinct from btrim(coalesce(v_current_location, '')) then
    raise exception 'Work location is not in the list' using errcode = '22023';
  end if;
  if not exists (select 1 from public.d3_positions where id = p_position_id and department_id = p_department_id) then
    raise exception 'Position does not belong to department' using errcode = '22023';
  end if;
  update public.b2_register
  set full_name = btrim(p_full_name), email = lower(btrim(p_email)),
      phone = nullif(btrim(coalesce(p_phone, '')), ''), position_id = p_position_id,
      departement_id = p_department_id
  where id = p_b2_register_id;
  select employee.email into v_d3_email from public.d3_employee employee where employee.id = v_d3_employee_id;
  if exists (select 1 from public.d3_employee employee where lower(employee.email) = lower(btrim(p_email)) and employee.id <> v_d3_employee_id) then
    v_d3_email := null;
  else
    v_d3_email := lower(btrim(p_email));
  end if;
  update public.d3_employee
  set full_name = btrim(p_full_name), email = coalesce(v_d3_email, email),
      phone = nullif(btrim(coalesce(p_phone, '')), ''), position_id = p_position_id,
      department_id = p_department_id, work_location = btrim(p_work_location)
  where id = v_d3_employee_id;
  insert into public.d3_employee_audit_log (employee_record_id, action, actor_auth_user_id, actor_employee_id, changed_fields)
  values (v_d3_employee_id, 'UPDATE', auth.uid(), private.d3_current_access_employee_id(), array['profile']);
  return query select v_employee_id;
end;
$function$;

commit;
