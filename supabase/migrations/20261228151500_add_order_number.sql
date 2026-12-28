-- Optika: client-facing order ID (PREFIX-SEQ) on orders.
-- The prefix is free text of any length, user-editable (default ABC).
-- The seq is per-prefix: auto = max existing + 1, or 1 for a brand-new
-- prefix; manually editable; unique together with the prefix.

alter table public.orders
  add column order_prefix text,
  add column order_seq integer;

-- Backfill existing rows in creation order (sequences start at 1).
with numbered as (
  select id, row_number() over (order by created_at, id) as rn
  from public.orders
)
update public.orders o
set order_prefix = 'ABC', order_seq = numbered.rn
from numbered
where o.id = numbered.id;

alter table public.orders
  alter column order_prefix set not null,
  alter column order_seq set not null;

alter table public.orders
  add constraint orders_prefix_seq_key unique (order_prefix, order_seq);
