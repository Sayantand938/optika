# Feature: Appointments (Flutter lane)

Status: **Implemented** (engine + Flutter lane; migration
`20261229010000_create_appointments.sql`). Flutter-only per the
owner's Flutter-replaces-web direction — no web/ or server changes.

## 1. What it does

The optical center books appointments: a **customer** meets a
**consultant** on a **date** in a **time slot**. Staff manage them
from a new **Appointments** menu item:

- **List screen** — same shape as Customers: search bar + Add button,
  then a table on wide screens / cards on phones. Columns: Date,
  Time Slot, Customer, Consultant, Status. Search matches customer
  name, consultant name, time slot, status, and date text.
- **Form screen** (add / edit) — date picker, time-slot dropdown,
  customer dropdown, consultant dropdown, optional notes. Save/Cancel
  share one row 50/50 on phones (`FormActions`).
- **Preview screen** — detail card (date, slot, customer, consultant,
  notes) with a status pill. Kebab menu: Edit, **Cancel appointment** /
  **Mark completed** (only while scheduled), Delete.

## 2. Data model (engine)

`Appointment`: id, date, timeSlot (label), customerId, consultantId,
status, notes, createdAt. `AppointmentDraft` validates non-empty
timeSlot/customerId/consultantId; past dates are allowed (recording a
walk-in after the fact).

`AppointmentStatus` — `scheduled` / `cancelled` / `completed`. Workflow
state with a CHECK constraint, NOT a managed dropdown (same reasoning
as `orders.status`). Transitions (`requireLegalTransition`): only a
scheduled appointment moves, to cancelled or completed; terminal states
never move. Same-state is a no-op.

The **time slot** is the 15th managed dropdown
(`appointment_time_slot`, defaults 09:00 AM–06:00 PM hourly) so staff
can edit slots in Settings → Dropdowns; membership is enforced at the
repository layer like the other managed labels.

**Double-booking prevention** (added 2026-12-28): the engine rule
`requireNoDoubleBooking` throws when a create/update would give a
consultant two **scheduled** appointments on the same date
(date-only comparison) in the same time slot. Cancelled/completed
records never block (their slots are free); updates exclude the record
being edited; terminal records skip the check entirely (update
preserves their status, so they cannot double-book). Enforced at the
repository layer on every create/update — an app-layer rule like
dropdown membership, no DB constraint; the form surfaces the message
as a SnackBar through the existing ValidationException path.

## 3. Persistence

New `public.appointments` table (migration
`20261229010000_create_appointments.sql`): FKs to customers and
consultants (referenced by id only), `appointment_date date`,
`time_slot text`, `status text` CHECK, `notes`, `created_at`. RLS +
anon policy mirror the orders app-access migration. The migration also
seeds the `appointment_time_slot` options and extends the
`rename_dropdown_option` / `dropdown_option_usage` RPCs with the
`appointments.time_slot` mapping so renames cascade and delete-blocked
usage counts cover appointments.

Flutter implements the engine `AppointmentRepository` contract
directly against Supabase (publishable key) with an in-memory fallback
seeded with mock data — never the server HTTP API.

## 4. Explicitly out of scope (v1)

- **Customer-side double-booking** (the same customer booked into two
  slots at once) — the consultant-side rule is implemented; the
  customer variant is the same shape if ever wanted.
- Reminders / SMS / WhatsApp notifications for appointments.
- Recurring appointments.
- Server lane endpoints (Flutter-only feature; web/ is retired).
