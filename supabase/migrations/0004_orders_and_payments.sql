-- 0004: Orders, Order Items, Payments, Payment Events (Idempotency + RLS)
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  merchant_id uuid not null,
  status text not null default 'pending_payment'
    check (status in ('pending_payment', 'paid', 'preparing', 'delivering', 'completed', 'cancelled', 'failed')),
  currency text not null default 'THB',
  subtotal_satang bigint not null check (subtotal_satang >= 0),
  delivery_fee_satang bigint not null default 0 check (delivery_fee_satang >= 0),
  total_satang bigint not null check (total_satang >= 0),
  idempotency_key text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (customer_id, idempotency_key)
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  item_name text not null,
  unit_price_satang bigint not null check (unit_price_satang >= 0),
  quantity integer not null check (quantity > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  provider text not null,
  provider_intent_id text,
  amount_satang bigint not null check (amount_satang >= 0),
  status text not null default 'initiated'
    check (status in ('initiated', 'requires_action', 'succeeded', 'failed', 'refunded')),
  idempotency_key text not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.payment_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  event_id text not null unique,
  payment_id uuid references public.payments(id) on delete set null,
  payload jsonb not null default '{}'::jsonb,
  processed_at timestamptz not null default now()
);

create index if not exists idx_orders_customer_created on public.orders(customer_id, created_at desc);
create index if not exists idx_payments_order on public.payments(order_id);

alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.payments enable row level security;
alter table public.payment_events enable row level security;

-- ลูกค้าอ่านและสร้างออเดอร์ของตัวเองได้ (ห้ามแก้สถานะจ่ายเงินตรงจาก client)
drop policy if exists "orders_select_own" on public.orders;
create policy "orders_select_own" on public.orders
  for select using (auth.uid() = customer_id);

drop policy if exists "orders_insert_own" on public.orders;
create policy "orders_insert_own" on public.orders
  for insert with check (auth.uid() = customer_id);

drop policy if exists "order_items_select_own" on public.order_items;
create policy "order_items_select_own" on public.order_items
  for select using (
    exists (
      select 1 from public.orders o
      where o.id = order_items.order_id and o.customer_id = auth.uid()
    )
  );

drop policy if exists "payments_select_own" on public.payments;
create policy "payments_select_own" on public.payments
  for select using (
    exists (
      select 1 from public.orders o
      where o.id = payments.order_id and o.customer_id = auth.uid()
    )
  );

-- payment_events ไม่เปิด policy ให้ authenticated/anon (ให้ service_role / edge function จัดการ)
