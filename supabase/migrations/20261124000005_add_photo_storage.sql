-- Private storage for vehicle photos.
--
-- Each user's photos live in a folder named after their user id:
--   vehicle-photos/<user id>/<vehicle id>.jpg
-- The policies below only allow access to files inside your own folder.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('vehicle-photos', 'vehicle-photos', false, 5242880, array['image/jpeg']);  -- 5 MB limit


create policy "Users can view their own vehicle photos" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'vehicle-photos'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy "Users can upload their own vehicle photos" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'vehicle-photos'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

-- Needed when replacing a photo (upload with upsert).
create policy "Users can replace their own vehicle photos" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'vehicle-photos'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  with check (
    bucket_id = 'vehicle-photos'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy "Users can delete their own vehicle photos" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'vehicle-photos'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );
