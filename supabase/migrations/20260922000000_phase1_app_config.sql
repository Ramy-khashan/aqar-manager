-- Phase 1: remote config (force update / maintenance / flags).
-- Readable by the app before login. Writes stay with the dashboard/service role.

create table if not exists public.app_config (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id)
);

alter table public.app_config enable row level security;

drop policy if exists app_config_select on public.app_config;
create policy app_config_select on public.app_config
  for select to anon, authenticated
  using (true);

grant select on public.app_config to anon, authenticated;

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
