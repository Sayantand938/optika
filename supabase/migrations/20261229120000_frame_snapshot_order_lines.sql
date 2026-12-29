-- Optika: frames leave the catalogue — order lines embed snapshots.
--
-- Frames are no longer catalogue entries (AGENTS.md Rule 14): the order
-- wizard types frame details directly and each frame line stores a
-- snapshot. This migration:
--   1. Adds nullable frame-snapshot columns to order_items and backfills
--      them from the frames table for existing frame lines. frame_notes
--      is free-text extra notes, left NULL on backfill; the client-facing
--      summary is generated at display time from the frame_* columns.
--   2. Deletes orphaned frame lines (product_id matching no frames
--      row), relaxes product_id to nullable BEFORE nulling it on frame
--      lines (otherwise the update violates the NOT NULL constraint),
--      and adds a CHECK enforcing the line-shape invariant across all
--      frame_* columns: frame lines carry a full snapshot and no
--      product id; lens lines carry a product id and no snapshot
--      columns. The unique (order_id, product_type, product_id)
--      constraint stays — it still merges lens lines; frame lines have
--      NULL product_id, which Postgres treats as distinct.
--   3. Drops the frames table (its RLS policies and grants go with it).
--   4. Seeds the new frame_size managed dropdown.
--   5. Replaces rename_dropdown_option / dropdown_option_usage without
--      frames references. Frame dropdown labels now live only in
--      order-line snapshots — a historical record: renames never rewrite
--      existing orders and snapshots never block option deletes.

alter table public.order_items
  add column frame_brand_name text,
  add column frame_model_code text,
  add column frame_size text,
  add column frame_category text,
  add column frame_gender text,
  add column frame_material text,
  add column frame_shape text,
  add column frame_color text,
  add column frame_warranty text,
  add column frame_mrp numeric(10, 2),
  add column frame_offer_price numeric(10, 2),
  add column frame_notes text;

update public.order_items oi
set
  frame_brand_name = f.brand_name,
  frame_model_code = f.model_code,
  frame_size = f.size,
  frame_category = f.frame_category,
  frame_gender = f.gender,
  frame_material = f.frame_material,
  frame_shape = f.frame_shape,
  frame_color = f.frame_color,
  frame_warranty = f.warranty,
  frame_mrp = f.mrp,
  frame_offer_price = f.offer_price
from public.frames f
where oi.product_type = 'frame' and oi.product_id = f.id;

-- Frame lines whose product_id matches no frames row have no
-- snapshot source and would fail the line-shape CHECK below;
-- remove them explicitly (they reference deleted frames).
delete from public.order_items oi
where oi.product_type = 'frame'
  and not exists (
    select 1 from public.frames f where f.id = oi.product_id
  );

-- Drop the NOT NULL before nulling product_id on frame lines;
-- otherwise the update violates the constraint and aborts.
alter table public.order_items
  alter column product_id drop not null;

update public.order_items set product_id = null where product_type = 'frame';

alter table public.order_items
  add constraint order_items_line_shape_check check (
    (product_type = 'frame' and product_id is null
       and frame_brand_name is not null
       and frame_model_code is not null
       and frame_size is not null
       and frame_category is not null
       and frame_gender is not null
       and frame_material is not null
       and frame_shape is not null
       and frame_color is not null
       and frame_warranty is not null
       and frame_mrp is not null
       and frame_offer_price is not null)
    or (product_type = 'lens' and product_id is not null
       and frame_brand_name is null
       and frame_model_code is null
       and frame_size is null
       and frame_category is null
       and frame_gender is null
       and frame_material is null
       and frame_shape is null
       and frame_color is null
       and frame_warranty is null
       and frame_mrp is null
       and frame_offer_price is null
       and frame_notes is null)
  );

drop table public.frames;

insert into public.dropdown_options (dropdown_key, label, sort_order) values
  ('frame_size', 'Small', 1),
  ('frame_size', 'Medium', 2),
  ('frame_size', 'Large', 3),
  ('frame_size', 'Oversized', 4);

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
