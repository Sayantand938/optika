-- Optika: appointments table + managed time-slot dropdown.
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
  ('appointment_time_slot', '09:00 AM', 1),
  ('appointment_time_slot', '10:00 AM', 2),
  ('appointment_time_slot', '11:00 AM', 3),
  ('appointment_time_slot', '12:00 PM', 4),
  ('appointment_time_slot', '01:00 PM', 5),
  ('appointment_time_slot', '02:00 PM', 6),
  ('appointment_time_slot', '03:00 PM', 7),
  ('appointment_time_slot', '04:00 PM', 8),
  ('appointment_time_slot', '05:00 PM', 9),
  ('appointment_time_slot', '06:00 PM', 10)
on conflict (dropdown_key, label) do nothing;

-- Extend the dropdown RPCs with the appointments.time_slot mapping.
create or replace function public.rename_dropdown_option(
  p_key text,
  p_old text,
  p_new text
) returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer := 0;
  v_rows integer;
begin
  if p_new is null or btrim(p_new) = '' then
    raise exception 'new label must not be empty';
  end if;
  if not exists (
    select 1 from public.dropdown_options
    where dropdown_key = p_key and label = p_old
  ) then
    raise exception 'option not found: % / %', p_key, p_old;
  end if;
  if exists (
    select 1 from public.dropdown_options
    where dropdown_key = p_key and label = p_new and label <> p_old
  ) then
    raise exception 'label already exists for this dropdown: %', p_new;
  end if;

  update public.dropdown_options
    set label = p_new
    where dropdown_key = p_key and label = p_old;

  -- Static key -> columns mapping (docs/features/dropdown_management.md).
  if p_key = 'salutation' then
    update public.customers set salutation = p_new where salutation = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
    update public.consultants set salutation = p_new where salutation = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'gender' then
    update public.customers set gender = p_new where gender = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
    update public.consultants set gender = p_new where gender = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
    update public.frames set gender = p_new where gender = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'age_group' then
    update public.customers set age_group = p_new where age_group = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'role' then
    update public.consultants set role = p_new where role = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'frame_category' then
    update public.frames set frame_category = p_new where frame_category = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'frame_material' then
    update public.frames set frame_material = p_new where frame_material = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'frame_shape' then
    update public.frames set frame_shape = p_new where frame_shape = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'frame_color' then
    update public.frames set frame_color = p_new where frame_color = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'warranty' then
    update public.frames set warranty = p_new where warranty = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_type' then
    update public.lenses set lens_type = p_new where lens_type = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_material' then
    update public.lenses set lens_material = p_new where lens_material = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_coating' then
    update public.lenses set lens_coating = p_new where lens_coating = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'order_priority' then
    update public.orders set priority = p_new where priority = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'payment_method' then
    update public.orders set payment_method = p_new where payment_method = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'appointment_time_slot' then
    update public.appointments set time_slot = p_new where time_slot = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  else
    raise exception 'unknown dropdown key: %', p_key;
  end if;

  return v_count;
end;
$$;

-- Per-column reference counts for one option, as a jsonb object like
-- {"customers.salutation": 5, "consultants.salutation": 2}. Only
-- nonzero counts are included. Powers the delete-blocked-while-in-use
-- rule in both apps.
create or replace function public.dropdown_option_usage(
  p_key text,
  p_label text
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result jsonb := '{}'::jsonb;
  v_count integer;
begin
  if p_key = 'salutation' then
    select count(*) into v_count from public.customers where salutation = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('customers.salutation', v_count); end if;
    select count(*) into v_count from public.consultants where salutation = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('consultants.salutation', v_count); end if;
  elsif p_key = 'gender' then
    select count(*) into v_count from public.customers where gender = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('customers.gender', v_count); end if;
    select count(*) into v_count from public.consultants where gender = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('consultants.gender', v_count); end if;
    select count(*) into v_count from public.frames where gender = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.gender', v_count); end if;
  elsif p_key = 'age_group' then
    select count(*) into v_count from public.customers where age_group = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('customers.age_group', v_count); end if;
  elsif p_key = 'role' then
    select count(*) into v_count from public.consultants where role = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('consultants.role', v_count); end if;
  elsif p_key = 'frame_category' then
    select count(*) into v_count from public.frames where frame_category = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.frame_category', v_count); end if;
  elsif p_key = 'frame_material' then
    select count(*) into v_count from public.frames where frame_material = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.frame_material', v_count); end if;
  elsif p_key = 'frame_shape' then
    select count(*) into v_count from public.frames where frame_shape = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.frame_shape', v_count); end if;
  elsif p_key = 'frame_color' then
    select count(*) into v_count from public.frames where frame_color = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.frame_color', v_count); end if;
  elsif p_key = 'warranty' then
    select count(*) into v_count from public.frames where warranty = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('frames.warranty', v_count); end if;
  elsif p_key = 'lens_type' then
    select count(*) into v_count from public.lenses where lens_type = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_type', v_count); end if;
  elsif p_key = 'lens_material' then
    select count(*) into v_count from public.lenses where lens_material = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_material', v_count); end if;
  elsif p_key = 'lens_coating' then
    select count(*) into v_count from public.lenses where lens_coating = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_coating', v_count); end if;
  elsif p_key = 'order_priority' then
    select count(*) into v_count from public.orders where priority = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('orders.priority', v_count); end if;
  elsif p_key = 'payment_method' then
    select count(*) into v_count from public.orders where payment_method = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('orders.payment_method', v_count); end if;
  elsif p_key = 'appointment_time_slot' then
    select count(*) into v_count from public.appointments where time_slot = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('appointments.time_slot', v_count); end if;
  else
    raise exception 'unknown dropdown key: %', p_key;
  end if;

  return v_result;
end;
$$;
