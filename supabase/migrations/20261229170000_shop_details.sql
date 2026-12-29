-- Optika: shop details singleton (edited from the app's Shop destination).
--
-- One row per installation: the id column is a constant true guarded by
-- a check, so every upsert targets the same row. RLS is enabled and then
-- opened to the anon role like the other client-managed tables (the
-- publishable key ships in the app binary — same posture as customers /
-- consultants / lenses).

create table public.shop_details (
  id boolean primary key default true check (id),
  name text not null,
  owner_name text not null,
  phone1 text not null,
  phone2 text,
  email text,
  address text,
  gst_number text not null,
  updated_at timestamptz not null default now()
);

alter table public.shop_details enable row level security;

grant select, insert, update on public.shop_details to anon;

create policy "clients can manage shop details" on public.shop_details
  for all to anon using (true) with check (true);
