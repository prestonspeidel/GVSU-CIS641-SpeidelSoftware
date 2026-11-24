-- Checks the database rules and security policies against a local Supabase database.
--
-- Run with:
--   psql "postgresql://postgres:postgres@127.0.0.1:55322/postgres" -v ON_ERROR_STOP=1 -f supabase/tests/database_checks.sql
--
-- Each check prints PASS, or stops the script with a FAIL message.
-- Everything runs inside one transaction that is rolled back at the end, so no test data is left behind.
--
-- Two test users:
--   Alice  aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa  owns a car, a boat with a trailer, a record and a reminder
--   Bob    bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb  tries to reach Alice's data

\set QUIET on
begin;

insert into auth.users (id, email) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.local'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.local');


-- ============================================================
-- Act as Alice and create her data
-- ============================================================
set local role authenticated;
set local request.jwt.claims = '{"sub": "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa", "role": "authenticated"}';

insert into public.vehicles (id, name, type, usage_unit, current_reading) values
  ('a0000000-0000-0000-0000-000000000001', 'Daily Driver', 'suv', 'miles', 85000),
  ('a0000000-0000-0000-0000-000000000002', 'Pontoon', 'boat', 'hours', 420);

insert into public.vehicles (id, name, type, usage_unit, parent_vehicle_id) values
  ('a0000000-0000-0000-0000-000000000003', 'Pontoon Trailer', 'trailer', 'none', 'a0000000-0000-0000-0000-000000000002');

insert into public.maintenance_records (id, vehicle_id, title, service_date, reading, cost) values
  ('a1000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Oil Change', '2026-06-12', 82500, 65);

insert into public.maintenance_reminders (id, vehicle_id, title, due_date, due_reading, repeat_months, repeat_reading) values
  ('a2000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Oil Change', '2026-12-12', 85500, 6, 5000);

insert into storage.objects (bucket_id, name, owner_id) values
  ('vehicle-photos', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa/a0000000-0000-0000-0000-000000000001.jpg', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');


-- ============================================================
-- Data rules (still acting as Alice)
-- ============================================================

do $$
begin
  if (select reading_updated_at from public.vehicles where id = 'a0000000-0000-0000-0000-000000000001') is null then
    raise exception 'FAIL: adding a vehicle should set reading_updated_at';
  end if;
  raise notice 'PASS: adding a vehicle sets reading_updated_at';
end $$;

do $$
begin
  insert into public.maintenance_records (vehicle_id, title, service_date, reading)
  values ('a0000000-0000-0000-0000-000000000001', 'Tire Rotation', '2026-11-01', 86000);

  if (select current_reading from public.vehicles where id = 'a0000000-0000-0000-0000-000000000001') <> 86000 then
    raise exception 'FAIL: a higher service reading should update the vehicle reading';
  end if;
  raise notice 'PASS: a higher service reading updates the vehicle reading';
end $$;

do $$
begin
  insert into public.maintenance_records (vehicle_id, title, service_date, reading)
  values ('a0000000-0000-0000-0000-000000000001', 'Old Repair', '2020-01-01', 30000);

  if (select current_reading from public.vehicles where id = 'a0000000-0000-0000-0000-000000000001') <> 86000 then
    raise exception 'FAIL: a lower service reading should not change the vehicle reading';
  end if;
  raise notice 'PASS: a lower service reading leaves the vehicle reading alone';
end $$;

do $$
begin
  begin
    insert into public.vehicles (name, type, usage_unit, parent_vehicle_id)
    values ('Bad Trailer', 'trailer', 'none', 'a0000000-0000-0000-0000-000000000001');
    raise exception 'FAIL: a trailer was attached to a car';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: a trailer cannot be attached to a car';
end $$;

do $$
begin
  begin
    insert into public.vehicles (name, type, usage_unit, parent_vehicle_id)
    values ('Second Trailer', 'trailer', 'none', 'a0000000-0000-0000-0000-000000000002');
    raise exception 'FAIL: a boat got a second trailer';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: a boat cannot have two trailers';
end $$;

do $$
begin
  begin
    insert into public.maintenance_records (vehicle_id, title, service_date, reading)
    values ('a0000000-0000-0000-0000-000000000003', 'Bearing Grease', '2026-04-01', 10);
    raise exception 'FAIL: a trailer record was saved with a reading';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: trailer records cannot have a reading';
end $$;

do $$
begin
  begin
    insert into public.maintenance_reminders (vehicle_id, title)
    values ('a0000000-0000-0000-0000-000000000001', 'No Due Date');
    raise exception 'FAIL: a reminder was saved without a due date or reading';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: a reminder needs a due date or reading';
end $$;

do $$
declare
  counts record;
begin
  select * into counts from public.vehicle_delete_counts('a0000000-0000-0000-0000-000000000002');
  if counts.record_count <> 0 or counts.reminder_count <> 0 or not counts.has_trailer then
    raise exception 'FAIL: delete counts for the boat are wrong: %', counts;
  end if;
  raise notice 'PASS: delete counts include the trailer';
end $$;

do $$
declare
  record_id uuid;
  next_id   uuid;
