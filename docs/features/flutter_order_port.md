# Flutter Order Wizard Port — plan & status

Owner decision (2026-12-28): **port the order wizard to Flutter first, then
drop the React `web/` app** (sequenced retirement). Until the port reaches
parity, `web/` stays as the design reference (AGENTS.md Rule 5 step 5) and
the server stays as React's engine bridge.

## Done

- **Leg 0 — v6 web work committed** as `d54be8c feat(web): faceted product
  filters in order wizard step 3` (productFilters.ts, ProductFilterBar.tsx,
  ProductPicker.tsx, order_wizard.md v6 addendum). The React design
  reference for the port is stable and committed.
- **Leg 1 — orders RLS migration applied to production**
  (`zdsmlejcycllgvhsxnot`). File:
  `supabase/migrations/20261228221500_orders_app_access_policies.sql`.
  Grants + "clients can manage orders/order items" policies (anon ALL),
  matching the catalogue tables' existing pattern. This reverses the
  documented "Orders stay closed" decision in
  `20261228173000_open_client_access_policies.sql` — that held while the
  app had no orders screens. Verified with the real publishable key:
  anon SELECT on `orders` and `order_items` returns HTTP 200.
  Security posture unchanged (publishable key ships in the binary; the
  server API is unauthenticated too). Draft-only rules stay enforced in
  the engine repository layer. Rollback steps are in the file header.

- **Leg 2 — app-side order data layer complete** (2026-12-28). Files:
  `app/lib/repositories/order_mappers.dart` (row↔model mapping),
  `in_memory_order_repository.dart` (in-memory fake),
  `supabase_order_repository.dart` (direct-Supabase implementation of all
  12 contract methods; dropdown membership on order_priority/payment_method
  writes; clean 23505/23503 constraint messages),
  `app/lib/providers/orders_provider.dart`. Built with two parallel
  nano-coder subagents (fake, mappers) + main-session domain core, then a
  nano-reviewer at integration — 4 findings fixed (refresh() AsyncError
  state, partial-prescription null guard, 23505/23503 messages, import
  order/formatting); accepted deviations: wide-open RLS posture (owner
  approved), fake without membership checks (matches the frame fake), two
  providers in one file (matches frames_provider.dart). Verified:
  `flutter analyze` clean, 85/85 full-suite tests pass, and a live smoke
  test against production with the publishable key exercised the whole
  contract (create → prescription → items + merge → billing → delete with
  cascade) in 3s; all test rows cleaned up (0 remaining).

## App state at port start

- `app/` has **no order screens, no order repository, no order providers**.
- Foundation present: `engine` path dependency, `supabase` (direct,
  publishable key via `--dart-define`, never the server), `flutter_riverpod`,
  `material_ui` (stock M3 widgets skinned by generated tokens).
- Templates to follow: `app/lib/repositories/supabase_frame_repository.dart`
  (+ `in_memory_frame_repository.dart`, `supabase_mappers.dart`) and
  `app/lib/providers/frames_provider.dart`. When `SupabaseConfig` is
  unconfigured, providers fall back to in-memory implementations
  (tests, design-time runs) — orders must follow the same pattern.
- Engine contract to implement: `engine/lib/src/repositories/order_repository.dart`
  (includes the v5 methods: listItems/addItem/setItemQuantity/removeItem/
  updateBilling/confirm, next-seq, draft-only edit guards).

## Remaining legs

3. **Orders list screen** + navigation entry — DONE (2026-12-28):
   `app/lib/screens/orders_page.dart` (port of OrdersPage.tsx: title/count,
   search across order no/customer/status/date, customer-name join, delete
   flow with clean error line), `order_table.dart` (port of OrderTable.tsx:
   desktop table + mobile cards, draft-only delete kebab, status +
   priority pills), `app/lib/widgets/order_status_pill.dart` +
   `order_priority_pill.dart`, `kebab_menu.dart` onEdit made optional
   (delete-only menus), `app_shell.dart` Orders case wired (New order shows
   a placeholder snackbar until leg 4). Built with two parallel nano-coder
   subagents + main-session shell/kebab edits; verification pair:
   nano-runner (full suite) + nano-reviewer. Result: 97/97 tests pass,
   analyze clean. Reviewer findings fixed at integration: Rule 6 internal
   error logging (dart:developer log in the delete catch) and the
   unknown-customer search fallback ('' like React, not '—'). Accepted
   deviations, owner-visible: the priority pill intentionally goes beyond
   the React reference (plan-approved; the web OrderTable still lacks the
   chip — web follow-up), and the confirmed/cancelled pill tint uses
   green400/red400 at 15% alpha because the token set has no 900 shades
   (exact React `green-900/40` parity needs new tokens via the canonical
   web @theme pipeline — follow-up, do not hardcode).
4. **Wizard shell + stepper + step 1** (customer combobox, Normal/Urgent
   priority, order ID prefix/seq, date, notes). Verify: widget tests +
   Marionette.
5. **Step 2** — consultation/prescription (walk-in checkbox, consultant,
   7 prescription fields). Verify: widget tests + Marionette.
6. **Step 3** — product picker with the **faceted filter bar**: port
   `web/src/utils/productFilters.ts` to `app/lib/utils/product_filters.dart`
   (pure Dart, unit-tested: cascading options, narrowing, prefill,
   numeric-aware index sort) + frame/lens toggle + order lines with
   quantity controls. Verify: unit + widget tests + Marionette.
7. **Steps 4–5** — billing (discount/advance/payment method, balance due)
   + summary/confirm (draft→confirmed). Verify: widget tests + Marionette.
8. **Full gates** — `flutter analyze` clean, `flutter test` green,
   end-to-end Marionette walkthrough creating a real order on device
   (marionette config already in `app/lib/debug/marionette_config.dart`).

## Then-drop checklist (after parity)

- Re-home the design-token canonical source (today: `web/src/index.css`
  `@theme` → generated `app/lib/theme/app_tokens.dart` via
  `app/tool/generate_app_tokens.dart`; the generator's source must move
  before `web/` is deleted).
- Decide `server/` fate (it exists solely as React's engine bridge).
- Delete `web/`; rewrite AGENTS.md rules 2, 5, 7, 15 (two-lane rules).
- Web-side follow-ups become moot if web is dropped: prefix/seq race,
  new-order store reset, back-navigation, orders-list priority chip,
  vitest. Fix them in the Flutter port instead where applicable
  (e.g., fetch next-seq before enabling Next; reset wizard state on
  "New order").

## Working agreements for this port

- Never call the server HTTP API from `app/`; direct Supabase only.
- 300-line max per file; one public widget per file; providers one per
  file; snake_case files.
- Check `git status` before each leg — other agents work in this repo
  concurrently; never sweep their WIP into commits (`git add` explicit
  paths only).
- React remains the visual reference while it exists: match layout,
  spacing, and interactions from `web/src/components/OrderStep*.tsx`,
  `ProductPicker.tsx`, `ProductFilterBar.tsx`.
