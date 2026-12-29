# Frame order lines (frames leave the catalogue)

Owner decision (2026-12-29): the frame catalogue is removed entirely.
Frames are bespoke per order — the client types the exact frame sold in
the order wizard — so frames are **historical order-line data**, not
catalogue rows. Lens flow is unchanged (still a catalogue picked by
id). See root `AGENTS.md` Rule 14.

## Engine

- **`FrameSnapshot`** (`engine/lib/src/models/frame_snapshot.dart`):
  brandName, modelCode, size, frameCategory, gender, frameMaterial,
  frameShape, frameColor, warranty, mrp, offerPrice, notes.
  `summary` getter joins the spec values with `' · '`; the
  client-facing summary is rendered at display time as summary plus
  notes — never stored. `validate()` requires brand + model + offer
  price.
- **`OrderItem` / `OrderItemDraft`** carry an optional `productId`
  (lens lines) and an optional `frame` snapshot (frame lines). The
  invariant — frame line = snapshot + null productId; lens line =
  productId + null frame — is enforced in `OrderItemDraft.validate()`.
- Frame lines **never merge** (each is a distinct bespoke entry); lens
  lines merge on re-add as before. The old `Frame` model,
  `FrameRepository`, and their tests are deleted.

## App (app_material)

- Wizard step 3, **Frame** and **Complete** modes: `FrameEntrySection`
  — direct-entry form (brand/model text; size, category, gender,
  material, shape, color, warranty as managed dropdowns; MRP / offer
  price; quantity) plus a plain optional **Notes** text field. The
  PDF export generates the client-facing summary from the snapshot
  fields at render time and appends the notes when present (the
  preview and line lists show brand + model).
- **Lens** mode (and the lens half of Complete): the catalogue picker
  (`ProductPickerSection`) is unchanged — filters narrow the list,
  choosing a product fills the typeable fields.
- Order list, preview, and PDF export render frame lines from the
  snapshot; no frames provider or repository remains.

## Supabase

Migration `20261229120000_frame_snapshot_order_lines.sql` (written,
**not yet applied** — owner runs the migration flow):

1. Adds 12 nullable `frame_*` columns to `order_items` and backfills
   them from `frames` for existing frame lines; `frame_notes` stays
   NULL (the summary is generated at display time).
2. Nulls `product_id` on frame lines, relaxes it to nullable, adds
   CHECK `order_items_line_shape_check` enforcing the line-shape
   invariant. The `unique (order_id, product_type, product_id)`
   constraint stays — NULL product_ids are distinct in Postgres, so
   frame lines never merge.
3. Drops the `frames` table (RLS policies and grants go with it).
4. Seeds the `frame_size` managed dropdown (Small, Medium, Large,
   Oversized).
5. Replaces `rename_dropdown_option` / `dropdown_option_usage`
   without frames references — frame dropdown labels now live only in
   historical snapshot columns, so renames never rewrite or block on
   them; `gender` still cascades to customers + consultants.
