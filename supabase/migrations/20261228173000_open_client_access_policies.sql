-- Optika: client access policies for the Flutter app.
--
-- The Flutter app implements the engine repository contracts DIRECTLY
-- against Supabase (publishable key) — it never calls the server HTTP
-- API (project AGENTS.md: "Flutter uses the engine, never the server").
-- The server keeps using the service_role key and bypasses RLS.
--
-- These grants + policies open the catalogue tables to the anon role so
-- the app can read/write them. Orders stay closed: the Flutter app has
-- no orders screens yet, and React reaches orders through the server.
--
-- Security note: the publishable key ships inside the app binary, so
-- anyone who extracts it can read/write these four tables. That matches
-- the app's existing posture (the server API is unauthenticated too).
-- Reversible: drop policy <name> on <table>; revoke ... from anon;

grant select, insert, update, delete on public.customers to anon;
grant select, insert, update, delete on public.consultants to anon;
grant select, insert, update, delete on public.frames to anon;
grant select, insert, update, delete on public.lenses to anon;

create policy "clients can manage customers" on public.customers
  for all to anon using (true) with check (true);

create policy "clients can manage consultants" on public.consultants
  for all to anon using (true) with check (true);

create policy "clients can manage frames" on public.frames
  for all to anon using (true) with check (true);

create policy "clients can manage lenses" on public.lenses
  for all to anon using (true) with check (true);
