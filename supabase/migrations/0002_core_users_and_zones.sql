-- ZAAP Platform Core Users, RBAC, Service Zones & Audit Logs (Milestone 1)

create table if not exists public.roles (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.permissions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  description text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text unique,
  avatar_url text,
  status text not null default 'active' check (status in ('active', 'suspended', 'deleted')),
  pdpa_accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.user_roles (
  user_id uuid not null references public.profiles(user_id) on delete cascade,
  role_id uuid not null references public.roles(id) on delete restrict,
  assigned_by uuid references public.profiles(user_id),
  created_at timestamptz not null default now(),
  primary key (user_id, role_id)
);

create table if not exists public.service_zones (
  id uuid primary key default gen_random_uuid(),
  province text not null,
  district text not null,
  subdistrict text,
  base_delivery_fee numeric(10,2) not null default 0 check (base_delivery_fee >= 0),
  per_km_fee numeric(10,2) not null default 0 check (per_km_fee >= 0),
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(user_id),
  actor_role text not null,
  action text not null,
  entity_type text not null,
  entity_id text not null,
  old_data jsonb,
  new_data jsonb,
  ip_address inet,
  created_at timestamptz not null default now()
);

create index if not exists idx_service_zones_active_area
  on public.service_zones (is_active, province, district);

create index if not exists idx_audit_logs_entity_time
  on public.audit_logs (entity_type, entity_id, created_at desc);

-- Seed default roles (idempotent)
insert into public.roles (code, name) values
  ('customer', 'Customer'),
  ('merchant_owner', 'Merchant Owner'),
  ('merchant_staff', 'Merchant Staff'),
  ('rider', 'Rider'),
  ('admin_ops', 'Admin Operations'),
  ('admin_finance', 'Admin Finance'),
  ('super_admin', 'Super Admin')
on conflict (code) do nothing;

-- Enable Row Level Security
alter table public.roles enable row level security;
alter table public.permissions enable row level security;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.service_zones enable row level security;
alter table public.audit_logs enable row level security;

-- Basic RLS policies
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = user_id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = user_id);

drop policy if exists "service_zones_select_active" on public.service_zones;
create policy "service_zones_select_active" on public.service_zones
  for select using (is_active = true);
