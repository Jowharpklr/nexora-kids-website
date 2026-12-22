-- NEXORA Kids orders: run this entire script in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  customer_name text not null,
  phone text not null,
  email text,
  series text not null check (series in ('Jungle Safari','Ocean World','Magic Kingdom','Space Explorer')),
  quantity integer not null check (quantity between 1 and 20),
  payment_method text not null,
  address text not null,
  pincode text not null check (pincode ~ '^[0-9]{6}$'),
  district text not null,
  notes text,
  status text not null default 'New' check (status in ('New','Confirmed','Dispatched','Delivered','Cancelled'))
);

alter table public.orders enable row level security;

-- Public visitors may submit orders, but cannot read or update orders.
drop policy if exists "Anyone can submit an order" on public.orders;
create policy "Anyone can submit an order"
on public.orders for insert
to anon, authenticated
with check (
  status = 'New'
  and customer_name <> ''
  and phone <> ''
);

-- Only the specified admin email can read and update orders.
drop policy if exists "NEXORA admin can read orders" on public.orders;
create policy "NEXORA admin can read orders"
on public.orders for select
to authenticated
using ((auth.jwt() ->> 'email') = 'jowharpklr@gmail.com');

drop policy if exists "NEXORA admin can update orders" on public.orders;
create policy "NEXORA admin can update orders"
on public.orders for update
to authenticated
using ((auth.jwt() ->> 'email') = 'jowharpklr@gmail.com')
with check ((auth.jwt() ->> 'email') = 'jowharpklr@gmail.com');

grant usage on schema public to anon, authenticated;
grant insert on public.orders to anon, authenticated;
grant select, update on public.orders to authenticated;
