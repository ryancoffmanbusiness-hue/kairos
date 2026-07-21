-- Run this once in Supabase > SQL Editor
create table if not exists public.kairos_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.kairos_state enable row level security;

drop policy if exists "Users can read their own KAIROS state" on public.kairos_state;
create policy "Users can read their own KAIROS state"
on public.kairos_state for select to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert their own KAIROS state" on public.kairos_state;
create policy "Users can insert their own KAIROS state"
on public.kairos_state for insert to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update their own KAIROS state" on public.kairos_state;
create policy "Users can update their own KAIROS state"
on public.kairos_state for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, update on public.kairos_state to authenticated;


create table if not exists public.kairos_backups (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  data jsonb not null,
  created_at timestamptz not null default now()
);

alter table public.kairos_backups enable row level security;

drop policy if exists "Users manage their own KAIROS backups" on public.kairos_backups;
create policy "Users manage their own KAIROS backups"
on public.kairos_backups
for all
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, delete on public.kairos_backups to authenticated;
