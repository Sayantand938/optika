-- Optika: client access policies for orders — Flutter order wizard port.
--
-- The Flutter app now ports the order wizard (docs/features/order_wizard.md),
-- implementing the engine OrderRepository contract DIRECTLY against
-- Supabase (publishable key) — it never calls the server HTTP API
-- (project AGENTS.md: "Flutter uses the engine, never the server").
--
-- This reverses the deliberate decision in
-- 20261228173000_open_client_access_policies.sql ("Orders stay closed"):
-- that held while the app had no orders screens and React reached orders
-- through the server. With the wizard ported to Flutter, orders need the
-- same client access as the catalogue tables.
--
-- Security note: same posture as the catalogue tables — the publishable
-- key ships inside the app binary, so anyone who extracts it can
-- read/write orders and order_items. Matches the app's existing posture
-- (the server API is unauthenticated too). Draft-only rules (editable
-- until confirmed, confirmed orders immutable) are enforced in the
-- engine repository contract, same as the server does today.
--
-- Reversible:
--   drop policy "clients can manage orders" on public.orders;
--   drop policy "clients can manage order items" on public.order_items;
--   revoke all on public.orders from anon;
--   revoke all on public.order_items from anon;

grant select, insert, update, delete on public.orders to anon;
grant select, insert, update, delete on public.order_items to anon;

create policy "clients can manage orders" on public.orders
  for all to anon using (true) with check (true);

create policy "clients can manage order items" on public.order_items
  for all to anon using (true) with check (true);
