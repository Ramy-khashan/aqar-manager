create extension if not exists pgcrypto;

create type public.app_role as enum ('OWNER', 'SUPERVISOR', 'SPECIALIST');

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text unique,
  phone text unique,
  avatar_url text,
  preferred_lang text not null default 'ar',
  theme_mode text not null default 'system',
  fcm_token text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_url text,
  owner_id uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index organizations_one_per_owner on public.organizations (owner_id);

create table public.organization_members (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  role public.app_role not null,
  specialty text,
  invited_at timestamptz not null default now(),
  status text not null default 'pending',
  unique (organization_id, user_id)
);

create table public.property_types (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  key text not null,
  unique (organization_id, key)
);

create table public.stage_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  key text not null,
  stages jsonb not null default '[]'::jsonb,
  unique (organization_id, key)
);

create table public.properties (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  name text not null,
  type text not null,
  address text,
  area_sqm double precision,
  cover_image_url text,
  images text[] not null default '{}',
  status text not null default 'planning',
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.stages (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  name text not null,
  "order" int not null default 0,
  status text not null default 'not_started',
  start_date date,
  deadline date,
  budget_min numeric(14, 2),
  budget_max numeric(14, 2),
  assigned_to_user_id uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  client_id text unique,
  stage_id uuid not null references public.stages (id) on delete cascade,
  title text not null,
  description text,
  deadline date,
  status text not null default 'pending',
  assigned_to_user_id uuid references public.profiles (id),
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  client_id text unique,
  property_id uuid not null references public.properties (id) on delete cascade,
  stage_id uuid references public.stages (id) on delete set null,
  title text not null,
  amount numeric(14, 2) not null check (amount > 0),
  currency text not null default 'EGP',
  date date not null,
  receipt_image_url text,
  notes text,
  added_by_user_id uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.permissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  property_id uuid references public.properties (id) on delete cascade,
  stage_id uuid references public.stages (id) on delete cascade,
  can_view boolean not null default true,
  can_edit boolean not null default false,
  can_add_expense boolean not null default false,
  can_mark_task_done boolean not null default false,
  can_invite_others boolean not null default false,
  can_view_statistics boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  property_id uuid references public.properties (id) on delete set null,
  stage_id uuid references public.stages (id) on delete set null,
  invited_email text,
  invited_phone text,
  role public.app_role not null,
  specialty text,
  token text not null unique default encode(gen_random_bytes(24), 'hex'),
  expires_at timestamptz not null default (now() + interval '7 days'),
  status text not null default 'pending',
  created_by_id uuid references public.profiles (id),
  can_view boolean not null default true,
  can_edit boolean not null default false,
  can_add_expense boolean not null default false,
  can_mark_task_done boolean not null default false,
  can_invite_others boolean not null default false,
  can_view_statistics boolean not null default false,
  created_at timestamptz not null default now(),
  check (invited_email is not null or invited_phone is not null),
  check (role <> 'OWNER')
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  body text not null,
  type text not null,
  related_entity_id text,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  user_id uuid not null references public.profiles (id),
  action text not null,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create index on public.organizations (owner_id);
create index on public.organization_members (user_id);
create index on public.properties (organization_id, status);
create index on public.stages (property_id, status);
create index on public.tasks (stage_id, status);
create index on public.expenses (property_id, date);
create index on public.permissions (user_id, property_id, stage_id);
create index on public.invitations (organization_id, status);
create index on public.notifications (user_id, is_read, created_at desc);
create index on public.activity_logs (property_id, created_at desc);

-- ---------------------------------------------------------------------------
-- updated_at
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_profiles_updated before update on public.profiles
for each row execute function public.set_updated_at();
create trigger trg_orgs_updated before update on public.organizations
for each row execute function public.set_updated_at();
create trigger trg_properties_updated before update on public.properties
for each row execute function public.set_updated_at();
create trigger trg_stages_updated before update on public.stages
for each row execute function public.set_updated_at();
create trigger trg_tasks_updated before update on public.tasks
for each row execute function public.set_updated_at();
create trigger trg_expenses_updated before update on public.expenses
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Auth → profile
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name, email, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    nullif(new.raw_user_meta_data->>'phone', '')
  )
  on conflict (id) do update
    set
      full_name = coalesce(nullif(excluded.full_name, ''), public.profiles.full_name),
      email = coalesce(excluded.email, public.profiles.email),
      phone = coalesce(excluded.phone, public.profiles.phone);
  return new;
exception
  when unique_violation then
    begin
      insert into public.profiles (id, full_name, email)
      values (
        new.id,
        coalesce(new.raw_user_meta_data->>'full_name', ''),
        new.email
      )
      on conflict (id) do nothing;
    exception
      when unique_violation then
        insert into public.profiles (id, full_name)
        values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''))
        on conflict (id) do nothing;
      when others then
        raise warning 'handle_new_user nested: %', sqlerrm;
    end;
    return new;
  when others then
    raise warning 'handle_new_user: %', sqlerrm;
    return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Permission helpers (security definer to avoid RLS recursion)