begin
  record_id := public.complete_reminder(
    'a2000000-0000-0000-0000-000000000001', 'Oil Change', '2026-11-20', 86000, 65, 'Synthetic');

  if not exists (
    select 1 from public.maintenance_reminders
     where id = 'a2000000-0000-0000-0000-000000000001'
       and completed_at is not null
       and completed_record_id = record_id
  ) then
    raise exception 'FAIL: complete_reminder did not link the new record';
  end if;
  raise notice 'PASS: complete_reminder creates a record and links it';

  begin
    perform public.complete_reminder('a2000000-0000-0000-0000-000000000001', 'Oil Change', '2026-11-20');
    raise exception 'FAIL: a reminder was completed twice';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: a reminder cannot be completed twice';

  next_id := public.schedule_next_reminder('a2000000-0000-0000-0000-000000000001', '2027-05-20', 91000);
  if not exists (
    select 1 from public.maintenance_reminders
     where id = next_id and completed_at is null and repeat_months = 6 and due_reading = 91000
  ) then
    raise exception 'FAIL: schedule_next_reminder did not copy the repeat settings';
  end if;
  raise notice 'PASS: schedule_next_reminder creates the next reminder';
end $$;


-- ============================================================
-- Act as Bob and try to reach Alice's data (NFR4)
-- ============================================================
set local request.jwt.claims = '{"sub": "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb", "role": "authenticated"}';

do $$
begin
  if (select count(*) from public.vehicles) <> 0
     or (select count(*) from public.maintenance_records) <> 0
     or (select count(*) from public.maintenance_reminders) <> 0 then
    raise exception 'FAIL: Bob can see Alice''s rows';
  end if;
  raise notice 'PASS: Bob cannot see Alice''s vehicles, records or reminders';
end $$;

do $$
declare
  changed int;
begin
  update public.vehicles set name = 'Hacked' where id = 'a0000000-0000-0000-0000-000000000001';
  get diagnostics changed = row_count;
  if changed <> 0 then
    raise exception 'FAIL: Bob updated Alice''s vehicle';
  end if;

  delete from public.maintenance_records where vehicle_id = 'a0000000-0000-0000-0000-000000000001';
  get diagnostics changed = row_count;
  if changed <> 0 then
    raise exception 'FAIL: Bob deleted Alice''s records';
  end if;
  raise notice 'PASS: Bob cannot update or delete Alice''s rows';
end $$;

do $$
begin
  begin
    insert into public.maintenance_records (vehicle_id, title, service_date)
    values ('a0000000-0000-0000-0000-000000000001', 'Sneaky', '2026-11-20');
    raise exception 'FAIL: Bob added a record to Alice''s vehicle';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: Bob cannot add records to Alice''s vehicle';
end $$;

do $$
begin
  begin
    insert into public.vehicles (user_id, name, type, usage_unit, current_reading)
    values ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Planted', 'car', 'miles', 1);
    raise exception 'FAIL: Bob created a vehicle owned by Alice';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: Bob cannot create rows for Alice';
end $$;

do $$
begin
  begin
    insert into public.vehicles (name, type, usage_unit, parent_vehicle_id)
    values ('Borrowed Trailer', 'trailer', 'none', 'a0000000-0000-0000-0000-000000000002');
    raise exception 'FAIL: Bob attached a trailer to Alice''s boat';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: Bob cannot attach a trailer to Alice''s boat';
end $$;

do $$
declare
  next_id uuid;
begin
  begin
    next_id := public.schedule_next_reminder('a2000000-0000-0000-0000-000000000001', '2027-01-01', null);
    raise exception 'FAIL: Bob scheduled a reminder on Alice''s vehicle';
  exception when others then
    if sqlerrm like 'FAIL:%' then raise; end if;
  end;
  raise notice 'PASS: Bob cannot use Alice''s reminders through the functions';
end $$;

do $$
begin
  if (select count(*) from storage.objects where bucket_id = 'vehicle-photos') <> 0 then
    raise exception 'FAIL: Bob can see Alice''s photos';
  end if;
  raise notice 'PASS: Bob cannot see Alice''s photos';
end $$;


-- ============================================================
-- Signed out (anon) gets nothing
-- ============================================================
set local role anon;
set local request.jwt.claims = '{"role": "anon"}';

do $$
begin
  begin
    perform count(*) from public.vehicles;
    raise exception 'FAIL: a signed-out request read the vehicles table';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.delete_account();
    raise exception 'FAIL: a signed-out request called delete_account';
  exception when insufficient_privilege then
    null;
  end;
  raise notice 'PASS: signed-out requests cannot read tables or call functions';
end $$;


-- ============================================================
-- Delete account removes the user and everything they own
-- ============================================================
reset role;
set local role authenticated;
set local request.jwt.claims = '{"sub": "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa", "role": "authenticated"}';

do $$
begin
  perform public.delete_account();
end $$;

reset role;
do $$
begin
  if exists (select 1 from auth.users where id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa')
     or exists (select 1 from public.vehicles where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa')
     or exists (select 1 from public.maintenance_records where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa') then
    raise exception 'FAIL: delete_account left data behind';
  end if;
  raise notice 'PASS: delete_account removes the user and their data';
end $$;

rollback;
\echo 'All database checks passed.'
