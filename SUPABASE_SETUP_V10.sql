-- KAIROS v10 structured database
create extension if not exists pgcrypto;

create table if not exists public.entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 section text not null,
 topic text default '',
 tags text[] default '{}',
 people_text text default '',
 place_text text default '',
 entry_date timestamptz not null default now(),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

create table if not exists public.people (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null,
 relationship text default '',
 met_context text default '',
 notes text default '',
 created_at timestamptz not null default now()
);

create table if not exists public.places (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null,
 city_region text default '',
 country text default '',
 visit_dates text default '',
 details text default '',
 created_at timestamptz not null default now()
);

create table if not exists public.inventory_items (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 category text not null,
 name text not null,
 quantity numeric default 1,
 location text default '',
 condition text default '',
 cost numeric default 0,
 next_check text default '',
 notes text default '',
 created_at timestamptz not null default now()
);

create table if not exists public.habits (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null,
 habit_type text not null,
 started_at timestamptz not null default now(),
 active boolean not null default true,
 created_at timestamptz not null default now()
);

create table if not exists public.goals (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 section text not null,
 why text default '',
 status text default 'active',
 created_at timestamptz not null default now()
);

create table if not exists public.goal_steps (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 goal_id uuid not null references public.goals(id) on delete cascade,
 title text not null,
 position integer default 0,
 completed boolean default false,
 created_at timestamptz not null default now()
);

create table if not exists public.financial_items (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 item_type text not null,
 name text not null,
 amount numeric default 0,
 notes text default '',
 created_at timestamptz not null default now()
);

alter table public.entries enable row level security;
alter table public.people enable row level security;
alter table public.places enable row level security;
alter table public.inventory_items enable row level security;
alter table public.habits enable row level security;
alter table public.goals enable row level security;
alter table public.goal_steps enable row level security;
alter table public.financial_items enable row level security;

do $$
declare t text;
begin
  foreach t in array array['entries','people','places','inventory_items','habits','goals','goal_steps','financial_items']
  loop
    execute format('drop policy if exists own_%I on public.%I',t,t);
    execute format('create policy own_%I on public.%I for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id)',t,t);
    execute format('grant select, insert, update, delete on public.%I to authenticated',t);
  end loop;
end $$;
