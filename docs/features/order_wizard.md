# Feature Spec: Order Wizard (v2 — Steps 1–2)

Status: **Defined** — decisions confirmed with the owner (2026-12-28).

## 1. What it does

Staff create a customer order through a **wizard** (multi-step form) on the
Orders page.

- **Step 1 — Customer & order date** (v1): pressing **Next** persists a
  **draft order** via `POST /api/v1/orders` and advances to step 2.
- **Step 2 — Consultation & prescription** (v2): two modes.
  - **Consultation mode** (default): choose the consultant, the consultation
    date, and enter the prescription.
  - **Walk-in mode**: skips consultant + consultation date (stored as null);
    only the prescription is entered.
  - Pressing **Next** updates the draft via `PATCH /api/v1/orders/<id>`.

The wizard shell is designed so further steps (items, review & confirm) can be
added later **without rework** — steps are data, not hardcoded pages.

## 2. Confirmed decisions

| Decision | Choice |
|----------|--------|
| Steps in v2 | Step 1 (customer + order date), step 2 (consultation & prescription, two modes); shell extensible |
| Persistence | Draft created on step 1 Next; step 2 updates the same draft |
| Walk-in meaning | Skips consultant + consultation date; prescription still entered (Reading A, confirmed) |
| Prescription ownership | Every order gets its own prescription; **no prescription history** — never reused from previous orders |
| Prescription fields | OD/OS each with distance SPH, CYL, AXIS + one shared add; near SPH derived (distance SPH + add), never stored (v3) |
| Prescription storage | Columns on the `orders` row itself (own per order, atomic update, no history table) |
| Prescription display | Order preview shows a `PrescriptionCard` (OD/OS SPH·CYL·AXIS + derived near + add) when present; the PDF renders it too |
| Order ID | Client-facing `PREFIX-SEQ` (e.g. `ABC-6`); prefix free text of any length, user-editable, default `ABC`; seq auto = max existing for that prefix + 1, or **1** for a brand-new prefix; seq manually editable; duplicates rejected |
| Customer picker | Searchable combobox (name/phone); no match → "create new customer" opens the customer form; on save, returns to step 1 with the customer pre-selected |
| Customer data | Full customer CRUD wired to the real API (Customers page shows DB data) |
| Customer/consultant pickers | Real API; mock customers + consultants seeded into the DB |
| React first | React is the reference design; Flutter port follows after review (Rule 5) |

## 3. Domain model

### Order (v2 fields in bold)

| Field | Type | Notes |
|-------|------|-------|
| `id` | uuid | assigned by persistence on create |
| `customerId` | uuid | FK → `customers.id`, required |
| `orderDate` | date | required; **must not be in the future** (proposed rule) |
| `status` | enum | `draft` (default on create), `placed`, `ready`, `delivered`, `cancelled` — see section 15 |
| `notes` | string? | optional free text |
| `consultantId` | uuid? | FK → `consultants.id`; null in walk-in mode (v2) |
| `consultationDate` | date? | null in walk-in mode; not in the future (v2, proposed) |
| `prescription` | object? | own per order, never reused (v3) — see below |
| `orderPrefix` | text | user-editable, any length, default `ABC` (v3) |
| `orderSeq` | int | per-prefix sequence; auto = max+1 or 1 for a new prefix; unique with prefix (v3) |
| `createdAt` | timestamptz | set by persistence |

The client-facing order ID is `orderPrefix-orderSeq` (e.g. `ABC-6`), stored
as two columns with a `unique(order_prefix, order_seq)` constraint.

### Prescription (v3)

Owned by the order — stored as columns on the `orders` row
(`od_sph, od_cyl, od_axis, os_sph, os_cyl, os_axis, add_power`). **No
prescription history**: a new order never copies or references a previous
prescription. v3 replaced `pd` with `add_power`: each eye keeps a distance
row (SPH, CYL, AXIS) and the near SPH per eye is **derived** — distance SPH
+ add — never stored (`Prescription.odNearSph` / `osNearSph`).

| Field | Type | Proposed sanity range |
|-------|------|----------------------|
| `odSph` / `osSph` | numeric | −20.00 … +20.00 (0.25 steps) |
| `odCyl` / `osCyl` | numeric | −10.00 … +10.00 (0.25 steps) |
| `odAxis` / `osAxis` | int | 1 … 180 |
| `add` | numeric | 0 … +6 diopters — shared near addition (v3) |
| `odNearSph` / `osNearSph` | derived | distance SPH + add — never stored (v3) |

Items (frames/lenses) are **out of scope for v2** — added with a later wizard
step. Per Rule 14, items will reference catalogue products by id only; no
stock/quantity fields ever live on products.

### Validation rules (engine)

