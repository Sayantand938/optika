-- Order status lifecycle (docs/features/order_wizard.md section 15):
-- 'confirmed' is renamed 'placed', and 'ready' / 'delivered' join the
-- workflow. The app does not write orders to Supabase yet (in-memory
-- repository); apply this when order persistence lands.

begin;

update public.orders set status = 'placed' where status = 'confirmed';

alter table public.orders drop constraint orders_status_check;
alter table public.orders add constraint orders_status_check
  check (status in ('draft', 'placed', 'ready', 'delivered', 'cancelled'));

commit;
