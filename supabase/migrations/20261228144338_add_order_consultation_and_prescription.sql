-- Optika: order wizard step 2 — consultation (or walk-in) + prescription.
-- The prescription lives on the order row itself: every order gets its own
-- prescription and previous prescriptions are never reused (no history).
-- Walk-in orders keep consultant_id and consultation_date null.

alter table public.orders
  add column consultant_id uuid references public.consultants(id),
  add column consultation_date date,
  add column od_sph numeric(5, 2),
  add column od_cyl numeric(5, 2),
  add column od_axis integer,
  add column os_sph numeric(5, 2),
  add column os_cyl numeric(5, 2),
  add column os_axis integer,
  add column pd numeric(5, 2);
