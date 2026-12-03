-- CMSH Navigator: run once in Supabase > SQL Editor (safe to run again).
-- Use the same Supabase project and the same sign-in user as the Exercise Tool ("Browser Tools").
-- Each signed-in user can only see and change their own rows and their own files.

-- One row per document code (e.g. RS14, CMSHA): verification date and note, "newer version" date,
-- and documents you added or replaced (with their earlier copies, so you can revert).
create table if not exists public.cmsh_docs (
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  code        text not null,
  data        jsonb not null default '{}'::jsonb,
  files       jsonb not null default '[]'::jsonb,   -- every stored file this row points to: [{id, name, size, sb}]; stored at <user id>/<id>
  rev         integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  primary key (user_id, code)
);

alter table public.cmsh_docs enable row level security;
drop policy if exists "own cmsh docs" on public.cmsh_docs;
create policy "own cmsh docs" on public.cmsh_docs
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.cmsh_docs from anon;
grant select, insert, update, delete on public.cmsh_docs to authenticated;

-- Saved searches: question, description, keywords, filters, match setting and the results snapshot.
create table if not exists public.cmsh_searches (
  id          text primary key,
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data        jsonb not null,
  rev         integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists cmsh_searches_user_created on public.cmsh_searches (user_id, created_at);

alter table public.cmsh_searches enable row level security;
drop policy if exists "own cmsh searches" on public.cmsh_searches;
create policy "own cmsh searches" on public.cmsh_searches
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.cmsh_searches from anon;
grant select, insert, update, delete on public.cmsh_searches to authenticated;

-- File storage: a private bucket for the documents you add (the section index and the original PDF).
insert into storage.buckets (id, name, public, file_size_limit)
values ('cmsh-files', 'cmsh-files', false, 52428800)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit;

drop policy if exists "own cmsh files: read" on storage.objects;
create policy "own cmsh files: read" on storage.objects for select to authenticated
  using (bucket_id = 'cmsh-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own cmsh files: add" on storage.objects;
create policy "own cmsh files: add" on storage.objects for insert to authenticated
  with check (bucket_id = 'cmsh-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own cmsh files: replace" on storage.objects;
create policy "own cmsh files: replace" on storage.objects for update to authenticated
  using (bucket_id = 'cmsh-files' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'cmsh-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own cmsh files: delete" on storage.objects;
create policy "own cmsh files: delete" on storage.objects for delete to authenticated
  using (bucket_id = 'cmsh-files' and (storage.foldername(name))[1] = (select auth.uid())::text);
