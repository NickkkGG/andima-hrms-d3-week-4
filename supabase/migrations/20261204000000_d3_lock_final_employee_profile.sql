-- Keep the original profile writer private; expose a guarded wrapper to D3.
alter function public.d3_update_b2_employee_profile(uuid, text, text, text, uuid, uuid, text) set schema private;
alter function private.d3_update_b2_employee_profile(uuid, text, text, text, uuid, uuid, text) rename to d3_update_b2_employee_profile_unlocked;
revoke all on function private.d3_update_b2_employee_profile_unlocked(uuid, text, text, text, uuid, uuid, text) from public, anon, authenticated;

create function public.d3_update_b2_employee_profile(p_b2_register_id uuid, p_full_name text, p_email text, p_phone text, p_position_id uuid, p_department_id uuid, p_work_location text)
returns table(employee_id text)
language plpgsql security definer set search_path = pg_catalog, public
as $$
declare v_status text; v_email text;
begin
  if auth.uid() is null then raise exception 'Authentication required' using errcode = '42501'; end if;
  select b.employment_status::text, b.email into v_status, v_email
  from public.b2_register b where b.id = p_b2_register_id and b.is_active is true for update;
  if not found then raise exception 'Employee not found' using errcode = 'P0002'; end if;
  if upper(btrim(coalesce(v_status, ''))) in ('RESIGNED', 'TERMINATED') then
    raise exception 'Employee profile is read-only' using errcode = 'P0001';
  end if;
  return query select result.employee_id from private.d3_update_b2_employee_profile_unlocked(p_b2_register_id, p_full_name, v_email, p_phone, p_position_id, p_department_id, p_work_location) result;
end $$;
revoke all on function public.d3_update_b2_employee_profile(uuid, text, text, text, uuid, uuid, text) from public, anon;
grant execute on function public.d3_update_b2_employee_profile(uuid, text, text, text, uuid, uuid, text) to authenticated;
revoke execute on function public.d3_update_contact_email(uuid, text) from public, anon, authenticated;
