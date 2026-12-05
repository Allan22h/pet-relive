-- Pet Relive: run this once in Supabase → SQL Editor → New query → Run.
-- It creates the table that holds each person's dog and a private storage folder for its 3D model.
-- Every rule below means: you can only see and change your own dog.

create table if not exists public.pets (
  user_id    uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  profile    jsonb not null default '{}'::jsonb,   -- name, voice (bark), habits, size, colors, animation choices
  model_path text,                                  -- where the 3D model is in storage
  model_name text,
  model_size bigint,
  updated_at timestamptz not null default now()
);

alter table public.pets enable row level security;

drop policy if exists "read own pet"   on public.pets;
drop policy if exists "add own pet"    on public.pets;
drop policy if exists "change own pet" on public.pets;
drop policy if exists "delete own pet" on public.pets;
create policy "read own pet"   on public.pets for select using (auth.uid() = user_id);
create policy "add own pet"    on public.pets for insert with check (auth.uid() = user_id);
create policy "change own pet" on public.pets for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "delete own pet" on public.pets for delete using (auth.uid() = user_id);

-- private bucket for the models (50 MB per file, the free-plan maximum)
insert into storage.buckets (id, name, public, file_size_limit)
values ('pets', 'pets', false, 52428800)
on conflict (id) do nothing;

-- each person's files live in a folder named after their user id
drop policy if exists "read own pet files"   on storage.objects;
drop policy if exists "add own pet files"    on storage.objects;
drop policy if exists "change own pet files" on storage.objects;
drop policy if exists "delete own pet files" on storage.objects;
create policy "read own pet files" on storage.objects for select
  using (bucket_id = 'pets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "add own pet files" on storage.objects for insert
  with check (bucket_id = 'pets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "change own pet files" on storage.objects for update
  using (bucket_id = 'pets' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'pets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "delete own pet files" on storage.objects for delete
  using (bucket_id = 'pets' and (storage.foldername(name))[1] = auth.uid()::text);