-- ---------------------------------------------------------------------------
create or replace function public.my_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select organization_id
  from public.organization_members
  where user_id = auth.uid() and status = 'active'
  union
  select id from public.organizations where owner_id = auth.uid();
$$;

create or replace function public.is_org_owner(p_org_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.organizations
    where id = p_org_id and owner_id = auth.uid()
  );
$$;

create or replace function public.org_id_of_property(p_property_id uuid)
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select organization_id from public.properties where id = p_property_id;
$$;

create or replace function public.property_id_of_stage(p_stage_id uuid)
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select property_id from public.stages where id = p_stage_id;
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
  v_perm record;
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

  -- stage-specific
  if p_stage_id is not null then
    select * into v_perm
    from public.permissions
    where user_id = auth.uid() and stage_id = p_stage_id
    order by created_at desc
    limit 1;
    if found then
      return case p_flag
        when 'can_view' then v_perm.can_view
        when 'can_edit' then v_perm.can_edit
        when 'can_add_expense' then v_perm.can_add_expense
        when 'can_mark_task_done' then v_perm.can_mark_task_done
        when 'can_invite_others' then v_perm.can_invite_others
        when 'can_view_statistics' then v_perm.can_view_statistics
        else false
      end;
    end if;
  end if;

  -- property-wide
  if v_property_id is not null then
    select * into v_perm
    from public.permissions
    where user_id = auth.uid() and property_id = v_property_id and stage_id is null
    order by created_at desc
    limit 1;
    if found then
      return case p_flag
        when 'can_view' then v_perm.can_view
        when 'can_edit' then v_perm.can_edit
        when 'can_add_expense' then v_perm.can_add_expense
        when 'can_mark_task_done' then v_perm.can_mark_task_done
        when 'can_invite_others' then v_perm.can_invite_others
        when 'can_view_statistics' then v_perm.can_view_statistics
        else false
      end;
    end if;
  end if;

  -- org-wide
  if v_org is not null then
    select * into v_perm
    from public.permissions
    where user_id = auth.uid()
      and property_id is null
      and stage_id is null
      and exists (
        select 1 from public.organization_members m
        where m.user_id = auth.uid()
          and m.organization_id = v_org
          and m.status = 'active'
      )
    order by created_at desc
    limit 1;
    -- org-wide permissions are stored without org_id; match via membership + null property
    select * into v_perm
    from public.permissions p
    where p.user_id = auth.uid()
      and p.property_id is null
      and p.stage_id is null
    order by p.created_at desc
    limit 1;
    if found then
      return case p_flag
        when 'can_view' then v_perm.can_view
        when 'can_edit' then v_perm.can_edit
        when 'can_add_expense' then v_perm.can_add_expense
        when 'can_mark_task_done' then v_perm.can_mark_task_done
        when 'can_invite_others' then v_perm.can_invite_others
        when 'can_view_statistics' then v_perm.can_view_statistics
        else false
      end;
    end if;
  end if;

  return false;
end;
$$;

