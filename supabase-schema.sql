-- ============================================================
-- Herbal & Unique (Store 1) — Supabase schema
-- Paste this whole file into your Supabase project's SQL Editor
-- (Dashboard → SQL Editor → New query) and press Run ONCE.
-- Safe to run again: every statement is "if not exists"-style
-- or replaces the policies it creates.
-- ============================================================

-- ---------- Orders ----------
-- One row per order. "id" is the store's order number (#1009, …).
-- "items" holds the order's item list as JSON text, e.g.
--   [{"name":"PROLAN","qty":1,"price":3000}]
-- "total" is the order total in rupees (COD amount).
create table if not exists public.hu_orders (
  id            bigint primary key,
  created_at    timestamptz not null default now(),
  customer_name text,
  phone         text,
  address       text,
  landmark      text,
  city          text,
  items         text,
  total         int,
  status        text default 'new',
  source        text,
  note          text
);

-- ---------- Products (Enable / Disable state only) ----------
-- One row per product id. status is 'active' (shown in the shop)
-- or 'draft' (hidden). Product names/prices/photos still live in
-- the site code — this table only carries the on/off switch.
create table if not exists public.hu_products (
  id     text primary key,
  status text
);

-- ---------- Settings ----------
-- Key/value store. Currently used for one key:
--   owner_password_hash = SHA-256 hash of the dashboard password,
--   so a password changed on one device works on every device.
create table if not exists public.hu_settings (
  key   text primary key,
  value text
);

-- ---------- Seed product switches ----------
-- Matches the site today: PROLAN is shown, Max Power is hidden.
insert into public.hu_products (id, status) values
  ('prolan',   'active'),
  ('maxpower', 'draft')
on conflict (id) do nothing;

-- ---------- Access (Row Level Security) ----------
-- Tradeoff, in one line: this single-owner store uses the public
-- anon key with wide-open policies — anyone who reads the site's
-- page source could read/write these tables, so never store
-- secrets or payment data here; tighten with Supabase Auth later
-- if the store grows.
alter table public.hu_orders   enable row level security;
alter table public.hu_products enable row level security;
alter table public.hu_settings enable row level security;

grant select, insert, update on public.hu_orders   to anon;
grant select, insert, update on public.hu_products to anon;
grant select, insert, update on public.hu_settings to anon;

drop policy if exists "hu_orders anon all" on public.hu_orders;
create policy "hu_orders anon all" on public.hu_orders
  for all to anon using (true) with check (true);

drop policy if exists "hu_products anon all" on public.hu_products;
create policy "hu_products anon all" on public.hu_products
  for all to anon using (true) with check (true);

drop policy if exists "hu_settings anon all" on public.hu_settings;
create policy "hu_settings anon all" on public.hu_settings
  for all to anon using (true) with check (true);
