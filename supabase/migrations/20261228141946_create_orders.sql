-- Optika: orders table (order wizard v1 — draft orders).
-- Server accesses via service_role key (bypasses RLS). No anon policies:
-- RLS enabled with zero policies denies all client-side access by default.
-- Items (frames/lenses) arrive with a later wizard step as a separate
-- order_items table referencing catalogue products by id (Rule 14).

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers(id),
  order_date date not null,
  status text not null default 'draft'
    check (status in ('draft', 'confirmed', 'cancelled')),
  notes text,
  created_at timestamptz not null default now()
);

alter table public.orders enable row level security;
