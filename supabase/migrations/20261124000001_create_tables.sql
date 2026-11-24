-- Tables for Logbook: vehicles, maintenance records (completed work),
-- and maintenance reminders (planned work).
--
-- Every row stores the owner's user_id so the security rules (RLS) can
-- check ownership without joining other tables.

create type public.vehicle_type as enum (
  'car', 'truck', 'suv', 'motorcycle', 'boat', 'trailer', 'other'
);

-- How a vehicle's usage is measured. Trailers have no reading, so they use 'none'.
create type public.usage_unit as enum (
  'miles', 'kilometers', 'hours', 'none'
);


-- Vehicles and boats. A trailer is also a vehicle, attached to a boat through parent_vehicle_id.
create table public.vehicles (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null default auth.uid() references auth.users (id) on delete cascade,
  parent_vehicle_id  uuid references public.vehicles (id) on delete cascade,
  name               text not null,
  type               public.vehicle_type not null,
  usage_unit         public.usage_unit not null,
  current_reading    numeric(10, 1),
  reading_updated_at timestamptz,
  year               int,
  make               text,
  model              text,
  identifier         text,  -- VIN for road vehicles, hull ID for boats
  notes              text,
  icon_symbol        text,  -- key of the chosen symbol, e.g. 'suv'
  icon_color         text,  -- hex color, e.g. '#138A7E'
  photo_path         text,  -- storage key; when set, the photo is shown instead of the symbol
  archived_at        timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),

  constraint name_not_blank       check (length(trim(name)) between 1 and 60),
  constraint reading_not_negative check (current_reading >= 0),
  constraint year_in_range        check (year between 1900 and 2100),
  constraint trailer_has_parent   check ((type = 'trailer') = (parent_vehicle_id is not null)),
  constraint trailer_has_no_unit  check (type <> 'trailer' or usage_unit = 'none'),
  constraint reading_matches_unit check ((usage_unit = 'none') = (current_reading is null))
);

-- A boat can have at most one trailer.
create unique index one_trailer_per_boat on public.vehicles (parent_vehicle_id)
  where parent_vehicle_id is not null;

create index vehicles_user_id on public.vehicles (user_id);


-- Maintenance that has been done.
create table public.maintenance_records (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  vehicle_id   uuid not null references public.vehicles (id) on delete cascade,
  title        text not null,
  service_date date not null,
  reading      numeric(10, 1),  -- mileage or engine hours when the work was done
  cost         numeric(10, 2),
  notes        text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),

  constraint title_not_blank      check (length(trim(title)) between 1 and 80),
  constraint reading_not_negative check (reading >= 0),
  constraint cost_not_negative    check (cost >= 0)
);

create index records_vehicle_date on public.maintenance_records (vehicle_id, service_date desc);
create index records_user_id on public.maintenance_records (user_id);


-- Maintenance that is planned. Due by a date, a reading, or both (whichever comes first).
create table public.maintenance_reminders (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid not null default auth.uid() references auth.users (id) on delete cascade,
  vehicle_id          uuid not null references public.vehicles (id) on delete cascade,
  title               text not null,
  due_date            date,
  due_reading         numeric(10, 1),
  repeat_months       int,             -- user-entered interval, e.g. every 6 months
  repeat_reading      numeric(10, 1),  -- user-entered interval, e.g. every 5,000 miles
  notes               text,
  completed_at        timestamptz,
  completed_record_id uuid references public.maintenance_records (id) on delete set null,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),

  constraint title_not_blank          check (length(trim(title)) between 1 and 80),
  constraint has_due_condition        check (due_date is not null or due_reading is not null),
  constraint due_reading_not_negative check (due_reading >= 0),
  constraint repeat_months_in_range   check (repeat_months between 1 and 120),
  constraint repeat_reading_positive  check (repeat_reading > 0)
);

create index reminders_open_by_vehicle on public.maintenance_reminders (vehicle_id)
  where completed_at is null;
create index reminders_user_id on public.maintenance_reminders (user_id);
create index reminders_completed_record_id on public.maintenance_reminders (completed_record_id);
