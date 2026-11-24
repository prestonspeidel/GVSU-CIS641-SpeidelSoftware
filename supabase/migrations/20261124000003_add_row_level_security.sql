-- Row level security: each signed-in user can only see and change their own rows (NFR4).
--
-- (select auth.uid()) is Supabase's recommended form. Postgres runs it once per query
-- instead of once per row, which keeps these checks fast.


-- Only signed-in users can use the tables at all. Signed-out requests get nothing.
revoke all on public.vehicles, public.maintenance_records, public.maintenance_reminders from anon;
grant select, insert, update, delete
  on public.vehicles, public.maintenance_records, public.maintenance_reminders
  to authenticated;


alter table public.vehicles enable row level security;

create policy "Users can view their own vehicles" on public.vehicles
  for select to authenticated using (user_id = (select auth.uid()));
create policy "Users can add their own vehicles" on public.vehicles
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "Users can update their own vehicles" on public.vehicles
  for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users can delete their own vehicles" on public.vehicles
  for delete to authenticated using (user_id = (select auth.uid()));


alter table public.maintenance_records enable row level security;

create policy "Users can view their own records" on public.maintenance_records
  for select to authenticated using (user_id = (select auth.uid()));
create policy "Users can add their own records" on public.maintenance_records
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "Users can update their own records" on public.maintenance_records
  for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users can delete their own records" on public.maintenance_records
  for delete to authenticated using (user_id = (select auth.uid()));


alter table public.maintenance_reminders enable row level security;

create policy "Users can view their own reminders" on public.maintenance_reminders
  for select to authenticated using (user_id = (select auth.uid()));
create policy "Users can add their own reminders" on public.maintenance_reminders
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "Users can update their own reminders" on public.maintenance_reminders
  for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users can delete their own reminders" on public.maintenance_reminders
  for delete to authenticated using (user_id = (select auth.uid()));
