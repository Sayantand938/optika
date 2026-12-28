-- Optika: WhatsApp-active flags on person phone numbers.
-- Implements docs/features/whatsapp_contact.md. WRITTEN BUT NOT YET
-- APPLIED — the owner reviews this file before it runs against the
-- hosted database.
--
-- Adds one boolean per phone number on customers and consultants:
-- phone1_has_whatsapp / phone2_has_whatsapp, NOT NULL DEFAULT false,
-- so existing rows are unaffected and the app reads them null-safely
-- even before this migration runs. Additive only — no data is
-- modified or deleted. Reversible:
--   alter table public.customers drop column phone1_has_whatsapp,
--     drop column phone2_has_whatsapp;
--   alter table public.consultants drop column phone1_has_whatsapp,
--     drop column phone2_has_whatsapp;

alter table public.customers
  add column if not exists phone1_has_whatsapp boolean not null default false,
  add column if not exists phone2_has_whatsapp boolean not null default false;

alter table public.consultants
  add column if not exists phone1_has_whatsapp boolean not null default false,
  add column if not exists phone2_has_whatsapp boolean not null default false;
