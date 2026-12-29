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
  `summary` getter joins the spec values with spaces — the fallback
  rendering when no description was stored. `notes` stores the
  wizard's free-form **Description** (see App section). `validate()`
  requires brand + model + offer price.
- **`OrderItem` / `OrderItemDraft`** carry an optional `productId`
  (lens lines) and an optional `frame` snapshot (frame lines). The
  invariant — frame line = snapshot + null productId; lens line =
  productId + null frame — is enforced in `OrderItemDraft.validate()`.
- Frame lines **never merge** (each is a distinct bespoke entry); lens
  lines merge on re-add as before. The old `Frame` model,
  `FrameRepository`, and their tests are deleted.

## App (app_material)

- Wizard step 3, **Frame** and **Complete** modes: `FrameEntrySection`
  — direct-entry form with **Category at the top** (owner request),
  then brand/model text, the remaining managed dropdowns (gender,
  material, size, shape, color, warranty), the **Description** box
  (right after Warranty, before the prices — owner request), then
  MRP / offer price — no quantity input: lines are added at quantity
  1 and the quantity is managed with the +/- steppers on the order
  line (owner request). The **Description** field auto-fills with the
  typed/selected values (space-separated — owner request) as the
  user fills the form, in the form's serial order (category, brand,
  model, gender, material, size, shape, color, warranty — owner
  request); it is free-form — once edited manually,
  auto-fill stops and the user's text wins, and it can be cleared
  (owner decision 2026-12-29). The description is stored in the
  snapshot's `notes` column (no schema change). The PDF export renders
  the stored description as-is, falling back to the derived
  `summary` when it is empty (the preview and line lists show
  brand + model). The order preview also renders a **Prescription
  card** (`PrescriptionCard`) whenever the order carries one —
  owner-reported gap: the prescription was always saved (and in the
  PDF) but the preview never displayed it, so drafts looked like
  only step 1 was saved.
- **Lens** mode (and the lens half of Complete): the catalogue picker
  (`ProductPickerSection`) — filters narrow the list, choosing a
  product fills the typeable fields. Picking a product leaves the
  filters untouched (owner-reported bug fix: rewriting them to the
  picked product's values collapsed the Product list to that one
  lens, and 'Clear all filters' then wiped the selection).
- **Complete** mode stacks both sections under a single **Add
  Complete Eyewear** button (owner request) instead of per-section
  Add buttons: it adds the frame line and the lens line together —
  nothing is added when no lens is chosen yet, and an invalid frame
  form blocks the lens line too (Complete = both halves, never one
  alone). Frame/Lens modes keep their own Add buttons.
- Order list, preview, and PDF export render frame lines from the
  snapshot; no frames provider or repository remains.

## Supabase

Migration `20261229120000_frame_snapshot_order_lines.sql` (applied —
the DB was fully reset and all migrations replayed on 2026-12-29):

1. Adds 12 nullable `frame_*` columns to `order_items` and backfills
   them from `frames` for existing frame lines; `frame_notes` stores
   the wizard's free-form description (auto-filled summary text,
   user-editable).
2. Nulls `product_id` on frame lines, relaxes it to nullable, adds
   CHECK `order_items_line_shape_check` enforcing the line-shape
   invariant. The old `unique (order_id, product_type, product_id)`
   constraint was later dropped (migration 20261229140000) — merge
   semantics are app-enforced.
3. Drops the `frames` table (RLS policies and grants go with it).
4. Seeds the `frame_size` managed dropdown (Small, Medium, Large,
   Oversized).
5. Replaces `rename_dropdown_option` / `dropdown_option_usage`
   without frames references — frame dropdown labels now live only in
   historical snapshot columns, so renames never rewrite or block on
   them; `gender` still cascades to customers + consultants.
