-- Optika: order wizard v5 — priority, item lines, billing.
--
-- orders gains: priority (normal/urgent label, step 1), discount +
-- advance + payment_method (step 4 billing). The order total and balance
-- due are DERIVED (sum of line totals, total - discount - advance) and
-- never stored.
--
-- order_items holds the step-3 lines: each references ONE catalogue
-- product (frame or lens) by id plus a quantity. Per AGENTS.md Rule 14
-- the quantity lives on the line, never on the product, and no stock is
-- checked or decremented. unit_price is a snapshot of the product's
-- offer price at first add, so later catalogue price changes never alter
-- existing orders. Re-adding the same product merges into one line
-- (enforced by the unique constraint + server logic).
--
-- product_id has no foreign key: it polymorphically references frames or
-- lenses; the server validates existence when a line is added.
--
-- RLS stays enabled with zero anon policies: orders remain closed to the
-- publishable key (the Flutter app has no orders screens yet); the
-- server keeps accessing via the service_role key.

alter table public.orders
  add column priority text not null default 'normal'
    check (priority in ('normal', 'urgent')),
  add column discount numeric(12, 2) not null default 0
    check (discount >= 0),
  add column advance numeric(12, 2) not null default 0
    check (advance >= 0),
  add column payment_method text
    check (payment_method in ('cash', 'upi', 'card'));

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_type text not null check (product_type in ('frame', 'lens')),
  product_id uuid not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12, 2) not null check (unit_price >= 0),
  created_at timestamptz not null default now(),
  constraint order_items_unique_product
    unique (order_id, product_type, product_id)
);

alter table public.order_items enable row level security;
