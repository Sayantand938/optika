-- Optika: frames and lenses product tables.
-- Server accesses via service_role key (bypasses RLS). No anon policies:
-- RLS enabled with zero policies denies all client-side access by default.

create table public.frames (
  id uuid primary key default gen_random_uuid(),
  brand_name text not null,
  model_code text not null,
  size text not null,
  created_at timestamptz not null default now()
);

create table public.lenses (
  id uuid primary key default gen_random_uuid(),
  brand_name text not null,
  model_code text not null,
  lens_type text not null check (lens_type in ('Single Vision', 'Bifocal', 'Progressive')),
  lens_material text not null check (lens_material in ('Blue Cut', 'Blue Cut PG', 'Hard Coat', 'Photochromatic')),
  lens_coating text not null check (lens_coating in ('Blue', 'Green')),
  lens_index numeric(4, 2) not null check (lens_index > 0),
  created_at timestamptz not null default now()
);

alter table public.frames enable row level security;
alter table public.lenses enable row level security;
