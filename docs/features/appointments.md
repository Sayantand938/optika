# Feature: Appointments (app_material lane)

Status: **Implemented** (engine + app_material + migration
`20261229010000_create_appointments.sql` + slot-optional migration
`20261229150000_appointment_slot_optional.sql`). Flutter-only per the
owner's Flutter-replaces-web direction — no web/ or server changes.
This doc describes the **app_material** rebuild; the retired `app/`
lane's version is gone.

## 1. What it does

The optical center books appointments: a **customer** meets a
**consultant** on a **date**. Staff manage them from the
**Appointments** destination (App shell → More sheet on compact
widths, NavigationRail on medium+):

- **List screen** (`appointments_page.dart`) — same shape as
  Customers: search bar + count line + cards, FAB opens the add form,
  item tap opens the preview. Soonest date first. Search matches
  customer name, consultant name, date text and status.
- **Form screen** (`appointment_form_page.dart`) — dual mode
  (add via FAB / edit via preview), like the customer form. Fields:
  date (read-only field opening the stock date picker), customer (the
  shared `CustomerCombobox` — inline "Add customer" pushes the
  customer form and prefills the saved customer on return, same as
  the order wizard), consultant (stock dropdown). Save validates
  through the engine draft; `ValidationException` surfaces as a
  SnackBar.
- **Preview screen** (`appointment_preview_page.dart`) — detail card
  (date, customer, consultant, status, notes) with the shared kebab
  helpers: Edit and Delete (no contact actions — an appointment has
  no phone number of its own).

## 2. Time slot — deliberately absent for now

Owner decision (2026-12-29): the first version books **date +
customer + consultant only**; time slots return in a later leg. To
support that:

- `Appointment.timeSlot` / `AppointmentDraft.timeSlot` are
  **nullable**; `validate()` only rejects a blank slot *when one is
  provided*.
- `requireNoDoubleBooking` only compares when **both** sides carry a
  slot — slot-less appointments never block each other. The rule
  activates automatically once slots are reintroduced (same
  consultant + same date + same slot throws).
- Migration `20261229150000` drops the `NOT NULL` on
  `appointments.time_slot`. The `appointment_time_slot` managed
  dropdown (09:00 AM–06:00 PM) stays seeded and editable in Settings,
  ready for the slots leg; the rename/usage RPC branches keep working
  (NULL slots never match a label).

## 3. Data model (engine)

`Appointment`: id, date, timeSlot (nullable label), customerId,
consultantId, status, notes, createdAt. `AppointmentDraft` validates
non-empty customerId/consultantId; past dates are allowed (recording
a walk-in after the fact).

`AppointmentStatus` — `scheduled` / `cancelled` / `completed`.
Workflow state with a CHECK constraint, NOT a managed dropdown (same
reasoning as `orders.status`). Transitions (`requireLegalTransition`):
only a scheduled appointment moves, to cancelled or completed;
terminal states never move. Same-state is a no-op. The app exposes
`setStatus` through the repository contract; the current screens do
not surface status actions yet (Edit/Delete only).

## 4. Persistence

`public.appointments` (migration `20261229010000`): FKs to customers
and consultants (referenced by id only), `appointment_date date`,
`time_slot text` (nullable since `20261229150000`), `status text`
CHECK, `notes`, `created_at`. RLS + anon policy mirror the orders
app-access migration.

app_material implements the engine `AppointmentRepository` contract
twice, chosen by `appointmentRepositoryProvider`:

- `SupabaseAppointmentRepository` — direct Supabase with the
  publishable key; enforces dropdown membership (time slot, when
  provided) and the engine double-booking rule on every write.
- `InMemoryAppointmentRepository` — seeded with
  `lib/data/mock_appointments.dart` for tests and design-time runs.

`supabase/seed.sql` carries four demo appointments mirroring the
mocks (fixed UUIDs `…0051`–`…0054`).

## 5. Explicitly out of scope (v1)

- **Time slots** — return in a later leg (see §2); the engine rule
  and managed dropdown are already in place for it.
- **Status actions in the UI** (cancel / mark completed) — the
  engine + repositories support them; screens can add them later.
- Customer-side double-booking, reminders/notifications, recurring
  appointments, server lane endpoints.
