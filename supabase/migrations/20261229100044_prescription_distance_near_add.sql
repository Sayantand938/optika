-- Optika: prescription v3 — per-eye distance SPH/CYL/AXIS + one shared
-- add (near addition). The near SPH per eye is derived (distance SPH +
-- add) and never stored. The old pd (pupillary distance) column is
-- dropped; existing prescription rows get add_power = 0 (near equals
-- distance until a real add is recorded).

alter table public.orders
  drop column if exists pd,
  add column if not exists add_power numeric(5, 2);

update public.orders
set add_power = 0
where od_sph is not null and add_power is null;
