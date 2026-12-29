-- Optika: authentication + roles, and locking client tables to
-- logged-in users (owner decision, 2026-12-29).
--
-- 1. public.profiles links each auth user to an app role
--    (owner / staff). A trigger auto-creates a staff profile on
--    signup; the owner promotes accounts via SQL/dashboard.
-- 2. Every client-managed table flips from anon-open policies to
--    authenticated-only: the publishable key alone no longer reads
--    or writes any shop data — a signed-in session is required.
--    Shared shop data: every authenticated user (owner or staff)
--    can manage all rows; the owner/staff split is enforced in the
--    app (staff lose the Dashboard destination), not in RLS.
--
-- Impact: the legacy app/ and any config-free script using the
-- publishable key directly lose access until they sign in. The
-- server (service_role) and the React build (server API) bypass
-- RLS and are unaffected. Reversible: re-run the old anon policies
-- from migrations 20261228173000 / 20261228221500 / etc.

-- ---------- 1. profiles ----------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  role text not null default 'staff'
    check (role in ('owner', 'staff')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Role lookup that bypasses RLS (security definer) so policies can
-- reference profiles without infinite recursion.
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

-- Users read their own profile; owners read all (staff management).
create policy "users read own profile or owners read all"
  on public.profiles for select to authenticated
  using (auth.uid() = id or public.current_user_role() = 'owner');

-- No client insert/update/delete: roles are assigned by the owner
-- via SQL/dashboard only.

-- Auto-create a staff profile for every new auth user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, coalesce(new.email, ''), 'staff')
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- 2. flip client tables to authenticated-only ----------

revoke all on public.appointments from anon;
revoke all on public.consultants from anon;
revoke all on public.customers from anon;
revoke all on public.dropdown_options from anon;
revoke all on public.lenses from anon;
revoke all on public.order_items from anon;
revoke all on public.orders from anon;
revoke all on public.shop_details from anon;

drop policy if exists "clients can manage appointments" on public.appointments;
drop policy if exists "clients can manage consultants" on public.consultants;
drop policy if exists "clients can manage customers" on public.customers;
drop policy if exists "dropdown_options open client access" on public.dropdown_options;
drop policy if exists "clients can manage lenses" on public.lenses;
drop policy if exists "clients can manage order items" on public.order_items;
drop policy if exists "clients can manage orders" on public.orders;
drop policy if exists "clients can manage shop details" on public.shop_details;

grant select, insert, update, delete on public.appointments to authenticated;
grant select, insert, update, delete on public.consultants to authenticated;
grant select, insert, update, delete on public.customers to authenticated;
grant select, insert, update, delete on public.dropdown_options to authenticated;
grant select, insert, update, delete on public.lenses to authenticated;
grant select, insert, update, delete on public.order_items to authenticated;
grant select, insert, update, delete on public.orders to authenticated;
grant select, insert, update on public.shop_details to authenticated;
grant select on public.profiles to authenticated;

create policy "authenticated users manage appointments"
  on public.appointments for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage consultants"
  on public.consultants for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage customers"
  on public.customers for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage dropdown options"
  on public.dropdown_options for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage lenses"
  on public.lenses for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage order items"
  on public.order_items for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage orders"
  on public.orders for all to authenticated
  using (true) with check (true);

create policy "authenticated users manage shop details"
  on public.shop_details for all to authenticated
  using (true) with check (true);
