-- Scan And Print: Supabase starter schema
-- Run in Supabase SQL Editor after creating a project.
create extension if not exists pgcrypto;

create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  shop_name text not null,
  phone text,
  address text,
  created_at timestamptz not null default now()
);

create table if not exists public.shop_members (
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner','staff')),
  primary key (shop_id,user_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  order_number bigint generated always as identity,
  customer_name text,
  customer_phone text,
  status text not null default 'new'
    check (status in ('new','printing','ready','picked_up','cancelled')),
  total_amount numeric(10,2) not null default 0,
  payment_status text not null default 'unpaid'
    check (payment_status in ('unpaid','paid','refunded')),
  created_at timestamptz not null default now()
);

create table if not exists public.order_files (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  storage_path text not null,
  original_name text not null,
  mime_type text,
  created_at timestamptz not null default now()
);

create table if not exists public.shop_rates (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  service_key text not null,
  price_per_page numeric(10,2) not null default 0,
  unique(shop_id, service_key)
);

alter table public.shops enable row level security;
alter table public.shop_members enable row level security;
alter table public.orders enable row level security;
alter table public.order_files enable row level security;
alter table public.shop_rates enable row level security;

-- Members can see shops they belong to.
create policy "members read own shops" on public.shops for select
using (exists (select 1 from public.shop_members m where m.shop_id=id and m.user_id=auth.uid()));

-- Authenticated users can create a shop for themselves.
create policy "users create own shop" on public.shops for insert
with check (owner_id=auth.uid());

create policy "members read membership" on public.shop_members for select
using (user_id=auth.uid());

create policy "users add own owner membership" on public.shop_members for insert
with check (user_id=auth.uid() and role='owner');

create policy "members manage orders" on public.orders for all
using (exists (select 1 from public.shop_members m where m.shop_id=orders.shop_id and m.user_id=auth.uid()))
with check (exists (select 1 from public.shop_members m where m.shop_id=orders.shop_id and m.user_id=auth.uid()));

create policy "members manage order files" on public.order_files for all
using (exists (
  select 1 from public.orders o join public.shop_members m on m.shop_id=o.shop_id
  where o.id=order_files.order_id and m.user_id=auth.uid()
))
with check (exists (
  select 1 from public.orders o join public.shop_members m on m.shop_id=o.shop_id
  where o.id=order_files.order_id and m.user_id=auth.uid()
));

create policy "members manage rates" on public.shop_rates for all
using (exists (select 1 from public.shop_members m where m.shop_id=shop_rates.shop_id and m.user_id=auth.uid()))
with check (exists (select 1 from public.shop_members m where m.shop_id=shop_rates.shop_id and m.user_id=auth.uid()));

-- IMPORTANT:
-- Before production, add a trusted server-side shop creation function that creates
-- shops + owner membership atomically. Never expose the Supabase service_role key
-- in browser code. Configure private Storage buckets and matching object policies.
