# Lens Order Lines — the Blueprint Model

Lenses remain **catalogue entries** (Rule 14); frames do not (see
`frame_order_lines.md`). The wizard flow for a lens line:

```
filter dropdowns → choose a catalogue lens → customize the
typeable fields → add to order
```

## Snapshot on the line

Picking a catalogue lens gives a **blueprint**. The user may then
customize the typeable (non-dropdown) fields — brand name, model
code, description, MRP, offer price. The customized values are stored
as a **`LensSnapshot` embedded on the order line**, next to the
catalogue `productId` (the blueprint link):

- The catalogue is **never written back** — no per-order products.
- Old orders stay correct even if the catalogue lens is edited or
  deleted later (the line carries its own copy).
- Dropdown-valued fields (type, material, coating, index) come from
  the Settings-managed lists and are carried into the snapshot as
  plain labels.

## Invariants (engine `OrderItemDraft.validate`)

| Line type | productId | frame snapshot | lens snapshot |
|-----------|-----------|----------------|---------------|
| frame     | null      | required       | null          |
| lens      | required  | null           | required      |

## Merge semantics

Re-adding a lens merges into the existing line **only when the
product id AND the full snapshot match** (all fields equal) —
quantities add up, the original unit price is kept. A re-pick with
different customized values (e.g. a changed offer price) creates a
**new line**. Frame lines never merge. Merge logic lives in the
repository implementations (engine fake, app in-memory, future
Supabase impl); the database unique constraint on
`(order_id, product_type, product_id)` was dropped in migration
`20261229140000` because snapshot-differentiated lines may share a
product id.

## Display

Order preview, line lists and the PDF render lens lines **from the
snapshot first**; the catalogue lookup is only a fallback for legacy
lines that predate snapshots.

## Schema

Migration `20261229140000_lens_snapshot_order_lines.sql` adds nine
nullable `lens_*` columns to `order_items`, backfills them from
`lenses`, and extends `order_items_line_shape_check` to cover both
directions (frame lines: all `lens_*` null; lens lines: all `lens_*`
not null, all `frame_*` null). Dropdown renames cascade to the
catalogue only — snapshots are historical data, like `frame_*`.
