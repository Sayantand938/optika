-- Optika seed: sample orders for development and demos.
--
-- Customers and consultants must already exist (seeded separately).
-- Uses the DEMO prefix so real order series (ABC, DEF, RAT2026, ...) and
-- their auto-increment counters are untouched.
--
-- Apply (from repo root):
--   supabase db query --remote=<project-ref> --yes \
--     "$(grep -vE '^\s*--|^\s*$' supabase/seed.sql)"
-- Remove:
--   delete from public.orders where order_prefix = 'DEMO';
--
-- Invariants respected (mirrors engine validation):
--   unique (order_prefix, order_seq); prescription ranges SPH +/-20,
--   CYL +/-10, AXIS 1-180, PD 20-80; consultation_date not in the future;
--   walk-in rows have null consultant_id/consultation_date; step-1-only
--   drafts have null prescription columns.

do $$
declare
  rajesh uuid; priya uuid; amit uuid; ananya uuid;
  arjun uuid; sunita uuid; zora uuid;
  vikram uuid; meera uuid; divya uuid; karan uuid; rohan uuid;
begin
  if exists (select 1 from public.orders where order_prefix = 'DEMO') then
    raise exception 'DEMO orders already seeded — delete them first';
  end if;

  select id into rajesh from public.customers where phone1 = '+91 98765 43210';
  select id into priya   from public.customers where phone1 = '+91 98765 11111';
  select id into amit    from public.customers where phone1 = '+91 98765 22222';
  select id into ananya  from public.customers where phone1 = '+91 98765 77777';
  select id into arjun   from public.customers where phone1 = '+91 98765 55555';
  select id into sunita  from public.customers where phone1 = '+91 98765 44444';
  select id into zora    from public.customers where phone1 = '+91 90000 11111';

  select id into vikram from public.consultants where phone1 = '+91 98765 10001';
  select id into meera  from public.consultants where phone1 = '+91 98765 20001';
  select id into divya  from public.consultants where phone1 = '+91 98765 40001';
  select id into karan  from public.consultants where phone1 = '+91 98765 30001';
  select id into rohan  from public.consultants where phone1 = '+91 98765 50001';

  insert into public.orders (
    customer_id, order_date, status, notes, created_at,
    order_prefix, order_seq,
    consultant_id, consultation_date,
    od_sph, od_cyl, od_axis, os_sph, os_cyl, os_axis, add_power
  ) values
    -- confirmed, consultation mode
    (rajesh, '2026-12-15', 'confirmed', 'Prefers morning pickup',
     '2026-12-15T04:00:00Z', 'DEMO', 1,
     vikram, '2026-12-14', -2.25, -0.75, 90, -2.00, -0.50, 85, 1.00),
    -- confirmed, walk-in
    (priya, '2026-12-16', 'confirmed', null,
     '2026-12-16T05:30:00Z', 'DEMO', 2,
     null, null, -1.50, 0.00, 180, -1.75, -0.25, 90, 1.50),
    -- confirmed, consultation mode
    (amit, '2026-12-18', 'confirmed', 'Review in 6 months',
     '2026-12-18T06:00:00Z', 'DEMO', 3,
     meera, '2026-12-18', -3.50, -1.25, 75, -3.25, -1.00, 80, 2.00),
    -- draft with consultation details saved (status stays draft, as in the app)
    (ananya, '2026-12-20', 'draft', null,
     '2026-12-20T04:45:00Z', 'DEMO', 4,
     divya, '2026-12-19', -0.75, -0.25, 10, -1.00, 0.00, 180, 1.00),
    -- draft, step 1 only (no consultation, no prescription)
    (arjun, '2026-12-21', 'draft', 'Will bring old prescription',
     '2026-12-21T07:15:00Z', 'DEMO', 5,
     null, null, null, null, null, null, null, null, null),
    -- confirmed, walk-in, hyperopia (plus powers)
    (sunita, '2026-12-22', 'confirmed', null,
     '2026-12-22T05:00:00Z', 'DEMO', 6,
     null, null, 1.25, 0.50, 95, 1.50, 0.75, 85, 2.00),
    -- cancelled, consultation mode
    (zora, '2026-12-23', 'cancelled', 'Cancelled — customer moved cities',
     '2026-12-23T06:30:00Z', 'DEMO', 7,
     karan, '2026-12-22', -4.00, -1.50, 100, -4.25, -1.75, 95, 1.50),
    -- draft, step 1 only
    (rajesh, '2026-12-24', 'draft', 'Wants a backup pair',
     '2026-12-24T04:20:00Z', 'DEMO', 8,
     null, null, null, null, null, null, null, null, null),
    -- confirmed, consultation mode
    (priya, '2026-12-26', 'confirmed', null,
     '2026-12-26T05:45:00Z', 'DEMO', 9,
     rohan, '2026-12-24', -2.50, -0.50, 85, -2.25, -0.75, 90, 1.25),
    -- draft with walk-in prescription saved
    (amit, '2026-12-27', 'draft', null,
     '2026-12-27T07:00:00Z', 'DEMO', 10,
     null, null, -1.00, 0.00, 180, -1.25, -0.25, 90, 1.00);
end $$;
