-- Aqar Manager — schema.
--
-- Three ideas hold this file together:
--   1. Access level is the only thing the database checks. Job title is free text.
--   2. Scope comes from property_members. Owners and managers see the whole org.
--   3. Closing is inherited by computation, not by cascading writes. Closing a
--      property writes one row; everything under it becomes locked because the
--      lock helpers walk upward.

-- ---------------------------------------------------------------------------
-- Reset
--
-- DESTRUCTIVE. Drops the whole public schema, so every table, function, type,
-- policy and trigger from any earlier version goes with it. This file is the
-- single source of truth, so it starts from an empty slate and can be re-run.
-- Auth users and storage files survive; the app tables do not.
-- ---------------------------------------------------------------------------
drop schema if exists public cascade;
create schema public;

grant usage on schema public to postgres, anon, authenticated, service_role;
grant all on schema public to postgres, service_role;

-- Storage policies live in the storage schema, so the drop above misses them.
drop policy if exists storage_receipts_read on storage.objects;
drop policy if exists storage_receipts_rw on storage.objects;
drop policy if exists storage_property_images_read on storage.objects;
drop policy if exists storage_property_images_write on storage.objects;
drop policy if exists storage_avatars_read on storage.objects;
drop policy if exists storage_avatars_write on storage.objects;

create extension if not exists pgcrypto;
create extension if not exists pg_net;

create type public.access_level as enum (
  'OWNER',       -- created the org. Only level that can delete it.
  'MANAGER',     -- same powers over the work as OWNER.
  'SUPERVISOR',  -- edits and closes stages on properties assigned to them.
  'ACCOUNTANT',  -- expenses and statistics only.
  'WORKER',      -- any job title. Expenses, and closes their own tasks.
  'CLIENT'       -- the property owner. Reads and writes notes.
);

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  avatar_url text,
  preferred_lang text not null default 'ar',
  theme_mode text not null default 'system',
  fcm_token text,
  is_active boolean not null default true,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Partial unique indexes: blank contact details must not collide.
create unique index profiles_email_key on public.profiles (email) where email is not null;
create unique index profiles_phone_key on public.profiles (phone) where phone is not null;

create table public.orgs (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_url text,
  owner_id uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- No one-per-owner constraint: a person can run several companies.
create index orgs_owner_idx on public.orgs (owner_id);

create table public.org_members (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.orgs (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  level public.access_level not null,
  job_title text,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  unique (org_id, user_id)
);

create index org_members_user_idx on public.org_members (user_id, status);

create table public.properties (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.orgs (id) on delete cascade,
  name text not null,
  type text not null default 'apartment',
  address text,
  area_sqm double precision,
  cover_image_url text,
  images text[] not null default '{}',
  started_at timestamptz,
  closed_at timestamptz,
  closed_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index properties_org_idx on public.properties (org_id, closed_at);

-- Who is allowed on this property. Owners and managers do not need a row here.
create table public.property_members (
  property_id uuid not null references public.properties (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (property_id, user_id)
);

create index property_members_user_idx on public.property_members (user_id);

create table public.stages (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  name text not null,
  "order" int not null default 0,
  deadline date,
  budget_min numeric(14, 2),
  budget_max numeric(14, 2),
  assigned_to_user_id uuid references public.profiles (id),
  started_at timestamptz,
  closed_at timestamptz,
  closed_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (budget_min is null or budget_max is null or budget_min <= budget_max)
);

create index stages_property_idx on public.stages (property_id, "order");

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  client_id text unique,
  stage_id uuid not null references public.stages (id) on delete cascade,
  title text not null,
  description text,
  deadline date,
  assigned_to_user_id uuid references public.profiles (id),
  started_at timestamptz,
  closed_at timestamptz,
  closed_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index tasks_stage_idx on public.tasks (stage_id, closed_at);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  client_id text unique,
  property_id uuid not null references public.properties (id) on delete cascade,
  stage_id uuid references public.stages (id) on delete set null,
  title text not null,
  amount numeric(14, 2) not null check (amount > 0),
  currency text not null default 'EGP',
  date date not null default current_date,
  receipt_image_url text,
  notes text,
  added_by_user_id uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index expenses_property_idx on public.expenses (property_id, date desc);

create table public.follow_up_notes (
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

create index notes_property_idx on public.follow_up_notes (property_id, created_at desc);
create index notes_stage_idx on public.follow_up_notes (stage_id, created_at desc);

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.orgs (id) on delete cascade,
  invited_email text,
  invited_phone text,
  level public.access_level not null,
  job_title text,
  property_ids uuid[] not null default '{}',
  token text not null unique default encode(gen_random_bytes(24), 'hex'),
  expires_at timestamptz not null default (now() + interval '7 days'),
  status text not null default 'pending',
  created_by_id uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  check (invited_email is not null or invited_phone is not null),
  check (level <> 'OWNER')
);

create index invitations_org_idx on public.invitations (org_id, status);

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

create index notifications_inbox_idx
  on public.notifications (user_id, is_read, created_at desc);

create table public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties (id) on delete cascade,
  user_id uuid references public.profiles (id),
  action text not null,
  metadata jsonb,
  created_at timestamptz not null default now()
);

create index activity_property_idx on public.activity_logs (property_id, created_at desc);

create table public.app_config (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id)
);

-- ---------------------------------------------------------------------------
-- updated_at
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger trg_profiles_updated before update on public.profiles
for each row execute function public.set_updated_at();
create trigger trg_orgs_updated before update on public.orgs
for each row execute function public.set_updated_at();
create trigger trg_properties_updated before update on public.properties
for each row execute function public.set_updated_at();
create trigger trg_stages_updated before update on public.stages
for each row execute function public.set_updated_at();
create trigger trg_tasks_updated before update on public.tasks
for each row execute function public.set_updated_at();
create trigger trg_expenses_updated before update on public.expenses
for each row execute function public.set_updated_at();
create trigger trg_notes_updated before update on public.follow_up_notes
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Auth → profile
--
-- This runs inside the auth.users insert transaction, so any exception kills
-- the whole signup with an opaque "Database error saving new user". It swallows
-- errors and retries with fewer columns on purpose.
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
    set full_name = coalesce(nullif(excluded.full_name, ''), public.profiles.full_name),
        email = coalesce(excluded.email, public.profiles.email),
        phone = coalesce(excluded.phone, public.profiles.phone);
  return new;
exception
  when unique_violation then
    begin
      insert into public.profiles (id, full_name, email)
      values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''), new.email)
      on conflict (id) do nothing;
    exception when others then
      insert into public.profiles (id, full_name)
      values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''))
      on conflict (id) do nothing;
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
-- Locks
--
-- Inherited upward. Nothing writes these on cascade, so reopening a property
-- restores every stage exactly as it was.
-- ---------------------------------------------------------------------------
create or replace function public.property_locked(p_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select closed_at is not null from public.properties where id = p_id), false);
$$;

