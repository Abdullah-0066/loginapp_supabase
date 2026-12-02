-- =====================================================================
--  Flutter Auth Demo - database setup
--  Paste this WHOLE file into Supabase  ->  SQL Editor  ->  Run
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) PROFILES table: one row per user, holds the user's ROLE
-- ---------------------------------------------------------------------
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  email       text,
  full_name   text,
  role        text not null default 'user' check (role in ('user', 'admin')),
  created_at  timestamptz default now()
);

-- When someone signs up (row added to auth.users), create their profile.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, new.raw_user_meta_data ->> 'full_name');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Small helper: "is the logged-in user an admin?"
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- ---------------------------------------------------------------------
-- 2) NOTES table: the data our app reads and writes
-- ---------------------------------------------------------------------
create table public.notes (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title       text not null,
  created_at  timestamptz default now()
);

-- ---------------------------------------------------------------------
-- 3) AUTHORIZATION: Row Level Security (RLS)
--    RLS ON  = nobody can touch a row unless a policy allows it.
-- ---------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.notes    enable row level security;

-- PROFILES: you see your own profile, admins see everyone.
-- (No UPDATE policy, so users cannot promote themselves to admin.)
create policy "Read own profile or admin reads all"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

-- NOTES: users see/add/delete only their own notes. Admins see & delete all.
create policy "Read own notes or admin reads all"
  on public.notes for select
  using (auth.uid() = user_id or public.is_admin());

create policy "Insert own notes"
  on public.notes for insert
  with check (auth.uid() = user_id);

create policy "Delete own notes or admin deletes any"
  on public.notes for delete
  using (auth.uid() = user_id or public.is_admin());

-- ---------------------------------------------------------------------
-- 4) Make someone an admin (run AFTER they have signed up in the app)
-- ---------------------------------------------------------------------
-- update public.profiles set role = 'admin' where email = 'teacher@example.com';
