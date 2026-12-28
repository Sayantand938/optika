-- Optika: customers and consultants tables.
-- Server accesses via service_role key (bypasses RLS). No anon policies:
-- RLS enabled with zero policies denies all client-side access by default.

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  salutation text not null check (salutation in ('Mr.', 'Ms.', 'Mrs.', 'Dr.')),
  first_name text not null,
  last_name text not null,
  gender text not null check (gender in ('Male', 'Female', 'Other')),
  age_group text not null check (age_group in ('Child', 'Teen', 'Adult', 'Senior')),
  phone1 text not null,
  phone2 text,
  email text,
  address text,
  created_at timestamptz not null default now()
);

create table public.consultants (
  id uuid primary key default gen_random_uuid(),
  salutation text not null check (salutation in ('Mr.', 'Ms.', 'Mrs.', 'Dr.')),
  first_name text not null,
  last_name text not null,
  gender text not null check (gender in ('Male', 'Female', 'Other')),
  role text not null check (role in ('Optometrist', 'Ophthalmologist')),
  phone1 text not null,
  phone2 text,
  email text,
  address text,
  fees numeric(10, 2) not null default 0 check (fees >= 0),
  created_at timestamptz not null default now()
);

alter table public.customers enable row level security;
alter table public.consultants enable row level security;