create or replace function public.stage_locked(p_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((
    select s.closed_at is not null or p.closed_at is not null
    from public.stages s join public.properties p on p.id = s.property_id
    where s.id = p_id
  ), false);
$$;

create or replace function public.task_locked(p_id uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((
    select t.closed_at is not null or s.closed_at is not null or p.closed_at is not null
    from public.tasks t
    join public.stages s on s.id = t.stage_id
    join public.properties p on p.id = s.property_id
    where t.id = p_id
  ), false);
$$;

-- ---------------------------------------------------------------------------
-- Permissions
--
-- security definer so a policy that calls these does not recurse into the
-- table it is protecting.
-- ---------------------------------------------------------------------------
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

-- The whole permission matrix, in one place.
--
-- p_action: view | stats | notes | edit | expense
--         | close_task | close_stage | close_property | reopen | invite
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

  -- Scope. Everyone below manager needs an explicit seat on the property.
  if v_level not in ('OWNER', 'MANAGER') and not v_assigned then
    return false;
  end if;

  if p_action = 'view' then
    return true;
  end if;

  -- Reads stay open on a closed property.
  if p_action in ('stats', 'notes') then
    return v_level <> 'WORKER';
  end if;

  -- Everything past here writes, so a closed property blocks it.
  -- Reopening is the one exception.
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

-- Same scope rule as can_do, used to pick notification recipients.
create or replace function public.property_watchers(p_property uuid)
returns setof uuid language sql stable security definer set search_path = public as $$
  select m.user_id
  from public.properties p
  join public.org_members m on m.org_id = p.org_id
  where p.id = p_property
    and m.status = 'active'
    and (
      m.level in ('OWNER', 'MANAGER')
      or exists (
        select 1 from public.property_members pm
        where pm.property_id = p.id and pm.user_id = m.user_id
      )
    );
$$;

create or replace function public.property_of_stage(p_stage uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select property_id from public.stages where id = p_stage;
$$;

create or replace function public.org_of_property(p_property uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select org_id from public.properties where id = p_property;
$$;

create or replace function public.stage_of_task(p_task uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select stage_id from public.tasks where id = p_task;
$$;

-- Definer helper so the profiles policy never reads org_members through RLS.
create or replace function public.shares_org_with(p_user uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from public.org_members mine
    join public.org_members theirs on theirs.org_id = mine.org_id
    where mine.user_id = auth.uid()
      and mine.status = 'active'
      and theirs.user_id = p_user
  );
$$;

create or replace function public.property_of_task(p_task uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select s.property_id
  from public.tasks t join public.stages s on s.id = t.stage_id
  where t.id = p_task;
$$;

-- ---------------------------------------------------------------------------
-- Notifications
-- ---------------------------------------------------------------------------
create or replace function public.insert_notification(
  p_user_id uuid,
  p_title text,
  p_body text,
  p_type text,
  p_related text default null
)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_user_id is null then
    return;
  end if;
  insert into public.notifications (user_id, title, body, type, related_entity_id)
  values (p_user_id, p_title, p_body, p_type, p_related);
end;
$$;

create or replace function public.unread_notifications_count()
returns int language sql stable security definer set search_path = public as $$
  select count(*)::int from public.notifications
  where user_id = auth.uid() and is_read = false;
$$;

create or replace function public.mark_notifications_read(p_id uuid default null)
returns void language plpgsql security definer set search_path = public as $$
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

-- pg_net instead of a dashboard Database Webhook: the supabase_functions
-- schema only exists after you create one from the UI, and this belongs in
-- migrations with the rest of the schema.
create or replace function public.notify_push_on_notification()
returns trigger language plpgsql security definer set search_path = public, net as $$
begin
  perform net.http_post(
    url := 'https://ohoptzzebxcfrdxzdfdu.supabase.co/functions/v1/notify-push',
    headers := '{"Content-Type":"application/json"}'::jsonb,
    body := jsonb_build_object(
      'type', 'INSERT', 'table', 'notifications', 'schema', 'public',
      'record', to_jsonb(new)
    ),
    timeout_milliseconds := 5000
  );
  return new;
exception when others then
  -- A push that fails must never roll back the notification row.
  return new;
end;
$$;

create trigger notifications_push_webhook after insert on public.notifications
for each row execute function public.notify_push_on_notification();

-- ---------------------------------------------------------------------------
-- Orgs
-- ---------------------------------------------------------------------------
create or replace function public.create_org(p_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  if coalesce(trim(p_name), '') = '' then
    raise exception 'EMPTY_NAME';
  end if;

  insert into public.orgs (name, owner_id) values (trim(p_name), auth.uid())
  returning id into v_id;

  insert into public.org_members (org_id, user_id, level, status)
  values (v_id, auth.uid(), 'OWNER', 'active');

  return v_id;
end;
$$;

create or replace function public.my_orgs()
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'id', o.id,
        'name', o.name,
        'logoUrl', o.logo_url,
        'ownerId', o.owner_id,
        'level', m.level,
        'jobTitle', m.job_title
      )
      order by o.created_at
    ),
    '[]'::jsonb
  )
  from public.orgs o
  join public.org_members m on m.org_id = o.id
  where m.user_id = auth.uid() and m.status = 'active';
$$;

-- ---------------------------------------------------------------------------
-- Properties
--
-- Stages arrive from the app. There is no template table: the default lists
-- live in the client so adding one does not need a migration.
-- ---------------------------------------------------------------------------
create or replace function public.create_property(
  p_org uuid,
  p_name text,
  p_type text default 'apartment',
  p_address text default null,
  p_area double precision default null,
  p_stages jsonb default '[]'::jsonb
)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
  v_stage jsonb;
  v_i int := 0;
begin
  if public.my_level(p_org) not in ('OWNER', 'MANAGER') then
    raise exception 'PERMISSION_DENIED';
  end if;
  if coalesce(trim(p_name), '') = '' then
    raise exception 'EMPTY_NAME';
  end if;

  insert into public.properties (org_id, name, type, address, area_sqm)
  values (p_org, trim(p_name), coalesce(p_type, 'apartment'), p_address, p_area)
  returning id into v_id;

  for v_stage in select * from jsonb_array_elements(coalesce(p_stages, '[]'::jsonb))
  loop
    v_i := v_i + 1;
    insert into public.stages (property_id, name, "order", budget_min, budget_max, deadline)
    values (
      v_id,
      coalesce(v_stage->>'name', format('مرحلة %s', v_i)),
      coalesce((v_stage->>'order')::int, v_i),
      (v_stage->>'budgetMin')::numeric,
      (v_stage->>'budgetMax')::numeric,
      (v_stage->>'deadline')::date
    );
  end loop;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (v_id, auth.uid(), 'created_property', jsonb_build_object('stages', v_i));

  return v_id;
end;
$$;

-- Who sits on this property. Replaces the whole list in one call.
create or replace function public.set_property_team(p_property uuid, p_users uuid[])
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.can_do(p_property, 'invite') then
    raise exception 'PERMISSION_DENIED';
  end if;

  delete from public.property_members
  where property_id = p_property
    and user_id <> all (coalesce(p_users, '{}'));

  insert into public.property_members (property_id, user_id)
  select p_property, u
  from unnest(coalesce(p_users, '{}')) as u
  on conflict do nothing;
end;
$$;

-- ---------------------------------------------------------------------------
-- Closing
-- ---------------------------------------------------------------------------
create or replace function public.close_item(p_kind text, p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_property uuid;
  v_name text;
  v_assignee uuid;
  w uuid;
begin
  if p_kind = 'property' then
    v_property := p_id;
    if public.property_locked(p_id) then
      raise exception 'ALREADY_CLOSED';
    end if;
    if not public.can_do(v_property, 'close_property') then
      raise exception 'PERMISSION_DENIED';
    end if;
    update public.properties
    set closed_at = now(), closed_by = auth.uid()
    where id = p_id
    returning name into v_name;

  elsif p_kind = 'stage' then
    v_property := public.property_of_stage(p_id);
    if not public.can_do(v_property, 'close_stage') then
      raise exception 'PERMISSION_DENIED';
    end if;
    if public.stage_locked(p_id) then
      raise exception 'ALREADY_CLOSED';
    end if;
    update public.stages
    set closed_at = now(), closed_by = auth.uid()
    where id = p_id
    returning name into v_name;

  elsif p_kind = 'task' then
    v_property := public.property_of_task(p_id);
    select assigned_to_user_id into v_assignee from public.tasks where id = p_id;
    -- A worker closes only what is assigned to them.
    if not (
      public.can_do(v_property, 'edit')
      or (public.can_do(v_property, 'close_task') and v_assignee = auth.uid())
    ) then
      raise exception 'PERMISSION_DENIED';
    end if;
    if public.task_locked(p_id) then
      raise exception 'ALREADY_CLOSED';
    end if;
    update public.tasks
    set closed_at = now(), closed_by = auth.uid()
    where id = p_id
    returning title into v_name;

  else
    raise exception 'BAD_KIND';
  end if;

  if v_name is null then
    raise exception 'NOT_FOUND';
  end if;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (v_property, auth.uid(), 'closed_' || p_kind,
          jsonb_build_object('id', p_id, 'name', v_name));

  for w in select public.property_watchers(v_property)
  loop
    if w is distinct from auth.uid() then
      perform public.insert_notification(
        w, 'تم الإغلاق', format('"%s" خلصت واتقفلت.', v_name), 'closed', p_id::text
      );
    end if;
  end loop;
end;
$$;

create or replace function public.reopen_item(p_kind text, p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_property uuid;
begin
  v_property := case p_kind
    when 'property' then p_id
    when 'stage' then public.property_of_stage(p_id)
    when 'task' then public.property_of_task(p_id)
  end;

  if v_property is null then
    raise exception 'BAD_KIND';
  end if;

  -- 'reopen' is the one action can_do allows on a closed property.
  if not public.can_do(v_property, 'reopen') then
    raise exception 'PERMISSION_DENIED';
  end if;

  if p_kind = 'property' then
    update public.properties set closed_at = null, closed_by = null where id = p_id;
  elsif p_kind = 'stage' then
    if public.property_locked(v_property) then
      raise exception 'PARENT_CLOSED';
    end if;
    update public.stages set closed_at = null, closed_by = null where id = p_id;
  else
    if public.stage_locked(public.stage_of_task(p_id)) then
      raise exception 'PARENT_CLOSED';
    end if;
    update public.tasks set closed_at = null, closed_by = null where id = p_id;
  end if;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (v_property, auth.uid(), 'reopened_' || p_kind, jsonb_build_object('id', p_id));
end;
$$;

-- Tasks move between three states on the board. Unlike a stage or a property,
-- undoing a task is allowed by whoever was allowed to close it: a supervisor
-- should not need an owner to correct a misclick.
create or replace function public.set_task_status(p_id uuid, p_status text)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_property uuid;
  v_stage uuid;
  v_assignee uuid;
  v_title text;
begin
  if p_status not in ('pending', 'in_progress', 'done') then
    raise exception 'BAD_STATUS';
  end if;

  select t.assigned_to_user_id, t.stage_id, t.title
    into v_assignee, v_stage, v_title
  from public.tasks t
  where t.id = p_id;

  if v_title is null then
    raise exception 'NOT_FOUND';
  end if;

  v_property := public.property_of_stage(v_stage);

  if not (
    public.can_do(v_property, 'edit')
    or (public.can_do(v_property, 'close_task') and v_assignee = auth.uid())
  ) then
    raise exception 'PERMISSION_DENIED';
  end if;

  -- The task's own closed_at is what we are rewriting, so only parents block.
  if public.stage_locked(v_stage) then
    raise exception 'PARENT_CLOSED';
  end if;

  update public.tasks set
    started_at = case
      when p_status = 'pending' then null
      else coalesce(started_at, now())
    end,
    closed_at = case when p_status = 'done' then coalesce(closed_at, now()) end,
    closed_by = case when p_status = 'done' then coalesce(closed_by, auth.uid()) end
  where id = p_id;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (v_property, auth.uid(), 'task_' || p_status,
          jsonb_build_object('id', p_id, 'name', v_title));
end;
$$;

-- ---------------------------------------------------------------------------
-- Team
-- ---------------------------------------------------------------------------
create or replace function public.invite_member(
  p_org uuid,
  p_email text,
  p_level public.access_level,
  p_job_title text default null,
  p_phone text default null,
  p_properties uuid[] default '{}'
)
returns public.invitations
language plpgsql security definer set search_path = public as $$
declare
  v_level public.access_level;
  v_row public.invitations;
  v_existing uuid;
begin
  v_level := public.my_level(p_org);

  if v_level is null or v_level not in ('OWNER', 'MANAGER', 'SUPERVISOR') then
    raise exception 'PERMISSION_DENIED';
  end if;
  if p_level = 'OWNER' then
    raise exception 'CANNOT_INVITE_OWNER';
  end if;
  -- A supervisor cannot create a peer or a boss.
  if v_level = 'SUPERVISOR' and p_level in ('MANAGER', 'SUPERVISOR') then
    raise exception 'PERMISSION_DENIED';
  end if;
  if coalesce(trim(p_email), '') = '' and coalesce(trim(p_phone), '') = '' then
    raise exception 'MISSING_CONTACT';
  end if;

  insert into public.invitations (
    org_id, invited_email, invited_phone, level, job_title,
    property_ids, created_by_id
  )
  values (
    p_org,
    nullif(trim(lower(p_email)), ''),
    nullif(trim(p_phone), ''),
    p_level,
    nullif(trim(p_job_title), ''),
    coalesce(p_properties, '{}'),
    auth.uid()
  )
  returning * into v_row;

  -- Already has an account? Tell them now.
  select id into v_existing from public.profiles
  where email = v_row.invited_email and v_row.invited_email is not null;

  if v_existing is not null then
    perform public.insert_notification(
      v_existing, 'دعوة جديدة', 'عندك دعوة للانضمام لفريق عمل.',
      'invitation', v_row.id::text
    );
  end if;

  return v_row;
end;
$$;

create or replace function public.accept_invitation(p_token text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_inv public.invitations;
  v_email text;
  v_prop uuid;
begin
  select * into v_inv from public.invitations
  where token = p_token and status = 'pending';

  if v_inv.id is null then
    raise exception 'INVALID_TOKEN';
  end if;
  if v_inv.expires_at < now() then
    update public.invitations set status = 'expired' where id = v_inv.id;
    raise exception 'EXPIRED_TOKEN';
  end if;

  select email into v_email from public.profiles where id = auth.uid();

  -- A stolen token is useless on another account.
  if v_inv.invited_email is not null
     and lower(coalesce(v_email, '')) <> lower(v_inv.invited_email) then
    raise exception 'EMAIL_MISMATCH';
  end if;

  insert into public.org_members (org_id, user_id, level, job_title, status)
  values (v_inv.org_id, auth.uid(), v_inv.level, v_inv.job_title, 'active')
  on conflict (org_id, user_id) do update
    set level = excluded.level,
        job_title = coalesce(excluded.job_title, public.org_members.job_title),
        status = 'active';

  foreach v_prop in array v_inv.property_ids
  loop
    insert into public.property_members (property_id, user_id)
    values (v_prop, auth.uid())
    on conflict do nothing;
  end loop;

  update public.invitations set status = 'accepted' where id = v_inv.id;

  return v_inv.org_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Notes
-- ---------------------------------------------------------------------------
create or replace function public.add_follow_up_note(
  p_property_id uuid,
  p_body text,
  p_stage_id uuid default null,
  p_task_id uuid default null,
  p_expense_id uuid default null
)
returns public.follow_up_notes
language plpgsql security definer set search_path = public as $$
declare
  v_note public.follow_up_notes;
  v_author text;
  w uuid;
begin
  if char_length(trim(coalesce(p_body, ''))) = 0 then
    raise exception 'EMPTY_NOTE';
  end if;
  if not public.can_do(p_property_id, 'notes') then
    raise exception 'PERMISSION_DENIED';
  end if;

  insert into public.follow_up_notes (
    property_id, stage_id, task_id, expense_id, author_id, body
  )
  values (p_property_id, p_stage_id, p_task_id, p_expense_id, auth.uid(), trim(p_body))
  returning * into v_note;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (p_property_id, auth.uid(), 'follow_up_note',
          jsonb_build_object('noteId', v_note.id, 'stageId', p_stage_id));

  select coalesce(nullif(full_name, ''), email, 'عضو') into v_author
  from public.profiles where id = auth.uid();

  for w in select public.property_watchers(p_property_id)
  loop
    if w <> auth.uid() then
      perform public.insert_notification(
        w, 'ملاحظة متابعة', format('%s أضاف ملاحظة.', v_author),
        'follow_up_note', v_note.id::text
      );
    end if;
  end loop;

  return v_note;
end;
$$;

-- ---------------------------------------------------------------------------
-- Statistics
-- ---------------------------------------------------------------------------
create or replace function public.statistics_overview(
  p_property uuid default null,
  p_org uuid default null,
  p_include_closed boolean default false
)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_result jsonb;
begin
  if p_property is not null and not public.can_do(p_property, 'stats') then
    raise exception 'PERMISSION_DENIED';
  end if;

  with scoped as (
    select p.*
    from public.properties p
    where (p_property is null or p.id = p_property)
      and (p_org is null or p.org_id = p_org)
      and (p_include_closed or p.closed_at is null)
      and public.can_do(p.id, 'stats')
  ),
  stage_stats as (
    select s.*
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
      select round(100.0 * count(*) filter (where closed_at is not null) / nullif(count(*), 0))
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
          and s.closed_at is null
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
  ) into v_result;

  return v_result;
end;
$$;

-- ---------------------------------------------------------------------------
-- Deadlines
--
-- Idempotent: it refuses to write a second notification of the same type for
-- the same entity on the same day, so calling it on every app launch is safe.
-- ---------------------------------------------------------------------------
create or replace function public.check_deadlines()
returns int language plpgsql security definer set search_path = public as $$
declare
  v_count int := 0;
  r record;
  w uuid;
begin
  for r in
    select s.id, s.name, s.deadline, s.property_id, p.name as property_name
    from public.stages s
    join public.properties p on p.id = s.property_id
    where p.closed_at is null
      and s.closed_at is null
      and s.deadline is not null
      and (s.deadline < current_date or s.deadline - current_date in (1, 3))
  loop
    for w in select public.property_watchers(r.property_id)
    loop
      if r.deadline < current_date then
        if not exists (
          select 1 from public.notifications n
          where n.user_id = w and n.type = 'overdue'
            and n.related_entity_id = r.id::text
            and n.created_at::date = current_date
        ) then
          perform public.insert_notification(
            w, 'مرحلة متأخرة',
            format('المرحلة "%s" في "%s" تجاوزت الموعد.', r.name, r.property_name),
            'overdue', r.id::text
          );
          v_count := v_count + 1;
        end if;
      else
        if not exists (
          select 1 from public.notifications n
          where n.user_id = w and n.type = 'deadline_reminder'
            and n.related_entity_id = r.id::text
            and n.created_at::date = current_date
        ) then
          perform public.insert_notification(
            w, 'تذكير بالموعد',
            format('المرحلة "%s" في "%s" قرب موعدها.', r.name, r.property_name),
            'deadline_reminder', r.id::text
          );
          v_count := v_count + 1;
        end if;
      end if;
    end loop;
  end loop;

  for r in
    select t.id, t.title, t.deadline, t.assigned_to_user_id
    from public.tasks t
    join public.stages s on s.id = t.stage_id
    join public.properties p on p.id = s.property_id
    where t.closed_at is null
      and s.closed_at is null
      and p.closed_at is null
      and t.deadline is not null
      and t.assigned_to_user_id is not null
      and (t.deadline < current_date or t.deadline - current_date in (1, 3))
  loop
    if not exists (
      select 1 from public.notifications n
      where n.user_id = r.assigned_to_user_id
        and n.type = (case when r.deadline < current_date then 'overdue' else 'deadline_reminder' end)
        and n.related_entity_id = r.id::text
        and n.created_at::date = current_date
    ) then
      perform public.insert_notification(
        r.assigned_to_user_id,
        case when r.deadline < current_date then 'مهمة متأخرة' else 'تذكير بمهمة' end,
        format('المهمة "%s".', r.title),
        case when r.deadline < current_date then 'overdue' else 'deadline_reminder' end,
        r.id::text
      );
      v_count := v_count + 1;
    end if;
  end loop;

  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- Notification triggers
--
-- Nothing in the app says "send a notification". These fire off the data, so
-- an action cannot happen without the people involved hearing about it.
-- auth.uid() is excluded so no one is told about their own action.
-- ---------------------------------------------------------------------------
create or replace function public.trg_task_notify()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.assigned_to_user_id is not null
     and (tg_op = 'INSERT' or new.assigned_to_user_id is distinct from old.assigned_to_user_id)
     and new.assigned_to_user_id is distinct from auth.uid() then
    perform public.insert_notification(
      new.assigned_to_user_id, 'مهمة جديدة',
      format('تم تعيين المهمة "%s" إليك.', new.title),
      'task_assigned', new.id::text
    );
  end if;
  return new;
end;
$$;

create trigger trg_tasks_notify after insert or update on public.tasks
for each row execute function public.trg_task_notify();

create or replace function public.trg_stage_notify()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.assigned_to_user_id is not null
     and new.assigned_to_user_id is distinct from old.assigned_to_user_id
     and new.assigned_to_user_id is distinct from auth.uid() then
    perform public.insert_notification(
      new.assigned_to_user_id, 'مرحلة معيّنة',
      format('تم تعيين المرحلة "%s" إليك.', new.name),
      'task_assigned', new.id::text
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
        w, 'مصروف جديد',
        format('تمت إضافة مصروف "%s" بقيمة %s.', new.title, new.amount),
        'expense', new.id::text
      );
    end if;
  end loop;

  insert into public.activity_logs (property_id, user_id, action, metadata)
  values (new.property_id, new.added_by_user_id, 'added_expense',
          jsonb_build_object('expenseId', new.id, 'amount', new.amount));

  -- Money moved, so the work has started.
  update public.properties set started_at = now()
  where id = new.property_id and started_at is null;
  if new.stage_id is not null then
    update public.stages set started_at = now()
    where id = new.stage_id and started_at is null;
  end if;
  return new;
end;
$$;

create trigger trg_expenses_notify after insert on public.expenses
for each row execute function public.trg_expense_notify();

-- A stage or property starts the moment anything happens under it.
create or replace function public.trg_stage_started()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  update public.stages set started_at = now()
  where id = new.stage_id and started_at is null;
  update public.properties set started_at = now()
  where id = public.property_of_stage(new.stage_id) and started_at is null;
  return new;
end;
$$;

create trigger trg_tasks_start after insert on public.tasks
for each row execute function public.trg_stage_started();

-- ---------------------------------------------------------------------------
-- RLS
--
-- Every read policy is can_do(..., 'view'). Every write policy names the
-- action it needs. The lock is enforced here, not in the app.
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.orgs enable row level security;
alter table public.org_members enable row level security;
alter table public.property_members enable row level security;
alter table public.properties enable row level security;
alter table public.stages enable row level security;
alter table public.tasks enable row level security;
alter table public.expenses enable row level security;
alter table public.follow_up_notes enable row level security;
alter table public.invitations enable row level security;
alter table public.notifications enable row level security;
alter table public.activity_logs enable row level security;
alter table public.app_config enable row level security;

-- profiles: yourself, plus anyone sharing an org with you.
create policy profiles_select on public.profiles for select to authenticated
using (id = auth.uid() or public.shares_org_with(id));
create policy profiles_insert on public.profiles for insert to authenticated
with check (id = auth.uid());
create policy profiles_update on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());

create policy orgs_select on public.orgs for select to authenticated
using (id in (select public.my_org_ids()));
create policy orgs_update on public.orgs for update to authenticated
using (public.my_level(id) in ('OWNER', 'MANAGER'))
with check (public.my_level(id) in ('OWNER', 'MANAGER'));
create policy orgs_delete on public.orgs for delete to authenticated
using (owner_id = auth.uid());

create policy members_select on public.org_members for select to authenticated
using (org_id in (select public.my_org_ids()));
create policy members_write on public.org_members for all to authenticated
using (public.my_level(org_id) in ('OWNER', 'MANAGER'))
with check (public.my_level(org_id) in ('OWNER', 'MANAGER'));

create policy property_members_select on public.property_members for select to authenticated
using (public.can_do(property_id, 'view'));
create policy property_members_write on public.property_members for all to authenticated
using (public.can_do(property_id, 'invite'))
with check (public.can_do(property_id, 'invite'));

create policy properties_select on public.properties for select to authenticated
using (public.can_do(id, 'view'));
create policy properties_insert on public.properties for insert to authenticated
with check (public.my_level(org_id) in ('OWNER', 'MANAGER'));
-- can_do('edit') is false on a closed property, so closing and reopening can
-- only go through close_item / reopen_item.
create policy properties_update on public.properties for update to authenticated
using (public.can_do(id, 'edit')) with check (public.can_do(id, 'edit'));
create policy properties_delete on public.properties for delete to authenticated
using (public.my_level(org_id) in ('OWNER', 'MANAGER'));

create policy stages_select on public.stages for select to authenticated
using (public.can_do(property_id, 'view'));
create policy stages_insert on public.stages for insert to authenticated
with check (public.can_do(property_id, 'edit'));
create policy stages_update on public.stages for update to authenticated
using (public.can_do(property_id, 'edit') and not public.stage_locked(id))
with check (public.can_do(property_id, 'edit'));
create policy stages_delete on public.stages for delete to authenticated
using (public.can_do(property_id, 'edit') and not public.stage_locked(id));

create policy tasks_select on public.tasks for select to authenticated
using (public.can_do(public.property_of_stage(stage_id), 'view'));
create policy tasks_insert on public.tasks for insert to authenticated
with check (
  public.can_do(public.property_of_stage(stage_id), 'edit')
  and not public.stage_locked(stage_id)
);
-- Supervisors and up edit any task. A worker may only touch their own.
create policy tasks_update on public.tasks for update to authenticated
using (
  not public.task_locked(id)
  and (
    public.can_do(public.property_of_stage(stage_id), 'edit')
    or (
      public.can_do(public.property_of_stage(stage_id), 'close_task')
      and assigned_to_user_id = auth.uid()
    )
  )
)
with check (
  public.can_do(public.property_of_stage(stage_id), 'edit')
  or assigned_to_user_id = auth.uid()
);
create policy tasks_delete on public.tasks for delete to authenticated
using (
  public.can_do(public.property_of_stage(stage_id), 'edit')
  and not public.stage_locked(stage_id)
);

create policy expenses_select on public.expenses for select to authenticated
using (public.can_do(property_id, 'view'));
create policy expenses_insert on public.expenses for insert to authenticated
with check (
  public.can_do(property_id, 'expense')
  and added_by_user_id = auth.uid()
  and (stage_id is null or not public.stage_locked(stage_id))
);
create policy expenses_update on public.expenses for update to authenticated
using (
  added_by_user_id = auth.uid()
  and not public.property_locked(property_id)
  and (stage_id is null or not public.stage_locked(stage_id))
)
with check (added_by_user_id = auth.uid());
create policy expenses_delete on public.expenses for delete to authenticated
using (public.can_do(property_id, 'edit') and not public.property_locked(property_id));

create policy notes_select on public.follow_up_notes for select to authenticated
using (public.can_do(property_id, 'view'));
create policy notes_insert on public.follow_up_notes for insert to authenticated
with check (public.can_do(property_id, 'notes') and author_id = auth.uid());
create policy notes_update on public.follow_up_notes for update to authenticated
using (author_id = auth.uid()) with check (author_id = auth.uid());
create policy notes_delete on public.follow_up_notes for delete to authenticated
using (
  author_id = auth.uid()
  or public.my_level(public.org_of_property(property_id)) in ('OWNER', 'MANAGER')
);

-- Invitees look theirs up by token before they are a member of anything.
create policy invitations_select on public.invitations for select to authenticated
using (
  org_id in (select public.my_org_ids())
  or lower(coalesce(invited_email, '')) = lower(coalesce(auth.jwt() ->> 'email', ''))
);
create policy invitations_write on public.invitations for all to authenticated
using (public.my_level(org_id) in ('OWNER', 'MANAGER', 'SUPERVISOR'))
with check (public.my_level(org_id) in ('OWNER', 'MANAGER', 'SUPERVISOR'));

create policy notifications_select on public.notifications for select to authenticated
using (user_id = auth.uid());
create policy notifications_update on public.notifications for update to authenticated
using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy notifications_delete on public.notifications for delete to authenticated
using (user_id = auth.uid());

create policy activity_select on public.activity_logs for select to authenticated
using (public.can_do(property_id, 'view'));
create policy activity_insert on public.activity_logs for insert to authenticated
with check (public.can_do(property_id, 'view') and user_id = auth.uid());

-- The only table anon can read: the splash screen needs it before login.
create policy app_config_select on public.app_config for select to anon, authenticated
using (true);

-- ---------------------------------------------------------------------------
-- Storage
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values
  ('receipts', 'receipts', true),
  ('property-images', 'property-images', true),
  ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- receipts and avatars are keyed by folder: the path must start with the
-- owner's uuid.
create policy storage_receipts_read on storage.objects for select
using (bucket_id = 'receipts');
create policy storage_receipts_rw on storage.objects for all to authenticated
using (bucket_id = 'receipts' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'receipts' and (storage.foldername(name))[1] = auth.uid()::text);

create policy storage_property_images_read on storage.objects for select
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

-- ---------------------------------------------------------------------------
-- Remote config seed
-- ---------------------------------------------------------------------------
insert into public.app_config (key, value) values
  ('min_supported_version', '"0.0.0"'::jsonb),
  ('latest_version', '"1.0.0"'::jsonb),
  ('force_update_message', '{"ar":"حدّث التطبيق للمتابعة","en":"Please update the app to continue","fr":"Veuillez mettre à jour l''application"}'::jsonb),
  ('force_update_link', '{"android":"","ios":""}'::jsonb),
  ('maintenance_mode', 'false'::jsonb),
  ('maintenance_offline_only', 'false'::jsonb),
  ('maintenance_message', '{"ar":"التطبيق تحت الصيانة مؤقتاً","en":"The app is temporarily under maintenance","fr":"L''application est en maintenance"}'::jsonb),
  ('maintenance_expected_end', 'null'::jsonb),
  ('feature_flags', '{"enable_whatsapp_share":true,"enable_owner_digital_approval":false,"enable_ocr_receipt":false}'::jsonb)
on conflict (key) do nothing;

-- Soft-delete the signed-in account. Rows stay so an admin can restore.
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

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------
grant usage on schema public to authenticated, anon;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant select on public.app_config to anon;
grant execute on all functions in schema public to authenticated;
