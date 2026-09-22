-- Fix Auth "Database error saving new user".
-- The auth.users insert rolls back when public.handle_new_user() fails
-- (usually profiles.email / profiles.phone unique, or leftover rows).

-- Free unique keys on profiles whose auth user was deleted.
update public.profiles p
set
  email = 'orphaned-' || p.id::text || '@invalid.local',
  phone = null
where not exists (select 1 from auth.users u where u.id = p.id);

-- Same phone on two live users should not block signup.
alter table public.profiles drop constraint if exists profiles_phone_key;
drop index if exists profiles_phone_key;
create unique index if not exists profiles_phone_unique
  on public.profiles (phone)
  where phone is not null and length(trim(phone)) > 0;

drop policy if exists profiles_insert on public.profiles;
create policy profiles_insert on public.profiles for insert to authenticated
with check (id = auth.uid());

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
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

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

grant usage on schema public to supabase_auth_admin;
grant insert, update, select on public.profiles to supabase_auth_admin;
grant execute on function public.handle_new_user() to supabase_auth_admin;
