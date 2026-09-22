-- Push delivery: call the notify-push Edge Function whenever a notification row
-- is inserted. This is the SQL equivalent of a Database Webhook, but it calls
-- pg_net directly so it does not depend on the supabase_functions schema that
-- the dashboard creates only after its first webhook.
-- notify-push runs with verify_jwt = false, so no auth header is required here.

create extension if not exists pg_net;

create or replace function public.notify_push_on_notification()
returns trigger
language plpgsql
security definer
set search_path = public, net
as $$
begin
  perform net.http_post(
    url := 'https://ohoptzzebxcfrdxzdfdu.supabase.co/functions/v1/notify-push',
    headers := '{"Content-Type":"application/json"}'::jsonb,
    body := jsonb_build_object(
      'type', 'INSERT',
      'table', 'notifications',
      'schema', 'public',
      'record', to_jsonb(new)
    ),
    timeout_milliseconds := 5000
  );
  return new;
exception
  when others then
    -- Never block the insert if push delivery cannot be queued.
    return new;
end;
$$;

drop trigger if exists notifications_push_webhook on public.notifications;

create trigger notifications_push_webhook
  after insert on public.notifications
  for each row
  execute function public.notify_push_on_notification();
