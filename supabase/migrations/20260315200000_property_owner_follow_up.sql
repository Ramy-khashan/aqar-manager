-- Property owner (المالك) + invite to one/all properties + follow-up notes.
-- Requires Postgres 15+ (Supabase). Run this in the SQL Editor after init.

alter type public.app_role add value if not exists 'PROPERTY_OWNER';

alter table public.permissions
  add column if not exists can_add_notes boolean not null default false;

alter table public.invitations
  add column if not exists can_add_notes boolean not null default false;

create table if not exists public.follow_up_notes (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  stage_id uuid references public.stages (id) on delete cascade,
  task_id uuid references public.tasks (id) on delete set null,
  expense_id uuid references public.expenses (id) on delete cascade,
  author_id uuid not null references public.profiles (id) on delete restrict,
  body text not null check (char_length(trim(body)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists follow_up_notes_property_idx
  on public.follow_up_notes (property_id, created_at desc);
create index if not exists follow_up_notes_stage_idx
  on public.follow_up_notes (stage_id, created_at desc);
create index if not exists follow_up_notes_expense_idx
  on public.follow_up_notes (expense_id, created_at desc);

create or replace function public.perm_flag(p_perm public.permissions, p_flag text)
returns boolean
language sql
immutable
as $$
  select case p_flag
    when 'can_view' then p_perm.can_view
    when 'can_edit' then p_perm.can_edit
    when 'can_add_expense' then p_perm.can_add_expense
    when 'can_mark_task_done' then p_perm.can_mark_task_done
    when 'can_invite_others' then p_perm.can_invite_others
    when 'can_view_statistics' then p_perm.can_view_statistics
    when 'can_add_notes' then p_perm.can_add_notes
    else false
  end;
$$;

create or replace function public.has_permission(
  p_flag text,
  p_property_id uuid default null,
  p_stage_id uuid default null
)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_property_id uuid := p_property_id;
  v_org uuid;
  v_perm public.permissions;
begin
  if auth.uid() is null then
    return false;
  end if;

  if p_stage_id is not null and v_property_id is null then
    select property_id into v_property_id from public.stages where id = p_stage_id;
  end if;

  if v_property_id is not null then
    select organization_id into v_org from public.properties where id = v_property_id;
  end if;

  if v_org is not null and public.is_org_owner(v_org) then
    return true;
  end if;

  if p_stage_id is not null then
    select * into v_perm
    from public.permissions
    where user_id = auth.uid() and stage_id = p_stage_id
    order by created_at desc
    limit 1;
    if found then
      return public.perm_flag(v_perm, p_flag);
    end if;
  end if;

  if v_property_id is not null then
    select * into v_perm
    from public.permissions
    where user_id = auth.uid() and property_id = v_property_id and stage_id is null
    order by created_at desc
    limit 1;
    if found then
      return public.perm_flag(v_perm, p_flag);
    end if;
  end if;

  select * into v_perm
  from public.permissions p
  where p.user_id = auth.uid()
    and p.property_id is null
    and p.stage_id is null
  order by p.created_at desc
  limit 1;
  if found then
    if v_org is null or exists (
      select 1 from public.organization_members m
      where m.user_id = auth.uid()
        and m.organization_id = coalesce(v_org, m.organization_id)
        and m.status = 'active'
    ) then
      return public.perm_flag(v_perm, p_flag);
    end if;
  end if;

  return false;
end;
$$;

drop policy if exists properties_select on public.properties;
create policy properties_select on public.properties for select to authenticated
using (
  public.is_org_owner(organization_id)
  or public.can_view_property(id)
);

drop policy if exists profiles_insert on public.profiles;
create policy profiles_insert on public.profiles for insert to authenticated
with check (id = auth.uid());

create or replace function public.invite_member(
  p_email text,
  p_phone text default null,
  p_role public.app_role default 'SPECIALIST',
  p_specialty text default null,
  p_property_id uuid default null
)
returns public.invitations
language plpgsql
security definer
set search_path = public
as $$
declare
  v_org uuid;
  v_inv public.invitations;
  v_user uuid;
  v_can_edit boolean := false;
  v_can_invite boolean := false;
  v_can_expense boolean := false;
  v_can_task boolean := false;
  v_can_stats boolean := false;
  v_can_notes boolean := false;
begin
  select organization_id into v_org
  from public.organization_members
  where user_id = auth.uid() and status = 'active'
  limit 1;

  if v_org is null then
    raise exception 'PERMISSION_DENIED';
  end if;

  if not public.is_org_owner(v_org) and not public.has_permission('can_invite_others', p_property_id, null) then
    raise exception 'PERMISSION_DENIED';
  end if;

  if p_role = 'OWNER' then
    raise exception 'INVALID_ROLE';
  end if;

  if p_property_id is not null and not exists (
    select 1 from public.properties
    where id = p_property_id and organization_id = v_org
  ) then
    raise exception 'INVALID_PROPERTY';
  end if;

  if p_role = 'SUPERVISOR' then
    v_can_edit := true;
    v_can_invite := true;
    v_can_expense := true;
    v_can_task := true;
    v_can_notes := true;
  elsif p_role = 'SPECIALIST' then
    v_can_expense := true;
    v_can_task := true;
  elsif p_role = 'PROPERTY_OWNER' then
    v_can_stats := true;
    v_can_notes := true;
  end if;

  insert into public.invitations (
    organization_id, property_id, invited_email, invited_phone, role, specialty,
    created_by_id, can_view, can_edit, can_add_expense, can_mark_task_done,
    can_invite_others, can_view_statistics, can_add_notes
  )
  values (
    v_org, p_property_id, lower(trim(p_email)), p_phone, p_role, p_specialty,
    auth.uid(), true, v_can_edit, v_can_expense, v_can_task, v_can_invite,
    v_can_stats, v_can_notes
  )
  returning * into v_inv;

  select id into v_user from public.profiles
  where lower(email) = lower(trim(p_email)) or (p_phone is not null and phone = p_phone)
  limit 1;

  if v_user is not null then
    perform public.insert_notification(
      v_user,
      'دعوة للانضمام',
      case
        when p_role = 'PROPERTY_OWNER' then 'تمت دعوتك كمالك لمتابعة تقدم العقار.'
        else 'تمت دعوتك للانضمام لإدارة عقارات.'
      end,
      'invitation',
      v_inv.token
    );
  end if;

  return v_inv;
end;
$$;

create or replace function public.accept_invitation(p_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inv public.invitations;
  v_email text;
  v_phone text;
begin
  select * into v_inv from public.invitations where token = p_token for update;
  if v_inv.id is null then
    raise exception 'INVITATION_NOT_FOUND';
  end if;
  if v_inv.status <> 'pending' then
    raise exception 'INVITATION_USED';
  end if;
  if v_inv.expires_at < now() then
    update public.invitations set status = 'expired' where id = v_inv.id;
    raise exception 'INVITATION_EXPIRED';
  end if;

  select email, phone into v_email, v_phone from public.profiles where id = auth.uid();
  if v_inv.invited_email is not null and lower(v_inv.invited_email) <> lower(coalesce(v_email, '')) then
    raise exception 'INVITATION_MISMATCH';
  end if;
  if v_inv.invited_phone is not null and v_inv.invited_phone <> coalesce(v_phone, '') then
    raise exception 'INVITATION_MISMATCH';
  end if;

  insert into public.organization_members (organization_id, user_id, role, specialty, status)
  values (v_inv.organization_id, auth.uid(), v_inv.role, v_inv.specialty, 'active')
  on conflict (organization_id, user_id) do update
    set role = excluded.role, specialty = excluded.specialty, status = 'active';

  insert into public.permissions (
    user_id, property_id, stage_id, can_view, can_edit, can_add_expense,
    can_mark_task_done, can_invite_others, can_view_statistics, can_add_notes
  )
  values (
    auth.uid(), v_inv.property_id, v_inv.stage_id, v_inv.can_view, v_inv.can_edit,
    v_inv.can_add_expense, v_inv.can_mark_task_done, v_inv.can_invite_others,
    v_inv.can_view_statistics, v_inv.can_add_notes
  );

  update public.invitations set status = 'accepted' where id = v_inv.id;
end;
$$;

create or replace function public.statistics_overview(p_property_id uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_org uuid;
  v_is_owner boolean;
begin
  select organization_id into v_org
  from public.organization_members
  where user_id = auth.uid() and status = 'active'
  limit 1;

  if v_org is null then
    raise exception 'PERMISSION_DENIED';
  end if;

  v_is_owner := public.is_org_owner(v_org);

  if not v_is_owner and not exists (
    select 1 from public.permissions perm
    where perm.user_id = auth.uid()
      and perm.can_view_statistics = true
      and (p_property_id is null or perm.property_id is null or perm.property_id = p_property_id)
  ) then
    raise exception 'PERMISSION_DENIED';
  end if;

  return (
    with scoped as (
      select p.*
      from public.properties p
      where p.organization_id = v_org
        and p.is_archived = false
        and (p_property_id is null or p.id = p_property_id)
        and (v_is_owner or public.can_view_property(p.id))
    ),
    stage_stats as (
      select s.property_id, s.id, s.name, s.status, s.deadline, s.budget_min, s.budget_max
      from public.stages s
      join scoped p on p.id = s.property_id
    )
    select jsonb_build_object(
      'totalPlannedBudget', jsonb_build_object(
        'min', coalesce((select sum(budget_min) from stage_stats), 0),
        'max', coalesce((select sum(budget_max) from stage_stats), 0)
      ),
      'totalActualExpense', coalesce((
        select sum(e.amount) from public.expenses e
        join scoped p on p.id = e.property_id
      ), 0),
      'completionPercentage', coalesce((
        select round(100.0 * count(*) filter (where status = 'completed') / nullif(count(*), 0))
        from stage_stats
      ), 0),
      'expensesByStageType', coalesce((
        select jsonb_agg(jsonb_build_object('name', name, 'total', total))
        from (
          select s.name, sum(e.amount) as total
          from public.expenses e
          join public.stages s on s.id = e.stage_id
          join scoped p on p.id = e.property_id
          group by s.name
        ) t
      ), '[]'::jsonb),
      'delayedProperties', coalesce((
        select jsonb_agg(jsonb_build_object('id', p.id, 'name', p.name))
        from scoped p
        where exists (
          select 1 from public.stages s
          where s.property_id = p.id
            and s.status <> 'completed'
            and s.deadline is not null
            and s.deadline < current_date
        )
      ), '[]'::jsonb),
      'budgetVsActual', coalesce((
        select jsonb_agg(jsonb_build_object(
          'propertyId', p.id,
          'name', p.name,
          'plannedMax', coalesce((select sum(s.budget_max) from public.stages s where s.property_id = p.id), 0),
          'actual', coalesce((select sum(e.amount) from public.expenses e where e.property_id = p.id), 0)
        ))
        from scoped p
      ), '[]'::jsonb)
    )
  );
end;
$$;

create or replace function public.add_follow_up_note(
  p_property_id uuid,
  p_body text,
  p_stage_id uuid default null,
  p_task_id uuid default null,
  p_expense_id uuid default null
)
returns public.follow_up_notes
language plpgsql
security definer
set search_path = public
as $$
declare
  v_org uuid;
  v_note public.follow_up_notes;
  v_author text;
  w uuid;
begin
  if char_length(trim(coalesce(p_body, ''))) = 0 then
    raise exception 'EMPTY_NOTE';
  end if;

  select organization_id into v_org from public.properties where id = p_property_id;
  if v_org is null then
    raise exception 'NOT_FOUND';
  end if;

  if not public.is_org_owner(v_org)
     and not public.has_permission('can_add_notes', p_property_id, p_stage_id) then
    raise exception 'PERMISSION_DENIED';
  end if;

  if not public.can_view_property(p_property_id) then
    raise exception 'PERMISSION_DENIED';
  end if;

  insert into public.follow_up_notes (
    property_id, stage_id, task_id, expense_id, author_id, body
  )
  values (
    p_property_id, p_stage_id, p_task_id, p_expense_id, auth.uid(), trim(p_body)
  )
  returning * into v_note;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (
    p_property_id,
    auth.uid(),
    'follow_up_note',
    jsonb_build_object(
      'noteId', v_note.id,
      'stageId', p_stage_id,
      'expenseId', p_expense_id
    )
  );

  select coalesce(nullif(full_name, ''), email, 'عضو') into v_author
  from public.profiles where id = auth.uid();

  for w in select public.property_watchers(p_property_id)
  loop
    if w <> auth.uid() then
      perform public.insert_notification(
        w,
        'ملاحظة متابعة',
        format('%s أضاف ملاحظة على المتابعة.', v_author),
        'follow_up_note',
        v_note.id::text
      );
    end if;
  end loop;

  return v_note;
end;
$$;

alter table public.follow_up_notes enable row level security;

drop policy if exists follow_up_notes_select on public.follow_up_notes;
create policy follow_up_notes_select on public.follow_up_notes
  for select to authenticated
  using (public.can_view_property(property_id));

drop policy if exists follow_up_notes_insert on public.follow_up_notes;
create policy follow_up_notes_insert on public.follow_up_notes
  for insert to authenticated
  with check (
    author_id = auth.uid()
    and public.can_view_property(property_id)
    and (
      public.is_org_owner(public.org_id_of_property(property_id))
      or public.has_permission('can_add_notes', property_id, stage_id)
    )
  );

drop policy if exists follow_up_notes_update on public.follow_up_notes;
create policy follow_up_notes_update on public.follow_up_notes
  for update to authenticated
  using (author_id = auth.uid())
  with check (author_id = auth.uid());

drop policy if exists follow_up_notes_delete on public.follow_up_notes;
create policy follow_up_notes_delete on public.follow_up_notes
  for delete to authenticated
  using (
    author_id = auth.uid()
    or public.is_org_owner(public.org_id_of_property(property_id))
  );

grant select, insert, update, delete on public.follow_up_notes to authenticated;
grant execute on function public.add_follow_up_note(uuid, text, uuid, uuid, uuid) to authenticated;
grant execute on function public.perm_flag(public.permissions, text) to authenticated;
