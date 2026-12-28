# Feature: Manageable Dropdowns (Settings → Dropdowns)

Status: **Defined** — decisions confirmed with the owner (2026-12-29).

## 1. What it does

The owner manages every dropdown option list in the app from
Settings → Dropdowns: **add**, **rename**, **remove** options for all
14 dropdowns. Changes apply to both apps (web + Flutter) instantly and
persist in Supabase.

## 2. Decisions (confirmed with the owner)

- **Storage:** a Supabase `dropdown_options` table — shared by both
  lanes (web via server, Flutter direct), survives reinstalls/devices.
- **Rename cascades:** renaming an option updates every existing
  record that uses the old label (owner: "update the old values to
  new"). Executed atomically by the `rename_dropdown_option` RPC.
- **Delete is blocked while in use:** the UI shows "used by N
  records" and refuses; there is no new value to cascade to.
- **Scope:** all 14 dropdowns on day one.
- **Migration review:** the SQL file is written but NOT applied until
  the owner reviews and says go (it drops CHECK constraints on live
  tables).

## 3. The 14 dropdowns and where their values live

| Key | Label | Referencing columns (rename cascade + usage counts) |
|-----|-------|------------------------------------------------------|
| salutation | Salutation | customers.salutation, consultants.salutation |
| gender | Gender | customers.gender, consultants.gender, frames.gender |
| age_group | Age Group | customers.age_group |
| role | Role | consultants.role |
| frame_category | Frame Category | frames.frame_category |
| frame_material | Frame Material | frames.frame_material |
| frame_shape | Frame Shape | frames.frame_shape |
| frame_color | Frame Color | frames.frame_color |
| warranty | Warranty | frames.warranty |
| lens_type | Lens Type | lenses.lens_type |
| lens_material | Lens Material | lenses.lens_material |
| lens_coating | Lens Coating | lenses.lens_coating |
| order_priority | Order Priority | orders.priority |
| payment_method | Payment Method | orders.payment_method |

`orders.status` (draft/confirmed/cancelled) is workflow state, not a
managed dropdown — its CHECK constraint stays.

## 4. Architecture

- **DB:** `dropdown_options(id, dropdown_key, label, sort_order)`,
  unique(key, label), seeded with today's lists. The 14 hardcoded
  CHECK constraints are dropped — validity moves to the app layer
  against the managed list (the DB currently rejects any new label).
  RPCs: `rename_dropdown_option(key, old, new)` (atomic cascade across
  the map above) and `dropdown_option_usage(key, label)` (per-column
  counts, powers the delete block). RLS mirrors the existing open
  anon-access pattern of the other tables.
- **Engine:** enum-typed model fields (Salutation, Gender, AgeGroup,
  ConsultantRole, FrameCategory/Material/Shape/Color, WarrantyPeriod,
  LensType/Material/Coating, OrderPriority, PaymentMethod) become
  plain string labels. The wire format is unchanged — labels were
  already what was stored and sent — so existing data keeps working.
  A `DropdownCatalog` holds the 14 keys + default label lists (the
  old enum values) as the fallback when the table is unreachable or
  empty. Draft validation keeps requireNonEmpty; membership in the
  effective list is enforced at the repository/server layer where the
  list is loaded.
- **Server:** `GET/POST/PATCH/DELETE /api/v1/dropdown-options`.
  PATCH calls the rename RPC; DELETE checks usage first and returns
  409 with the count when in use.
- **Web:** Settings → Dropdowns section (14 rows with counts → detail
  with add / inline rename / delete-with-usage-count). Forms load
  options from a Zustand store with the catalog defaults as fallback.
- **Flutter:** same UI ported; forms load options via the
  direct-Supabase lane with engine catalog defaults as fallback.

## 5. Rollout

1. Migration file written, reviewed by owner, applied on go-ahead.
2. Engine → server → web → Flutter (Rule 5 order), each leg verified.
3. Until the migration is applied, both apps fall back to the default
   lists — behavior is identical to today.
