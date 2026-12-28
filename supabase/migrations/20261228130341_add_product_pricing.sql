-- Optika: add pricing to the product catalogue tables.
-- MRP must be positive; discounted price must be non-negative and
-- cannot exceed MRP. Tables are empty, so NOT NULL needs no default.
-- Description is derived in the engine (joined with middots) and is
-- deliberately NOT stored — it cannot drift from its properties.

alter table public.frames
  add column mrp numeric(10, 2) not null check (mrp > 0),
  add column discounted_price numeric(10, 2) not null
    check (discounted_price >= 0 and discounted_price <= mrp);

alter table public.lenses
  add column mrp numeric(10, 2) not null check (mrp > 0),
  add column discounted_price numeric(10, 2) not null
    check (discounted_price >= 0 and discounted_price <= mrp);
