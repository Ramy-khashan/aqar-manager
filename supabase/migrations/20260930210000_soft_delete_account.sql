-- Soft-delete account. Safe on a live database.

alter table public.profiles add column if not exists deleted_at timestamptz;

create or replace function public.my_level(p_org uuid)
returns public.access_level language sql stable security definer set search_path = public as $$
  select level from public.org_members
  where org_id = p_org and user_id = auth.uid() and status = 'active'
    and exists (
      select 1 from public.profiles pr
      where pr.id = auth.uid() and pr.is_active and pr.deleted_at is null
    )
  limit 1;
$$;

create or replace function public.my_org_ids()
returns setof uuid language sql stable security definer set search_path = public as $$
  select org_id from public.org_members
  where user_id = auth.uid() and status = 'active'
    and exists (
      select 1 from public.profiles pr
      where pr.id = auth.uid() and pr.is_active and pr.deleted_at is null
    );
$$;

create or replace function public.can_do(p_property uuid, p_action text)
returns boolean
language plpgsql stable security definer set search_path = public as $$
declare
  v_level public.access_level;
  v_assigned boolean;
  v_closed boolean;
begin
  if p_property is null then
    return false;
  end if;

  select m.level,
         exists (
           select 1 from public.property_members pm
           where pm.property_id = p.id and pm.user_id = auth.uid()
         ),
         p.closed_at is not null
    into v_level, v_assigned, v_closed
  from public.properties p
  join public.org_members m on m.org_id = p.org_id
  where p.id = p_property
    and m.user_id = auth.uid()
    and m.status = 'active'
    and exists (
      select 1 from public.profiles pr
      where pr.id = auth.uid() and pr.is_active and pr.deleted_at is null
    );

  if v_level is null then
    return false;
  end if;

  if v_level not in ('OWNER', 'MANAGER') and not v_assigned then
    return false;
  end if;

  if p_action = 'view' then
    return true;
  end if;

  if p_action in ('stats', 'notes') then
    return v_level <> 'WORKER';
  end if;

  if v_closed and p_action <> 'reopen' then
    return false;
  end if;

  return case p_action
    when 'edit'           then v_level in ('OWNER', 'MANAGER', 'SUPERVISOR')
    when 'expense'        then v_level in ('OWNER', 'MANAGER', 'SUPERVISOR', 'ACCOUNTANT', 'WORKER')
    when 'close_task'     then v_level in ('OWNER', 'MANAGER', 'SUPERVISOR', 'WORKER')
    when 'close_stage'    then v_level in ('OWNER', 'MANAGER', 'SUPERVISOR')
    when 'close_property' then v_level in ('OWNER', 'MANAGER')
    when 'reopen'         then v_level in ('OWNER', 'MANAGER')
    when 'invite'         then v_level in ('OWNER', 'MANAGER', 'SUPERVISOR')
    else false
  end;
end;
$$;

create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'NOT_AUTHENTICATED';
  end if;

  update public.profiles
  set is_active = false,
      deleted_at = coalesce(deleted_at, now()),
      fcm_token = null,
      updated_at = now()
  where id = auth.uid();

  if not found then
    raise exception 'NOT_FOUND';
  end if;

  update public.org_members
  set status = 'left'
  where user_id = auth.uid() and status = 'active';
end;
$$;

grant execute on function public.delete_my_account() to authenticated;
notify pgrst, 'reload schema';