`OrderDraft.validate()` (step 1):
1. `customerId` must be non-empty.
2. `orderDate` is required and must not be after today.

`OrderDetailsDraft.validate()` (step 2):
1. Prescription is required in **both** modes and validated (ranges above).
2. Consultation mode: `consultantId` required, `consultationDate` required
   and not after today.
3. Walk-in mode: `consultantId` and `consultationDate` are null.
4. Throws `ValidationException` with a human-readable message (Rule 6).

## 4. API contract (server, `/api/v1`)

| Endpoint | Purpose |
|----------|---------|
| `GET /api/v1/orders` | list orders (newest first) |
| `GET /api/v1/orders/<id>` | single order, 404 if missing |
| `POST /api/v1/orders` | create draft order; body `{customerId, orderDate, orderPrefix?, orderSeq?, notes?}`; `orderSeq` null/absent → auto-assigned; duplicate ID → 400; always creates with `status: "draft"` |
| `GET /api/v1/orders/next-seq?prefix=ABC` | next sequence number for the prefix (max+1, or 1) — used to prefill the step-1 order ID field |
| `PATCH /api/v1/orders/<id>` | step 2 update; body `{walkIn, consultantId?, consultationDate?, prescription: {odSph, odCyl, odAxis, osSph, osCyl, osAxis, add}}`; 404 if missing |

Success envelope `{"data": ...}`; errors `{"error": {code, message}}` with
400 for `ValidationException`, 404 for `NotFoundException` (Rules 6–7).

## 5. Wizard UX (React reference design)

- **Stepper shell**: steps rendered from a list —
  `Customer & Date → Consultation & Prescription → Review (soon)`.
- **Step 1 form**: customer **combobox** (type-to-filter by name/phone from
  `GET /api/v1/customers`; no match → "create new customer" opens the
  customer form prefilled with the search text; on save, returns to step 1
  with the customer pre-selected), order date `<input type="date">`
  defaulting to today with `max` = today, **order ID** (prefix input +
  auto-filled editable sequence number with live `PREFIX-SEQ` preview;
  changing the prefix re-fetches `next-seq`), optional notes full-width.
  Next creates the draft and advances to step 2.
- **Step 2 form**: walk-in toggle; in consultation mode a consultant
  `<select>` (from `GET /api/v1/consultants`) + consultation date input; in
  both modes the prescription grid (v3: per-eye distance SPH/CYL/AXIS number
  inputs with 0.25/1 steps, a read-only near SPH auto-calculated as distance
  SPH + add, and one shared add input). Next PATCHes the draft and shows the
  saved summary.
- Sidebar **Orders** item opens the wizard (replaces the current ComingSoon).

## 6. Edge cases

- No customers/consultants in DB → picker shows an empty state with a hint.
- Duplicate submit (double-click Next) → button disabled while the request
  is in flight.
- Server error / network failure → error message from the envelope shown,
  wizard state preserved so the user can retry.
- Order/consultation date in the future → rejected client-side and server-side.
- Walk-in toggle mid-form → consultant/date fields hidden and cleared.
- Page reload mid-wizard → in-memory wizard state is lost (draft row
  remains in the DB); resuming drafts is out of scope for v2.

## 7. Out of scope (v2)

- Wizard steps 3+ (items, review & confirm)
- Order list/history page, resuming drafts, status transitions beyond create
- Flutter port (follows after React design review — Rule 5)
- Payment, pricing totals

---

## 8. v3 addendum (order ID, combobox, customer CRUD)

- **Client-facing order ID** `PREFIX-SEQ` (e.g. `ABC-12`): prefix is free
  text of any length (default `ABC`), seq is per-prefix — auto = max+1 or 1
  for a new prefix, manually editable; unique(prefix, seq) in the DB.
  Manual seq advances the counter (manual ABC-9 → next auto ABC-10).
  Exposed as `orderPrefix`/`orderSeq`/`orderNumber` on the order API and
  `GET /api/v1/orders/next-seq?prefix=` for the auto-fill.
- **Step 1 layout**: combobox full-width; row of Order Date | Order ID
  (prefix input + editable auto-filled seq + live `PREFIX-SEQ` preview);
  notes full-width below. The seq auto-fill never clobbers a manually
  edited number (a blur-triggered fetch can resolve after the user typed).
- **Customer combobox**: type-to-filter by name/phone, keyboard navigation,
  and a "Create new customer" row when nothing matches → opens the customer
  form (first name prefilled with the search text) → on save returns to
  step 1 with the new customer already selected.
- **Customer CRUD rewired to the real API** (mock store retired):
  `GET/POST/PUT/DELETE /api/v1/customers` via an async Zustand store.
