-- Lens order-line snapshots ("blueprint" model).
--
-- Lens lines keep the catalogue product id (the blueprint link) AND
-- embed a full snapshot of the customized values, so the catalogue
-- stays clean (no per-order products) and old orders stay correct
-- even if the catalogue lens is edited later. Frame lines are
-- unchanged (snapshot only, no product id).
--
-- Merging is now app-enforced: two lens lines merge only when the
-- product id AND the full snapshot match, so the old unique
-- (order_id, product_type, product_id) constraint must go — two
-- differently-customized lines may share a product id.

alter table public.order_items
  add column lens_brand_name text,
  add column lens_model_code text,
  add column lens_type text,
  add column lens_material text,
  add column lens_coating text,
  add column lens_index text,
  add column lens_mrp numeric(10, 2),
  add column lens_offer_price numeric(10, 2),
  add column lens_description text;

-- Backfill existing lens lines from the catalogue (no-op while
-- order_items is empty; coalesce because lenses.description may be
-- null on older rows).
update public.order_items oi
set
  lens_brand_name = l.brand_name,
  lens_model_code = l.model_code,
  lens_type = l.lens_type,
  lens_material = l.lens_material,
  lens_coating = l.lens_coating,
  lens_index = l.lens_index,
  lens_mrp = l.mrp,
  lens_offer_price = l.offer_price,
  lens_description = coalesce(l.description, '')
from public.lenses l
where oi.product_type = 'lens'
  and oi.product_id = l.id;

-- Snapshot-differentiated lens lines can share a product id; merge
-- semantics are enforced by the repository implementations instead.
alter table public.order_items
  drop constraint order_items_unique_product;

-- Line-shape invariant, extended to the lens snapshot columns:
--   frame line: no product id, full frame_* snapshot, all lens_* null
--   lens line:  product id set, full lens_* snapshot, all frame_* null
alter table public.order_items
  drop constraint order_items_line_shape_check;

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
       and frame_offer_price is not null
       and lens_brand_name is null
       and lens_model_code is null
       and lens_type is null
       and lens_material is null
       and lens_coating is null
       and lens_index is null
       and lens_mrp is null
       and lens_offer_price is null
       and lens_description is null)
    or (product_type = 'lens' and product_id is not null
       and lens_brand_name is not null
       and lens_model_code is not null
       and lens_type is not null
       and lens_material is not null
       and lens_coating is not null
       and lens_index is not null
       and lens_mrp is not null
       and lens_offer_price is not null
       and lens_description is not null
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

-- No RPC changes: lens_* snapshots are historical data, like the
-- frame_* columns — dropdown renames cascade to the catalogue
-- (lenses) only, never to order-line snapshots.
