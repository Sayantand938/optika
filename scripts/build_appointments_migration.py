#!/usr/bin/env python3
"""Builds supabase/migrations/20261229010000_create_appointments.sql.

Splices the appointment_time_slot branch into the EXACT function bodies
of the already-applied dropdown migration (20261229000000) so the
create-or-replace statements on prod preserve every existing branch.
"""
import re

SRC = 'supabase/migrations/20261229000000_dropdown_options.sql'
OUT = 'supabase/migrations/20261229010000_create_appointments.sql'

src = open(SRC).read()

# Extract the two create-or-replace function blocks verbatim.
blocks = re.findall(
    r'create or replace function public\.\w+\(.*?\n\$\$;\n',
    src,
    flags=re.S,
)
assert len(blocks) == 2, f'expected 2 function blocks, got {len(blocks)}'
rename_fn, usage_fn = blocks
assert 'rename_dropdown_option' in rename_fn
assert 'dropdown_option_usage' in usage_fn

RENAME_BRANCH = """  elsif p_key = 'appointment_time_slot' then
    update public.appointments set time_slot = p_new where time_slot = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
"""
USAGE_BRANCH = """  elsif p_key = 'appointment_time_slot' then
    select count(*) into v_count from public.appointments where time_slot = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('appointments.time_slot', v_count); end if;
"""

ELSE_MARKER = "  else\n    raise exception 'unknown dropdown key: %', p_key;\n"

assert ELSE_MARKER in rename_fn
assert ELSE_MARKER in usage_fn
rename_fn = rename_fn.replace(ELSE_MARKER, RENAME_BRANCH + ELSE_MARKER)
usage_fn = usage_fn.replace(ELSE_MARKER, USAGE_BRANCH + ELSE_MARKER)

SLOTS = [
    '09:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '01:00 PM',
    '02:00 PM', '03:00 PM', '04:00 PM', '05:00 PM', '06:00 PM',
]
seed_rows = ',\n'.join(
    f"  ('appointment_time_slot', '{label}', {i + 1})"
    for i, label in enumerate(SLOTS)
)

header = """-- Optika: appointments table + managed time-slot dropdown.
--
-- Implements docs/features/appointments.md (Flutter lane — the app
-- implements the engine AppointmentRepository contract directly
-- against Supabase with the publishable key; it never calls the
-- server HTTP API, project AGENTS.md).
--
-- What changes:
--   1. public.appointments: customer + consultant (by id), date,
--      time slot label, workflow status (CHECK-constrained like
--      orders.status — NOT a managed dropdown), notes.
--   2. RLS + anon policy mirroring the orders app-access migration
--      (20261228221500_orders_app_access_policies.sql): same posture
--      as every other table — the publishable key ships in the app
--      binary, so this adds no new exposure class.
--   3. Seeds the 15th managed dropdown (appointment_time_slot) with
--      the engine catalog defaults so Settings -> Dropdowns can edit
--      slots from day one.
--   4. Replaces rename_dropdown_option / dropdown_option_usage with
--      the same bodies plus the appointments.time_slot mapping, so
--      slot renames cascade to appointments and delete-blocked usage
--      counts cover them. Every pre-existing branch is preserved
--      verbatim from 20261229000000_dropdown_options.sql.
--
-- Additive only — no existing data is modified or deleted.
-- Reversible:
--   drop policy "clients can manage appointments" on public.appointments;
--   drop table public.appointments;
--   delete from public.dropdown_options where dropdown_key = 'appointment_time_slot';
--   (re-run 20261229000000_dropdown_options.sql's two function
--    bodies to restore the RPCs without the appointments branch)

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers(id),
  consultant_id uuid not null references public.consultants(id),
  appointment_date date not null,
  time_slot text not null,
  status text not null default 'scheduled'
    check (status in ('scheduled', 'cancelled', 'completed')),
  notes text,
  created_at timestamptz not null default now()
);

alter table public.appointments enable row level security;

grant select, insert, update, delete on public.appointments to anon;

create policy "clients can manage appointments" on public.appointments
  for all to anon using (true) with check (true);

-- Seed the managed time-slot options (engine DropdownCatalog defaults).
insert into public.dropdown_options (dropdown_key, label, sort_order) values
""" + seed_rows + """
on conflict (dropdown_key, label) do nothing;

-- Extend the dropdown RPCs with the appointments.time_slot mapping.
"""

out = header + rename_fn + """
-- Per-column reference counts for one option, as a jsonb object like
-- {"customers.salutation": 5, "consultants.salutation": 2}. Only
-- nonzero counts are included. Powers the delete-blocked-while-in-use
-- rule in both apps.
""" + usage_fn
open(OUT, 'w').write(out)
print(f'wrote {OUT} ({len(out.splitlines())} lines)')