create or replace function public.can_view_property(p_property_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.has_permission('can_view', p_property_id, null)
    or public.is_org_owner(public.org_id_of_property(p_property_id));
$$;

create or replace function public.property_watchers(p_property_id uuid)
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select o.owner_id
  from public.properties p
  join public.organizations o on o.id = p.organization_id
  where p.id = p_property_id
  union
  select perm.user_id
  from public.permissions perm
  where perm.can_view = true
    and (perm.property_id = p_property_id or perm.property_id is null);
$$;

create or replace function public.insert_notification(
  p_user_id uuid,
  p_title text,
  p_body text,
  p_type text,
  p_related text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_user_id is null then
    return;
  end if;
  insert into public.notifications (user_id, title, body, type, related_entity_id)
  values (p_user_id, p_title, p_body, p_type, p_related);
end;
$$;

-- ---------------------------------------------------------------------------
-- Seed templates helper
-- ---------------------------------------------------------------------------
create or replace function public.seed_org_defaults(p_org uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.property_types (organization_id, key)
  select p_org, k
  from unnest(array['apartment','house','building','farm','shop','land','villa']) as k
  on conflict do nothing;

  insert into public.stage_templates (organization_id, key, stages)
  values
    (
      p_org,
      'residential_apartment',
      '[{"nameKey":"construction","order":1},{"nameKey":"plumbing","order":2},{"nameKey":"electrical","order":3},{"nameKey":"painting","order":4},{"nameKey":"flooring","order":5},{"nameKey":"finishing","order":6}]'::jsonb
    ),
    (
      p_org,
      'villa',
      '[{"nameKey":"construction","order":1},{"nameKey":"preparation","order":2},{"nameKey":"plumbing","order":3},{"nameKey":"electrical","order":4},{"nameKey":"hvac","order":5},{"nameKey":"painting","order":6},{"nameKey":"flooring","order":7},{"nameKey":"furniture","order":8},{"nameKey":"finishing","order":9}]'::jsonb
    ),
    (
      p_org,
      'shop',
      '[{"nameKey":"preparation","order":1},{"nameKey":"electrical","order":2},{"nameKey":"painting","order":3},{"nameKey":"finishing","order":4}]'::jsonb
    )
  on conflict do nothing;
end;
$$;

-- ---------------------------------------------------------------------------
-- RPCs used by the app
-- ---------------------------------------------------------------------------
create or replace function public.create_organization(p_name text)
returns public.organizations
language plpgsql
security definer
set search_path = public
as $$
declare
  v_org public.organizations;
begin
  if exists (select 1 from public.organizations where owner_id = auth.uid()) then
    raise exception 'ONE_ORG_PER_OWNER';
  end if;

  insert into public.organizations (name, owner_id)
  values (p_name, auth.uid())
  returning * into v_org;

  insert into public.organization_members (organization_id, user_id, role, status)
  values (v_org.id, auth.uid(), 'OWNER', 'active');

  perform public.seed_org_defaults(v_org.id);
  return v_org;
end;
$$;

create or replace function public.my_organization()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_org public.organizations;
  v_role text;
begin
  select o.* into v_org
  from public.organizations o
  join public.organization_members m on m.organization_id = o.id
  where m.user_id = auth.uid() and m.status = 'active'
  order by case when o.owner_id = auth.uid() then 0 else 1 end
  limit 1;

  if v_org.id is null then
    return null;
  end if;

  select m.role::text into v_role
  from public.organization_members m
  where m.organization_id = v_org.id and m.user_id = auth.uid() and m.status = 'active'
  limit 1;

  return jsonb_build_object(
    'id', v_org.id,
    'name', v_org.name,
    'logoUrl', v_org.logo_url,
    'ownerId', v_org.owner_id,
    'myRole', v_role,
    'propertyTypes', coalesce((
      select jsonb_agg(jsonb_build_object('id', t.id, 'key', t.key))
      from public.property_types t where t.organization_id = v_org.id
    ), '[]'::jsonb),
    'templates', coalesce((
      select jsonb_agg(jsonb_build_object('id', s.id, 'key', s.key, 'stages', s.stages))
      from public.stage_templates s where s.organization_id = v_org.id
    ), '[]'::jsonb)
  );
end;
$$;

create or replace function public.create_property(
  p_name text,
  p_type text,
  p_address text default null,
  p_area_sqm double precision default null,
  p_template_key text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_org uuid;
  v_property uuid;
  v_stage jsonb;
begin
  select id into v_org from public.organizations where owner_id = auth.uid();
  if v_org is null then
    raise exception 'PERMISSION_DENIED';
  end if;

  insert into public.properties (organization_id, name, type, address, area_sqm)
  values (v_org, p_name, p_type, p_address, p_area_sqm)
  returning id into v_property;

  if p_template_key is not null then
    for v_stage in
      select jsonb_array_elements(stages)
      from public.stage_templates
      where organization_id = v_org and key = p_template_key
    loop
      insert into public.stages (property_id, name, "order")
      values (
        v_property,
        v_stage->>'nameKey',
        coalesce((v_stage->>'order')::int, 0)
      );
    end loop;
  end if;

  insert into public.activity_logs (property_id, user_id, action)
  values (v_property, auth.uid(), 'created_property');

  return v_property;
end;
$$;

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

  if p_role = 'SUPERVISOR' then
    v_can_edit := true;
    v_can_invite := true;
  elsif p_role = 'SPECIALIST' then
    v_can_expense := true;
  end if;

  insert into public.invitations (
    organization_id, property_id, invited_email, invited_phone, role, specialty,
    created_by_id, can_view, can_edit, can_add_expense, can_mark_task_done,
    can_invite_others, can_view_statistics
  )
  values (
    v_org, p_property_id, lower(trim(p_email)), p_phone, p_role, p_specialty,
    auth.uid(), true, v_can_edit, v_can_expense, true, v_can_invite, false
  )
  returning * into v_inv;

  select id into v_user from public.profiles
  where lower(email) = lower(trim(p_email)) or (p_phone is not null and phone = p_phone)
  limit 1;

  if v_user is not null then
    perform public.insert_notification(
      v_user,
      'دعوة للانضمام',
      'تمت دعوتك للانضمام لإدارة عقارات.',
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
    can_mark_task_done, can_invite_others, can_view_statistics
  )
  values (
    auth.uid(), v_inv.property_id, v_inv.stage_id, v_inv.can_view, v_inv.can_edit,
    v_inv.can_add_expense, v_inv.can_mark_task_done, v_inv.can_invite_others,
    v_inv.can_view_statistics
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
begin
  select organization_id into v_org
  from public.organization_members
  where user_id = auth.uid() and status = 'active'
  limit 1;

  if v_org is null then
    raise exception 'PERMISSION_DENIED';
  end if;

  if not public.is_org_owner(v_org) and not public.has_permission('can_view_statistics', p_property_id, null) then
    raise exception 'PERMISSION_DENIED';
  end if;

  return (
    with scoped as (
      select p.*
      from public.properties p
      where p.organization_id = v_org
        and p.is_archived = false
        and (p_property_id is null or p.id = p_property_id)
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

create or replace function public.check_deadlines()
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count int := 0;
  r record;
  w uuid;
begin
  for r in
    select s.id, s.name, s.deadline, s.property_id, s.assigned_to_user_id, p.name as property_name
    from public.stages s
    join public.properties p on p.id = s.property_id
    where p.is_archived = false
      and s.status <> 'completed'
      and s.deadline is not null
  loop
    if r.deadline < current_date then
      for w in select public.property_watchers(r.property_id)
      loop
        if not exists (
          select 1 from public.notifications n
          where n.user_id = w and n.type = 'overdue' and n.related_entity_id = r.id::text
            and n.created_at::date = current_date
        ) then
          perform public.insert_notification(
            w,
            'مرحلة متأخرة',
            format('المرحلة "%s" في "%s" تجاوزت الموعد النهائي.', r.name, r.property_name),
            'overdue',
            r.id::text
          );
          v_count := v_count + 1;
        end if;
      end loop;
    elsif r.deadline - current_date in (1, 3) then
      for w in select public.property_watchers(r.property_id)
      loop
        if not exists (
          select 1 from public.notifications n
          where n.user_id = w and n.type = 'deadline_reminder' and n.related_entity_id = r.id::text
            and n.created_at::date = current_date
        ) then
          perform public.insert_notification(
            w,
            'تذكير بالموعد',
            format('المرحلة "%s" في "%s" قرب موعدها النهائي.', r.name, r.property_name),
            'deadline_reminder',
            r.id::text
          );
          v_count := v_count + 1;
        end if;
      end loop;
    end if;
  end loop;

  for r in
    select t.id, t.title, t.deadline, t.assigned_to_user_id, t.stage_id
    from public.tasks t
    where t.status <> 'done'
      and t.deadline is not null
      and t.assigned_to_user_id is not null
  loop
    if r.deadline < current_date then
      if not exists (
        select 1 from public.notifications n
        where n.user_id = r.assigned_to_user_id and n.type = 'overdue'
          and n.related_entity_id = r.id::text and n.created_at::date = current_date
      ) then
        perform public.insert_notification(
          r.assigned_to_user_id,
          'مهمة متأخرة',
          format('المهمة "%s" تجاوزت الموعد النهائي.', r.title),
          'overdue',
          r.id::text
        );
        v_count := v_count + 1;
      end if;
    elsif r.deadline - current_date in (1, 3) then
      if not exists (
        select 1 from public.notifications n
        where n.user_id = r.assigned_to_user_id and n.type = 'deadline_reminder'
          and n.related_entity_id = r.id::text and n.created_at::date = current_date
      ) then
        perform public.insert_notification(
          r.assigned_to_user_id,
          'تذكير بمهمة',
          format('المهمة "%s" قرب موعدها النهائي.', r.title),
          'deadline_reminder',
          r.id::text
        );
        v_count := v_count + 1;
      end if;
    end if;
  end loop;

  return v_count;
end;
$$;

create or replace function public.unread_notifications_count()
returns int
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::int from public.notifications
  where user_id = auth.uid() and is_read = false;
$$;

create or replace function public.mark_notifications_read(p_id uuid default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_id is null then
    update public.notifications set is_read = true
    where user_id = auth.uid() and is_read = false;
  else
    update public.notifications set is_read = true
    where id = p_id and user_id = auth.uid();
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Notification triggers
-- ---------------------------------------------------------------------------
create or replace function public.trg_task_notify()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_property uuid;
begin
  if tg_op = 'INSERT' and new.assigned_to_user_id is not null then
    perform public.insert_notification(
      new.assigned_to_user_id,
      'مهمة جديدة',
      format('تم تعيين المهمة "%s" إليك.', new.title),
      'task_assigned',
      new.id::text
    );
  elsif tg_op = 'UPDATE' and new.assigned_to_user_id is not null
        and new.assigned_to_user_id is distinct from old.assigned_to_user_id then
    perform public.insert_notification(
      new.assigned_to_user_id,
      'مهمة جديدة',
      format('تم تعيين المهمة "%s" إليك.', new.title),
      'task_assigned',
      new.id::text
    );
  end if;

  if tg_op = 'UPDATE' and new.status = 'done' and old.status is distinct from 'done' then
    select property_id into v_property from public.stages where id = new.stage_id;
    insert into public.activity_logs (property_id, user_id, action, metadata)
    values (v_property, coalesce(auth.uid(), new.assigned_to_user_id), 'completed_task',
            jsonb_build_object('taskId', new.id));
  end if;
  return new;
end;
$$;

create trigger trg_tasks_notify after insert or update on public.tasks
for each row execute function public.trg_task_notify();

create or replace function public.trg_stage_notify()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  w uuid;
begin
  if tg_op = 'UPDATE' and new.status is distinct from old.status then
    for w in select public.property_watchers(new.property_id)
    loop
      if w is distinct from auth.uid() then
        perform public.insert_notification(
          w,
          'تحديث مرحلة',
          format('تم تغيير حالة المرحلة "%s".', new.name),
          'status_update',
          new.id::text
        );
      end if;
    end loop;
    insert into public.activity_logs (property_id, user_id, action, metadata)
    values (new.property_id, auth.uid(), 'changed_stage_status',
            jsonb_build_object('stageId', new.id, 'status', new.status));
  end if;

  if tg_op = 'UPDATE' and new.assigned_to_user_id is not null
     and new.assigned_to_user_id is distinct from old.assigned_to_user_id then
    perform public.insert_notification(
      new.assigned_to_user_id,
      'مرحلة معيّنة',
      format('تم تعيين المرحلة "%s" إليك.', new.name),
      'task_assigned',
      new.id::text
    );
  end if;
  return new;
end;
$$;

create trigger trg_stages_notify after update on public.stages
for each row execute function public.trg_stage_notify();

create or replace function public.trg_expense_notify()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  w uuid;
begin
  for w in select public.property_watchers(new.property_id)
  loop
    if w is distinct from new.added_by_user_id then
      perform public.insert_notification(
        w,
        'مصروف جديد',
        format('تمت إضافة مصروف "%s" بقيمة %s.', new.title, new.amount),
        'status_update',
        new.id::text
      );
    end if;
  end loop;
  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (new.property_id, new.added_by_user_id, 'added_expense',
          jsonb_build_object('expenseId', new.id, 'amount', new.amount));
  return new;
end;
$$;

create trigger trg_expenses_notify after insert on public.expenses
for each row execute function public.trg_expense_notify();

-- Keep completed_at in sync
create or replace function public.trg_task_completed_at()
returns trigger language plpgsql as $$
begin
  if new.status = 'done' then
    new.completed_at := coalesce(new.completed_at, now());
  else
    new.completed_at := null;
  end if;
  return new;
end;
$$;

create trigger trg_tasks_completed before insert or update of status on public.tasks
for each row execute function public.trg_task_completed_at();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.property_types enable row level security;
alter table public.stage_templates enable row level security;
alter table public.properties enable row level security;
alter table public.stages enable row level security;
alter table public.tasks enable row level security;
alter table public.expenses enable row level security;
alter table public.permissions enable row level security;
alter table public.invitations enable row level security;
alter table public.notifications enable row level security;
alter table public.activity_logs enable row level security;

create policy profiles_select on public.profiles for select to authenticated
using (
  id = auth.uid()
  or id in (
    select m.user_id from public.organization_members m
    where m.organization_id in (select public.my_org_ids())
  )
);
create policy profiles_update on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());

create policy orgs_select on public.organizations for select to authenticated
using (id in (select public.my_org_ids()));
create policy orgs_update on public.organizations for update to authenticated
using (owner_id = auth.uid());

create policy members_select on public.organization_members for select to authenticated
using (organization_id in (select public.my_org_ids()));
create policy members_update on public.organization_members for update to authenticated
using (public.is_org_owner(organization_id));

create policy types_select on public.property_types for select to authenticated
using (organization_id in (select public.my_org_ids()));
create policy templates_select on public.stage_templates for select to authenticated
using (organization_id in (select public.my_org_ids()));

create policy properties_select on public.properties for select to authenticated
using (public.can_view_property(id) or organization_id in (select public.my_org_ids()));
create policy properties_insert on public.properties for insert to authenticated
with check (public.is_org_owner(organization_id));
create policy properties_update on public.properties for update to authenticated
using (public.has_permission('can_edit', id, null) or public.is_org_owner(organization_id));

create policy stages_select on public.stages for select to authenticated
using (public.can_view_property(property_id));
create policy stages_insert on public.stages for insert to authenticated
with check (public.has_permission('can_edit', property_id, null));
create policy stages_update on public.stages for update to authenticated
using (public.has_permission('can_edit', property_id, id));
create policy stages_delete on public.stages for delete to authenticated
using (public.has_permission('can_edit', property_id, id));

create policy tasks_select on public.tasks for select to authenticated
using (public.can_view_property(public.property_id_of_stage(stage_id)));
create policy tasks_insert on public.tasks for insert to authenticated
with check (public.has_permission('can_edit', public.property_id_of_stage(stage_id), stage_id));
create policy tasks_update on public.tasks for update to authenticated
using (
  public.has_permission('can_edit', public.property_id_of_stage(stage_id), stage_id)
  or public.has_permission('can_mark_task_done', public.property_id_of_stage(stage_id), stage_id)
);

create policy expenses_select on public.expenses for select to authenticated
using (public.can_view_property(property_id));
create policy expenses_insert on public.expenses for insert to authenticated
with check (public.has_permission('can_add_expense', property_id, stage_id) or public.has_permission('can_edit', property_id, stage_id));

create policy permissions_select on public.permissions for select to authenticated
using (
  user_id = auth.uid()
  or public.is_org_owner(public.org_id_of_property(property_id))
);
create policy permissions_update on public.permissions for update to authenticated
using (public.is_org_owner(public.org_id_of_property(property_id)));

create policy invitations_select on public.invitations for select to authenticated
using (
  organization_id in (select public.my_org_ids())
  or lower(invited_email) = lower(coalesce((select email from public.profiles where id = auth.uid()), ''))
);

create policy notifications_select on public.notifications for select to authenticated
using (user_id = auth.uid());
create policy notifications_update on public.notifications for update to authenticated
using (user_id = auth.uid());

create policy activity_select on public.activity_logs for select to authenticated
using (public.can_view_property(property_id));
create policy activity_insert on public.activity_logs for insert to authenticated
with check (public.can_view_property(property_id));

-- ---------------------------------------------------------------------------
-- Storage
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values
  ('receipts', 'receipts', true),
  ('property-images', 'property-images', true),
  ('avatars', 'avatars', true)
on conflict (id) do nothing;

create policy storage_receipts_read on storage.objects for select
using (bucket_id = 'receipts');
create policy storage_receipts_rw on storage.objects for all to authenticated
using (bucket_id = 'receipts' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'receipts' and (storage.foldername(name))[1] = auth.uid()::text);

create policy storage_property_images_read on storage.objects for select to authenticated
using (bucket_id = 'property-images');
create policy storage_property_images_write on storage.objects for insert to authenticated
with check (bucket_id = 'property-images');

create policy storage_avatars_read on storage.objects for select
using (bucket_id = 'avatars');
create policy storage_avatars_write on storage.objects for all to authenticated
using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

-- ---------------------------------------------------------------------------
-- Realtime
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.tasks;
alter publication supabase_realtime add table public.stages;
alter publication supabase_realtime add table public.expenses;

grant usage on schema public to authenticated, anon;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant execute on all functions in schema public to authenticated;
