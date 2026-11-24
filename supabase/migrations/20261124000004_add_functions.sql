-- Functions the app calls with supabase.rpc(...).
--
-- Parameters start with p_ so they can't be confused with column names.
-- All functions except delete_account run as the calling user ("security invoker"),
-- so the row level security rules still apply inside them.


-- Mark a reminder complete and create its service record in one step.
-- If either part fails, neither is saved.
create function public.complete_reminder(
  p_reminder_id  uuid,
  p_title        text,
  p_service_date date,
  p_reading      numeric default null,
  p_cost         numeric default null,
  p_notes        text default null
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  reminder      public.maintenance_reminders;
  new_record_id uuid;
begin
  select *
    into reminder
    from public.maintenance_reminders
   where id = p_reminder_id
     for update;  -- lock the row so two devices can't complete it at the same time

  if not found then
    raise exception 'Reminder not found';
  end if;

  if reminder.completed_at is not null then
    raise exception 'This reminder is already completed';
  end if;

  insert into public.maintenance_records (vehicle_id, title, service_date, reading, cost, notes)
  values (reminder.vehicle_id, p_title, p_service_date, p_reading, p_cost, p_notes)
  returning id into new_record_id;

  update public.maintenance_reminders
     set completed_at = now(),
         completed_record_id = new_record_id
   where id = p_reminder_id;

  return new_record_id;
end;
$$;


-- Create the next reminder after a repeating one is completed.
-- The app works out the new due date/reading and shows it to the user first.
create function public.schedule_next_reminder(
  p_completed_reminder_id uuid,
  p_due_date              date default null,
  p_due_reading           numeric default null
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  previous        public.maintenance_reminders;
  new_reminder_id uuid;
begin
  select *
    into previous
    from public.maintenance_reminders
   where id = p_completed_reminder_id;

  if not found then
    raise exception 'Reminder not found';
  end if;

  if previous.completed_at is null then
    raise exception 'Complete the reminder before scheduling the next one';
  end if;

  insert into public.maintenance_reminders
    (vehicle_id, title, due_date, due_reading, repeat_months, repeat_reading, notes)
  values
    (previous.vehicle_id, previous.title, p_due_date, p_due_reading,
     previous.repeat_months, previous.repeat_reading, previous.notes)
  returning id into new_reminder_id;

  return new_reminder_id;
end;
$$;


-- Counts shown in the delete confirmation, e.g.
-- "This permanently deletes 14 service records, 3 reminders, and its trailer."
-- Includes the trailer's rows when deleting a boat.
create function public.vehicle_delete_counts(p_vehicle_id uuid)
returns table (record_count int, reminder_count int, has_trailer boolean)
language sql
stable
security invoker
set search_path = ''
as $$
  with vehicle_and_trailer as (
    select id
      from public.vehicles
     where id = p_vehicle_id
        or parent_vehicle_id = p_vehicle_id
  )
  select
    (select count(*)::int
       from public.maintenance_records
      where vehicle_id in (select id from vehicle_and_trailer)),
    (select count(*)::int
       from public.maintenance_reminders
      where vehicle_id in (select id from vehicle_and_trailer)
        and completed_at is null),
    exists (select 1 from public.vehicles where parent_vehicle_id = p_vehicle_id);
$$;


-- Permanently delete the signed-in user's account. Their vehicles, records and reminders
-- are removed automatically by the "on delete cascade" foreign keys.
-- The app deletes the user's photos through the Storage API before calling this,
-- because Supabase doesn't allow deleting storage files with SQL.
--
-- This one runs with elevated rights ("security definer") because users can't delete
-- from auth.users themselves. It only ever deletes the caller's own account.
create function public.delete_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in';
  end if;

  delete from auth.users where id = auth.uid();
end;
$$;


-- Only signed-in users can call these functions.
revoke execute on function
  public.complete_reminder(uuid, text, date, numeric, numeric, text),
  public.schedule_next_reminder(uuid, date, numeric),
  public.vehicle_delete_counts(uuid),
  public.delete_account()
from public, anon;

grant execute on function
  public.complete_reminder(uuid, text, date, numeric, numeric, text),
  public.schedule_next_reminder(uuid, date, numeric),
  public.vehicle_delete_counts(uuid),
  public.delete_account()
to authenticated;