- **Error handling hardening (Rule 6)**: postgrest-dart sometimes surfaces
  the raw error body with the HTTP status in `code` — the server now
  normalizes (`postgrest_errors.dart`) so clients never see raw database
  internals; FK-referenced deletes return a friendly message
  ("Cannot delete this customer — existing orders reference them").
- **Stepper**: "(soon)" only labels genuinely unimplemented steps
  (Review), not every inactive step.

---

## 9. v4 addendum (order list + draft deletion)

- The **Orders tab is now a list page**: all orders (newest first) with
  order number, customer, order date, status; a "New Order" button opens
  the wizard; a back button in the wizard returns to the list.
- **Drafts only may be deleted** (user decision): the rule lives in the
  engine (`ensureOrderDeletable`) and is enforced by every repository
  implementation; confirmed/cancelled orders are permanent records and
  expose no delete action in the UI. Server: `DELETE /api/v1/orders/<id>`
  → 200 `{"data": {"deleted": id}}`, 400 VALIDATION_ERROR for non-drafts,
  404 NOT_FOUND for unknown ids.
- React state: `useOrderListStore` (separate from the wizard store, which
  is near the 300-line limit); customer names are joined client-side from
  `useCustomerStore`.

---

## 10. v5 addendum (priority, items, billing, summary & confirm)

Decisions confirmed with the owner (2026-12-28). Flutter port intentionally
deferred — the app has no order-domain code yet, so engine contract changes
do not break it.

- **Order priority** (step 1): `normal` (default) or `urgent` — a plain
  label on the order, no pricing or workflow effect. Stored as a column on
  `orders`; chosen in step 1, shown in the step-5 summary.
- **Step 3 — products as line items**: an order carries any number of
  lines; each line references **one** catalogue product (`frame` or `lens`)
  by id plus a **quantity** (≥ 1, "multiple copies of the same item").
  A full-eyewear order = one frame line + one lens line; lens-only and
  frame-only orders are just fewer lines. Quantity lives on the order
  line, never on the product (Rule 14: no stock checks, no decrements —
  products keep infinite availability). Re-adding the same product to the
  same order merges into one line (quantities add up; the original unit
  price is kept). The **unit price is snapshotted server-side** from the
  product's current `offerPrice` when the line is first added, so later
  catalogue price changes never alter existing orders.
- **Step 4 — billing**: total is **auto-computed** server-side as the sum
  of line totals (never client-typed); editable `discount`, `advance`
  (amount paid now) and `paymentMethod` (`cash` / `upi` / `card`);
  balance due = total − discount − advance, derived, never stored.
  Engine validation: amounts ≥ 0, discount ≤ total, advance ≤ total −
  discount.
- **Step 5 — summary & confirm**: read-only summary of the whole order
  (customer, consultation/prescription, items, billing) with a
  **Confirm order** button that transitions `draft` → `confirmed`.
  Confirmed orders are permanent (the existing draft-only delete rule
  applies). While an order is a draft, every step remains editable;
  **once confirmed, all mutations are rejected** (new engine rule
  `ensureOrderEditable`, applied to step-2 PATCH, items, and billing;
  `ensureOrderConfirmable` allows only draft → confirmed).
- **API additions** (all under `/api/v1`, detail shape = order fields +
  `items[]` + `totalAmount` + `balanceDue`; every single-order response
  uses it — additive, same version):
  - `POST /api/v1/orders` body gains `priority?` (`normal` default)
  - `POST /api/v1/orders/<id>/items` `{productType, productId, quantity}`
    → 201 detail; unknown product → 404; merges duplicate lines
  - `PATCH /api/v1/orders/<id>/items/<itemId>` `{quantity}` → detail
  - `DELETE /api/v1/orders/<id>/items/<itemId>` → detail
  - `PATCH /api/v1/orders/<id>/billing` `{discount, advance, paymentMethod}`
    → detail
  - `POST /api/v1/orders/<id>/confirm` → detail (status `confirmed`)
- **Schema** (migration `20261229000000_order_items_priority_billing.sql`):
  `orders` gains `priority` (default `normal`), `discount`, `advance`
  (defaults 0), `payment_method` (nullable); new `order_items` table
  (`order_id` FK cascade, `product_type` check frame/lens, `product_id`,
  `quantity` > 0, `unit_price` snapshot, `unique(order_id, product_type,
  product_id)`). RLS enabled with no anon policies — orders stay closed
  to the publishable key; the server keeps using service_role.
- **React state**: the wizard store is split per step (Rule 3 — the old
  single store was at 290/300 lines): shell + step 1 in `useOrderStore`,
  plus `useOrderConsultationStore`, `useOrderItemsStore`,
  `useOrderBillingStore`. Step navigation stays forward-only; back-editing
  persisted steps is future work.
