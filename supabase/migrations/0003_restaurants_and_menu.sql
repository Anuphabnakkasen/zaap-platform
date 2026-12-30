-- ZAAP Platform Restaurants & Menu Items (Milestone 1)

create table if not exists public.restaurants (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(user_id) on delete restrict,
  zone_id uuid references public.service_zones(id) on delete set null,
  name text not null,
  slug text not null unique,
  description text not null default '',
  category text not null default 'thai',
  commission_rate numeric(5,2) not null default 15.00 check (commission_rate >= 0 and commission_rate <= 100),
  is_open boolean not null default false,
  is_verified boolean not null default false,
  rating_avg numeric(3,2) not null default 0 check (rating_avg >= 0 and rating_avg <= 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(),
  restaurant_id uuid not null references public.restaurants(id) on delete cascade,
  name text not null,
  description text not null default '',
  price numeric(10,2) not null check (price >= 0),
  image_url text,
  is_available boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_restaurants_active_zone
  on public.restaurants (is_verified, is_open, zone_id)
  where deleted_at is null;

create index if not exists idx_menu_items_restaurant_avail
  on public.menu_items (restaurant_id, is_available, sort_order);

alter table public.restaurants enable row level security;
alter table public.menu_items enable row level security;

drop policy if exists "restaurants_select_verified" on public.restaurants;
create policy "restaurants_select_verified" on public.restaurants
  for select using (is_verified = true and deleted_at is null);

drop policy if exists "restaurants_manage_owner" on public.restaurants;
create policy "restaurants_manage_owner" on public.restaurants
  for all using (auth.uid() = owner_id) with check (auth.uid() = owner_id);

drop policy if exists "menu_items_select_available" on public.menu_items;
create policy "menu_items_select_available" on public.menu_items
  for select using (
    is_available = true
    and exists (
      select 1 from public.restaurants r
      where r.id = restaurant_id and r.is_verified = true and r.deleted_at is null
    )
  );
