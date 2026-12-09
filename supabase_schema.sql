-- ============================================================================
-- Skema Database Supabase untuk Aplikasi Veria (Mobile & Web)
-- Jalankan script ini di Supabase Dashboard -> SQL Editor
-- ============================================================================

create table if not exists public.events (
  id text primary key,
  title text not null,
  organizer_name text not null,
  description text not null,
  thumbnail_url text not null,
  category text not null,
  event_date timestamptz not null,
  venue text not null,
  city text not null,
  is_online boolean not null default false,
  online_platform text,
  is_active boolean not null default true,
  ticket_categories jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id text primary key,
  user_uid text not null,
  event_id text not null references public.events(id) on delete cascade,
  ticket_category_id text not null,
  quantity integer not null check (quantity > 0),
  total_price integer not null check (total_price >= 0),
  payment_method text not null,
  status text not null default 'paid',
  buyer_name text not null,
  buyer_email text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.tickets (
  id text primary key,
  ticket_code text unique not null,
  order_id text not null references public.orders(id) on delete cascade,
  user_uid text not null,
  event_id text not null references public.events(id) on delete cascade,
  event_title text not null,
  event_date timestamptz not null,
  event_venue text not null,
  category_name text not null,
  buyer_name text not null,
  status text not null default 'active',
  checked_in_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.events enable row level security;
alter table public.orders enable row level security;
alter table public.tickets enable row level security;

-- Kebijakan akses publik untuk katalog event & demo end-to-end
create policy "Public read events" on public.events for select using (true);
create policy "Public write events" on public.events for all using (true) with check (true);
create policy "Public read orders" on public.orders for select using (true);
create policy "Public write orders" on public.orders for all using (true) with check (true);
create policy "Public read tickets" on public.tickets for select using (true);
create policy "Public write tickets" on public.tickets for all using (true) with check (true);
