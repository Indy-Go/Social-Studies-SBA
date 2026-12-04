create table if not exists public.authorized_users (
  user_id uuid primary key references auth.users (id) on delete cascade,
  added_at timestamptz not null default now()
);

alter table public.authorized_users enable row level security;

create table if not exists public.responses (
  id text primary key,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  status text not null default 'draft' check (status in ('draft', 'complete')),
  answers jsonb not null default '{}'::jsonb,
  deleted_at timestamptz,
  updated_by uuid not null references auth.users (id)
);

alter table public.responses enable row level security;

create or replace function public.is_authorized_user()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.authorized_users
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_authorized_user() from public, anon;
grant execute on function public.is_authorized_user() to authenticated;

grant select, insert, update on public.responses to authenticated;

drop policy if exists "Approved members can read shared responses" on public.responses;
create policy "Approved members can read shared responses"
  on public.responses for select to authenticated
  using ((select public.is_authorized_user()));

drop policy if exists "Approved members can create shared responses" on public.responses;
create policy "Approved members can create shared responses"
  on public.responses for insert to authenticated
  with check (
    (select public.is_authorized_user())
    and updated_by = (select auth.uid())
  );

drop policy if exists "Approved members can update shared responses" on public.responses;
create policy "Approved members can update shared responses"
  on public.responses for update to authenticated
  using ((select public.is_authorized_user()))
  with check (
    (select public.is_authorized_user())
    and updated_by = (select auth.uid())
  );
