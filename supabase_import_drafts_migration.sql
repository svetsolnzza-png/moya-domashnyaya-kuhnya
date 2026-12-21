-- Recipe import drafts: private drafts saved per signed-in user.
create table if not exists public.recipe_import_drafts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_url text not null,
  platform text not null,
  title text,
  raw_text text,
  status text not null default 'pending'
    check (status in ('pending','reviewed','imported','rejected')),
  created_at timestamptz not null default now()
);
create index if not exists recipe_import_drafts_user_created_idx
  on public.recipe_import_drafts(user_id, created_at desc);
alter table public.recipe_import_drafts enable row level security;
drop policy if exists "users manage own recipe import drafts" on public.recipe_import_drafts;
create policy "users manage own recipe import drafts"
  on public.recipe_import_drafts for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
