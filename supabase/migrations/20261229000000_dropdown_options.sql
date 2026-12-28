-- Optika: manageable dropdowns — options table, constraint removal, RPCs.
--
-- Implements docs/features/dropdown_management.md. WRITTEN BUT NOT YET
-- APPLIED — the owner reviews this file before it runs against the
-- hosted database (it drops CHECK constraints on live tables; no data
-- is modified or deleted by the drops themselves).
--
-- What changes:
--   1. dropdown_options table: the managed option lists for all 14
--      dropdowns, seeded with today's hardcoded values so behavior is
--      identical on day one.
--   2. The 14 hardcoded CHECK constraints are DROPPED. The database
--      currently rejects any label outside the hardcoded lists, which
--      would make "add option" impossible. Validity moves to the app
--      layer (server + Flutter repository validate against the managed
--      list). orders.status keeps its CHECK — workflow state, not a
--      managed dropdown.
--   3. rename_dropdown_option(key, old, new): atomically renames the
--      option AND cascades the new label to every existing record that
--      uses the old one (owner decision: "update the old values to
--      new"). The key -> columns mapping is static (see the spec).
--   4. dropdown_option_usage(key, label): per-column reference counts,
--      powers the "delete blocked while in use" rule.
--
-- RLS mirrors the existing open anon-access pattern of the other
-- tables (20261228173000_open_client_access_policies.sql): the Flutter
-- app reads/writes with the publishable key, the server uses
-- service_role. Anyone holding the publishable key can already read
-- and write every table, so this adds no new exposure class.

create table public.dropdown_options (
  id uuid primary key default gen_random_uuid(),
  dropdown_key text not null,
  label text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  unique (dropdown_key, label)
);

alter table public.dropdown_options enable row level security;

create policy "dropdown_options open client access"
  on public.dropdown_options
  for all to anon using (true) with check (true);

-- Seed with the current hardcoded lists (engine enum labels).
insert into public.dropdown_options (dropdown_key, label, sort_order) values
  ('salutation', 'Mr.', 1),
  ('salutation', 'Ms.', 2),
  ('salutation', 'Mrs.', 3),
  ('salutation', 'Dr.', 4),
  ('gender', 'Male', 1),
  ('gender', 'Female', 2),
  ('gender', 'Other', 3),
  ('age_group', 'Child', 1),
  ('age_group', 'Teen', 2),
  ('age_group', 'Adult', 3),
  ('age_group', 'Senior', 4),
  ('role', 'Optometrist', 1),
  ('role', 'Ophthalmologist', 2),
  ('frame_category', 'Frame', 1),
  ('frame_category', 'Sunglass', 2),
  ('frame_material', 'Plastic', 1),
  ('frame_material', 'TR90', 2),
  ('frame_material', 'SHELL', 3),
  ('frame_shape', 'Square', 1),
  ('frame_shape', 'Round', 2),
  ('frame_shape', 'Hexa', 3),
  ('frame_shape', 'Cat Eye', 4),
  ('frame_color', 'Red', 1),
  ('frame_color', 'Green', 2),
  ('frame_color', 'Blue', 3),
  ('warranty', '3M', 1),
  ('warranty', '6M', 2),
  ('warranty', '1Y', 3),
  ('warranty', '1.5Y', 4),
  ('lens_type', 'Single Vision', 1),
  ('lens_type', 'Bifocal', 2),
  ('lens_type', 'Progressive', 3),
  ('lens_material', 'Blue Cut', 1),
  ('lens_material', 'Blue Cut PG', 2),
  ('lens_material', 'Hard Coat', 3),
  ('lens_material', 'Photochromatic', 4),
  ('lens_coating', 'Blue', 1),
  ('lens_coating', 'Green', 2),
  ('order_priority', 'normal', 1),
  ('order_priority', 'urgent', 2),
  ('payment_method', 'cash', 1),
  ('payment_method', 'upi', 2),
  ('payment_method', 'card', 3);

-- Drop the hardcoded value-list CHECK constraints (if they exist;
-- names are Postgres defaults from the inline check definitions).
alter table public.customers drop constraint if exists customers_salutation_check;
alter table public.customers drop constraint if exists customers_gender_check;
alter table public.customers drop constraint if exists customers_age_group_check;
alter table public.consultants drop constraint if exists consultants_salutation_check;
alter table public.consultants drop constraint if exists consultants_gender_check;
alter table public.consultants drop constraint if exists consultants_role_check;
alter table public.frames drop constraint if exists frames_frame_category_check;
alter table public.frames drop constraint if exists frames_gender_check;
alter table public.frames drop constraint if exists frames_frame_material_check;
alter table public.frames drop constraint if exists frames_frame_shape_check;
alter table public.frames drop constraint if exists frames_frame_color_check;
alter table public.frames drop constraint if exists frames_warranty_check;
alter table public.lenses drop constraint if exists lenses_lens_type_check;
alter table public.lenses drop constraint if exists lenses_lens_material_check;
alter table public.lenses drop constraint if exists lenses_lens_coating_check;
alter table public.orders drop constraint if exists orders_priority_check;
alter table public.orders drop constraint if exists orders_payment_method_check;

-- Atomically rename an option and cascade the new label to every
-- record that uses the old one. Returns the total number of cascaded
-- record updates (excluding the dropdown_options row itself).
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
  else
    raise exception 'unknown dropdown key: %', p_key;
  end if;

  return v_result;
end;
$$;
