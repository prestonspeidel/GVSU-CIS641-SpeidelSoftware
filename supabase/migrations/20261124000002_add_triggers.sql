-- Triggers that keep the data consistent no matter which client writes it.
--
-- Every function sets search_path = '' and uses full names (public.vehicles)
-- so it can't be tricked into using a different table with the same name.


-- Keep updated_at current on every edit.
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_updated_at before update on public.vehicles
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.maintenance_records
  for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.maintenance_reminders
  for each row execute function public.set_updated_at();


-- Rules for vehicles that a simple check constraint can't express.
create function public.check_vehicle_rules()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  parent_type  public.vehicle_type;
  parent_owner uuid;
begin
  -- A vehicle can't be turned into a trailer later, or a trailer into a vehicle.
  if tg_op = 'UPDATE' and (old.type = 'trailer') <> (new.type = 'trailer') then
    raise exception 'A vehicle cannot be changed to or from a trailer';
  end if;

  -- A trailer has to belong to one of the same user's boats.
  if new.parent_vehicle_id is not null then
    select type, user_id
      into parent_type, parent_owner
      from public.vehicles
     where id = new.parent_vehicle_id;

    if parent_type is distinct from 'boat' or parent_owner is distinct from new.user_id then
      raise exception 'A trailer must belong to one of your boats';
    end if;
  end if;

  -- Remember when the reading last changed, for the "Last updated 12 days ago" label.
  if new.current_reading is not null
     and (tg_op = 'INSERT' or new.current_reading is distinct from old.current_reading) then
    new.reading_updated_at = now();
  end if;

  return new;
end;
$$;

create trigger check_vehicle_rules before insert or update on public.vehicles
  for each row execute function public.check_vehicle_rules();


-- A record must point at one of the user's own vehicles,
-- and trailers (no unit) can't have a reading.
create function public.check_record_rules()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  vehicle_owner uuid;
  vehicle_unit  public.usage_unit;
begin
  select user_id, usage_unit
    into vehicle_owner, vehicle_unit
    from public.vehicles
   where id = new.vehicle_id;

  if vehicle_owner is distinct from new.user_id then
    raise exception 'Vehicle not found';
  end if;

  if vehicle_unit = 'none' and new.reading is not null then
    raise exception 'Trailers do not track a reading';
  end if;

  return new;
end;
$$;

create trigger check_record_rules before insert or update on public.maintenance_records
  for each row execute function public.check_record_rules();


-- Same rules for reminders: own vehicle only, and date-only reminders for trailers.
create function public.check_reminder_rules()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  vehicle_owner uuid;
  vehicle_unit  public.usage_unit;
begin
  select user_id, usage_unit
    into vehicle_owner, vehicle_unit
    from public.vehicles
   where id = new.vehicle_id;

  if vehicle_owner is distinct from new.user_id then
    raise exception 'Vehicle not found';
  end if;

  if vehicle_unit = 'none' and (new.due_reading is not null or new.repeat_reading is not null) then
    raise exception 'Trailer reminders can only be date-based';
  end if;

  return new;
end;
$$;

create trigger check_reminder_rules before insert or update on public.maintenance_reminders
  for each row execute function public.check_reminder_rules();


-- Logging service with a higher reading moves the vehicle's reading forward.
-- A lower reading (for example, entering an old service) leaves it alone.
create function public.bump_vehicle_reading()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.reading is not null then
    update public.vehicles
       set current_reading = new.reading
     where id = new.vehicle_id
       and current_reading < new.reading;
  end if;

  return new;
end;
$$;

create trigger bump_vehicle_reading after insert or update of reading on public.maintenance_records
  for each row execute function public.bump_vehicle_reading();
