alter table public.d3_employee add column if not exists contact_email text;

create or replace function public.d3_update_contact_email(p_b2_register_id uuid, p_email text)
returns table(employee_id text)
language plpgsql security definer set search_path = pg_catalog, public
as $$
declare v_id uuid; v_code text; v_email text := lower(btrim(p_email));
begin
  if auth.uid() is null or coalesce(private.d3_current_access_role()::text, '') <> 'HR' then
    raise exception 'Only HR can update contact email' using errcode = '42501';
  end if;
  if v_email is null or length(v_email) > 78 or v_email !~ '^[a-z0-9][a-z0-9._+-]*@andima[.]co[.]id$' or split_part(v_email,'@',1) like '%..%' then
    raise exception 'Invalid contact email' using errcode = '22023';
  end if;
  select s.employee_id, b.employee_id into v_id, v_code from public.b2_register b join public.d3_b2_employee_sources s on s.b2_register_id = b.id where b.id = p_b2_register_id and b.is_active is true;
  if v_id is null then raise exception 'Employee not found' using errcode = 'P0002'; end if;
  update public.d3_employee set contact_email = v_email where id = v_id;
  insert into public.d3_employee_audit_log (employee_record_id, action, actor_auth_user_id, actor_employee_id, changed_fields)
    values (v_id, 'UPDATE', auth.uid(), private.d3_current_access_employee_id(), array['contact_email']);
  return query select v_code;
end $$;
revoke all on function public.d3_update_contact_email(uuid,text) from public;
grant execute on function public.d3_update_contact_email(uuid,text) to authenticated;
