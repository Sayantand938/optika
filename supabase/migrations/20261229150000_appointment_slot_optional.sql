-- Appointment time slot becomes optional (owner decision 2026-12-29:
-- the first app_material appointments version books date + customer +
-- consultant only; slots return in a later leg).
--
-- The engine side landed first: Appointment.timeSlot /
-- AppointmentDraft.timeSlot are nullable, validate() only rejects a
-- blank slot when one is provided, and requireNoDoubleBooking only
-- compares when both sides carry a slot.
--
-- No RPC changes: the rename_dropdown_option /
-- dropdown_option_usage appointments.time_slot branches keep working
-- (NULL slots simply never match a label).

alter table public.appointments
  alter column time_slot drop not null;
