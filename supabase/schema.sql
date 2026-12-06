-- Midnight Together: public chat store on Supabase.
-- Run once in the Supabase dashboard: SQL Editor > New query > paste > Run.
--
-- It mirrors the artifact db exactly: three collections (profiles, posts, dm),
-- one JSON document per person in each. Everyone can read every document;
-- a signed-in person (anonymous sign-in counts) can create and change only
-- their own. The project owner edits or deletes anything from the dashboard
-- (Table Editor), which bypasses these rules.

create table if not exists public.docs (
  col        text        not null check (col in ('profiles', 'posts', 'dm')),
  uid        uuid        not null references auth.users (id) on delete cascade,
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (col, uid),
  -- One person's documents stay small: 40 posts, or 100 messages per private thread.
  constraint docs_size check (pg_column_size(data) <= 262144)
);

alter table public.docs enable row level security;
-- Lets realtime send the whole old row on delete, so clients can drop it.
alter table public.docs replica identity full;

drop policy if exists "anyone reads" on public.docs;
create policy "anyone reads" on public.docs
  for select to anon, authenticated
  using (true);

drop policy if exists "own doc insert" on public.docs;
create policy "own doc insert" on public.docs
  for insert to authenticated
  with check (uid = auth.uid());

drop policy if exists "own doc update" on public.docs;
create policy "own doc update" on public.docs
  for update to authenticated
  using (uid = auth.uid())
  with check (uid = auth.uid());

revoke all on public.docs from anon, authenticated;
grant select on public.docs to anon, authenticated;
grant insert, update on public.docs to authenticated;

-- Live updates. Errors with "already member of publication" if run twice: that is fine.
alter publication supabase_realtime add table public.docs;
