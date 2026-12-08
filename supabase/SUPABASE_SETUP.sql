-- Sahani Interior cloud-sync foundation for Supabase
-- Run this in Supabase SQL Editor. Do not put a service_role key in the browser.
-- Add each approved user's auth.users UUID to company_members as described in README-SUPABASE.md.

create table if not exists public.company_members (
  workspace_id text not null default 'sahani-interior',
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'staff' check (role in ('owner', 'staff')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

create table if not exists public.app_records (
  workspace_id text not null default 'sahani-interior',
  collection text not null check (collection in (
    'business', 'clients', 'payments', 'vendors', 'vendorPayments', 'materials'
  )),
  record_key text not null,
  payload jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid not null default auth.uid() references auth.users(id),
  primary key (workspace_id, collection, record_key)
);

create index if not exists app_records_workspace_collection_idx
  on public.app_records (workspace_id, collection);

alter table public.company_members enable row level security;
alter table public.app_records enable row level security;

-- A signed-in user can only discover their own membership row.
drop policy if exists "Members can read own membership" on public.company_members;
create policy "Members can read own membership"
  on public.company_members for select to authenticated
  using (user_id = (select auth.uid()));

-- Only manually approved members can read/write this workspace's business records.
drop policy if exists "Approved members can read workspace records" on public.app_records;
create policy "Approved members can read workspace records"
  on public.app_records for select to authenticated
  using (
    workspace_id = 'sahani-interior'
    and exists (
      select 1 from public.company_members m
      where m.workspace_id = app_records.workspace_id
        and m.user_id = (select auth.uid())
    )
  );

drop policy if exists "Approved members can insert workspace records" on public.app_records;
create policy "Approved members can insert workspace records"
  on public.app_records for insert to authenticated
  with check (
    workspace_id = 'sahani-interior'
    and updated_by = (select auth.uid())
    and exists (
      select 1 from public.company_members m
      where m.workspace_id = app_records.workspace_id
        and m.user_id = (select auth.uid())
    )
  );

drop policy if exists "Approved members can update workspace records" on public.app_records;
create policy "Approved members can update workspace records"
  on public.app_records for update to authenticated
  using (
    workspace_id = 'sahani-interior'
    and exists (
      select 1 from public.company_members m
      where m.workspace_id = app_records.workspace_id
        and m.user_id = (select auth.uid())
    )
  )
  with check (
    workspace_id = 'sahani-interior'
    and updated_by = (select auth.uid())
    and exists (
      select 1 from public.company_members m
      where m.workspace_id = app_records.workspace_id
        and m.user_id = (select auth.uid())
    )
  );

drop policy if exists "Approved members can delete workspace records" on public.app_records;
create policy "Approved members can delete workspace records"
  on public.app_records for delete to authenticated
  using (
    workspace_id = 'sahani-interior'
    and exists (
      select 1 from public.company_members m
      where m.workspace_id = app_records.workspace_id
        and m.user_id = (select auth.uid())
    )
  );

-- Enable realtime updates for records. Safe to re-run if already published.
do $$
begin
  alter publication supabase_realtime add table public.app_records;
exception
  when duplicate_object then null;
end;
$$;
