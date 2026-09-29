-- Additive: three-state task board (pending / in_progress / done).
-- Safe to run on a live database that already has 20260929000000_init.sql.

alter table public.tasks add column if not exists started_at timestamptz;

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

grant execute on function public.set_task_status(uuid, text) to authenticated;

notify pgrst, 'reload schema';
