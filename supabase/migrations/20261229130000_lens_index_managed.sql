-- Optika: refractive index becomes a managed dropdown (17th key).
--
-- Lens index was a hardcoded numeric column with a fixed option list in
-- the add-lens form. It is now a plain text label managed in Settings
-- like every other categorical field:
--   1. Drops the numeric CHECK and casts lenses.lens_index to text
--      (numeric(4,2) preserves scale, so 1.50 casts to '1.50').
--   2. Seeds the lens_index options (1.56, 1.61, 1.67, 1.74).
--   3. Replaces rename_dropdown_option / dropdown_option_usage with
--      versions that also cascade lens_index renames to lenses and
--      count usage for delete-blocking (supersedes the definitions
--      from 20261229120000_frame_snapshot_order_lines.sql).

alter table public.lenses
  drop constraint if exists lenses_lens_index_check;

alter table public.lenses
  alter column lens_index type text using lens_index::text;

insert into public.dropdown_options (dropdown_key, label, sort_order) values
  ('lens_index', '1.56', 1),
  ('lens_index', '1.61', 2),
  ('lens_index', '1.67', 3),
  ('lens_index', '1.74', 4);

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
  elsif p_key = 'age_group' then
    update public.customers set age_group = p_new where age_group = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'role' then
    update public.consultants set role = p_new where role = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key in ('frame_size', 'frame_category', 'frame_material',
      'frame_shape', 'frame_color', 'warranty') then
    -- Frame labels live in order-line snapshots (historical record):
    -- renames update the option list only, never existing orders.
    null;
  elsif p_key = 'lens_type' then
    update public.lenses set lens_type = p_new where lens_type = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_material' then
    update public.lenses set lens_material = p_new where lens_material = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_coating' then
    update public.lenses set lens_coating = p_new where lens_coating = p_old;
    get diagnostics v_rows = row_count; v_count := v_count + v_rows;
  elsif p_key = 'lens_index' then
    update public.lenses set lens_index = p_new where lens_index = p_old;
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
  elsif p_key = 'age_group' then
    select count(*) into v_count from public.customers where age_group = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('customers.age_group', v_count); end if;
  elsif p_key = 'role' then
    select count(*) into v_count from public.consultants where role = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('consultants.role', v_count); end if;
  elsif p_key in ('frame_size', 'frame_category', 'frame_material',
      'frame_shape', 'frame_color', 'warranty') then
    -- Order-line snapshots are historical: they never block deletes.
    null;
  elsif p_key = 'lens_type' then
    select count(*) into v_count from public.lenses where lens_type = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_type', v_count); end if;
  elsif p_key = 'lens_material' then
    select count(*) into v_count from public.lenses where lens_material = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_material', v_count); end if;
  elsif p_key = 'lens_coating' then
    select count(*) into v_count from public.lenses where lens_coating = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_coating', v_count); end if;
  elsif p_key = 'lens_index' then
    select count(*) into v_count from public.lenses where lens_index = p_label;
    if v_count > 0 then v_result := v_result || jsonb_build_object('lenses.lens_index', v_count); end if;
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