- **Out of scope (v5)**: Flutter port, orders-list priority chip,
  back-navigation editing, payment records beyond the single
  advance/method pair.

---

## 11. v6 addendum (faceted product filters, step 3)

Decision confirmed with the owner (2026-12-28): filtering lives in the
step-3 product pickers only — the step-2 prescription form (numeric
SPH/CYL/AXIS/add) is unchanged. React-only change: the catalogue lists are
already fully loaded client-side, so no engine/server/DB changes.

- **Filter dropdowns**: every dropdown field of the product forms becomes
  a filter in the picker — frames: Category, Gender, Material, Shape,
  Color, Warranty; lenses: Type, Material, Coating, Index. The existing
  brand/model text search stays and combines with the filters (AND).
- **Cascading suggestions**: each dropdown only offers the distinct values
  still possible among products matching all *other* active filters, so
  the list narrows as filters are chosen and no dead-end combinations can
  be picked. Each dropdown has an "All" option to clear that filter; a
  Clear-all button resets every filter.
- **Product → filter prefill**: clicking a product in the narrowed list
  selects it AND prefills the filter dropdowns with its attribute values.
  Because the product comes from the narrowed list, its values agree with
  the active filters — so this only fills the previously-unset fields and
  the list narrows to that product's exact spec as confirmation. Add then
  puts it on the order and resets selection/filters for the next product.
- Switching the Frame/Lens toggle resets filters and selection.

---

## 12. Deletion rule change (app_material port)

Owner decision: **confirmed orders may now be deleted** (previously
draft-only). `ensureOrderDeletable` now rejects only **cancelled**
orders; drafts and confirmed are both deletable. The edit rule
(`ensureOrderEditable`) is unchanged — only drafts can be edited.
Applies to the `app_material` Flutter port; the React/web app and
server lane referenced above no longer exist.

---

## 13. Frame catalogue removal (app_material port)

Owner decision: frames leave the catalogue entirely — wizard step 3
types frame details directly and each frame line embeds a
`FrameSnapshot`; lens lines still reference the catalogue by id. Full
design: `docs/features/frame_order_lines.md`. Supersedes the frame
parts of sections 10–11 above; the lens flow is unchanged. Migration
`20261229120000_frame_snapshot_order_lines.sql` written, not yet applied.

---

## 14. Order ID split into Prefix / Suffix sections (app_material port)

Owner decision: the step-1 Order ID is no longer one combined
`PREFIX-SEQ` text field — it is ONE row reading like a single field
with TWO separately editable sections: a **Prefix** input and a
**Suffix** (sequence number) input joined by a dash
(`lib/widgets/order_id_fields.dart`). The suffix still auto-fills
the next number for the prefix (on open and on blur when empty) and
a manual edit is never clobbered; changing the prefix clears a stale
auto suffix so the blur refetch fills the right number. The notifier
gains `setOrderPrefix` / `setOrderSeq` (replacing `setOrderId`).

---

## 15. Order status lifecycle: placed / ready / delivered (2026-12-29)

Owner decision: an order now has five statuses — `draft`, `placed`,
`ready`, `delivered`, `cancelled` (the old `confirmed` is renamed
`placed`). Three are automatic: `draft` on wizard create, `placed` on
Save Order (step 5), `cancelled` via the new **Cancel order** kebab
action on the preview. Two are manual tracking moves staff make from
the preview's **Order tracking** card (`OrderStatusCard`):
placed → ready → delivered, with backward moves allowed to correct a
mistake.

Engine rules (all in `engine/lib/src/repositories/order_repository.dart`):

- `ensureOrderPlaceable` (renamed from `ensureOrderConfirmable`):
  only draft → placed; repository method `confirm` renamed `place`.
- `ensureOrderStatusUpdatable`: both current and target must be one
  of the live statuses (`OrderStatus.manual` = placed/ready/
  delivered); drafts must be placed first, cancelled is terminal.
  New repository method `updateStatus(id, status)`.
- `ensureOrderCancellable`: draft/placed/ready may be cancelled;
  delivered is final, cancelled is terminal. New repository method
  `cancel(id)`.
- `ensureOrderDeletable`: unchanged in spirit — every status except
  cancelled may be hard-deleted (supersedes section 12's wording).
- `ensureOrderEditable`: unchanged — only drafts can be edited.

App: status pill colors — draft amber, placed blue, ready orange
(new `statusReadyColor`), delivered green, cancelled red. The
preview kebab (`OrderPreviewKebab`, extracted from the preview page)
gains Cancel order; delete still hard-deletes. Mock orders:
OPT-101 placed, OPT-102 draft, OPT-103 ready, OPT-104 cancelled.
