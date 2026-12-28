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
4. **Wizard shell + stepper + step 1** — DONE (2026-12-28, uncommitted at
   time of writing). Files: `app/lib/providers/order_wizard_provider.dart`
   (OrderWizardState/OrderWizardNotifier — port of the useOrderStore
   wizard slice; race-free seq: `setOrderPrefix` clears `orderSeq`,
   `loadNextSeq` applies its result only when prefix+seq are unchanged
   mid-flight, blank seq → repository auto-assigns inside create;
   `submitStepOne` creates the draft, invalidates `ordersProvider`,
   advances to step 2; clean ValidationException messages + `dart:developer`
   logging per Rule 6), `app/lib/screens/order_wizard_page.dart` (port of
   OrderWizardPage.tsx: back button, 'New Order', 'Step X of 5', stepper,
   steps 2–5 as "(soon)" placeholders with Back/Back-to-orders actions),
   `app/lib/screens/order_step_customer.dart` (port of
   OrderStepCustomer.tsx: combobox, date via showDatePicker capped at
   today, priority segmented buttons from `dropdownLabelsProvider(
   'order_priority')`, prefix/seq row with monospace live preview +
   helper text, notes, submit via Opacity-wrapped AppButton since
   AppButton has no disabled param), `app/lib/widgets/customer_combobox.dart`
   (port of CustomerCombobox.tsx minus the create-new row — deferred;
   TapRegion outside-tap close), `wizard_stepper.dart` / `wizard_card.dart`
   / `wizard_actions.dart` (ports of the Wizard*.tsx chrome),
   `app_nav.dart` (`wizardOpen` flag + openWizard/closeWizard; any other
   nav transition closes the wizard), `app_shell.dart` (wizard overlay
   with BackSwipe on small screens; New order resets the wizard state
   then opens it — the web stale-state bug fixed in the port).
   Built with two parallel nano-coder subagents (chrome widgets; combobox
   + step screen) + main-session provider/page/nav. Verification:
   subagent tests 8/8 + 11/11, main-session provider tests 17/17,
   `flutter analyze` clean, full suite 133/133. Integration review
   (nano-reviewer) first returned "changes requested" (11 findings);
   all 7 actionable findings fixed and re-verified — final verdict
   "approve with minor issues". Notable fixes: the provider now ports
   the React `lastAutoSeq` guard exactly (auto-fill never clobbers a
   manually typed seq, before or during the fetch; stale-prefix
   responses discarded; `setOrderPrefix` clears only auto-filled seqs),
   submitStepOne ports React's client-side validations with exact
   messages (customer / prefix required / positive-whole-number seq),
   the shell fetches next-seq on wizard open (React mount effect), and
   priority display labels use the PRIORITY_LABELS port with raw
   fallback. Accepted deviations (recorded, non-blocking): combobox
   dropdown renders inline (layout shift; overlay port deferred),
   combobox keyboard arrow navigation skipped, error banner uses the
   app's red400 convention (exact React red-500/300 parity needs new
   tokens via the canonical web @theme pipeline), seq input/preview
   cosmetic mismatch while the seq field is focused. Line-limit
   pressure: `order_step_customer.dart` 296/300 and
   `order_wizard_provider_test.dart` 299/300 — the next change to
   either must extract a widget/helper first.
5. **Step 2** — consultation/prescription — DONE (2026-12-28, uncommitted
   at time of writing). Files: `app/lib/providers/order_consultation_provider.dart`
   (PrescriptionField enum + label/hint extension, OrderConsultationState
   with raw-string prescription map, OrderConsultationNotifier — port of
   useOrderConsultationStore.ts, split into its own provider file exactly
   like the React store split; submitStepTwo ports all six React
   validation messages exactly, rejects NaN/Infinity via isFinite, logs
   ValidationException with stack trace per Rule 6, advances the wizard
   via goToStep(3)), `app/lib/screens/order_step_consultation.dart`
   (port of OrderStepConsultation.tsx: draft-order line, walk-in
   checkbox, inline consultant dropdown, read-only date field as
   InkWell+InputDecorator — no controller leak, consultant load errors
   surfaced in the error banner), `app/lib/widgets/prescription_input.dart`
   (port of PrescriptionInput.tsx: OD/OS eye groups + PD, signed+decimal
   keyboard type so negative/decimal values are typable on phones),
   wizard provider gained `draftOrderNumber` + `goToStep`, page wires
   step 2 (consultation marked implemented), shell resets both providers
   on New order. Built with two parallel nano-coder subagents
   (prescription widget; step-2 screen) + main-session provider/wiring/
   tests. Verification: subagent tests 4/4 + 6/6, provider tests 12/12,
   analyze clean, full suite 163/163. Integration review first returned
   "changes requested" (7 findings); fixes applied and sent back for
   re-verification — see below. Accepted deviations: prescription legend
   simplified to label-above-box; no Back button on step 2 (matches
   React; back-navigation follow-up); initialValue+onChanged without
   controllers in PrescriptionInput; axis parsed with int.tryParse;
   min/max/step enforced by the engine only (clean messages on submit);
   `fontFamily: 'monospace'` not backed by a bundled font (follow-up:
   bundle a monospace asset + pubspec entry — another agent owns
   pubspec.yaml concurrently). Re-verification verdict: **approve**
   (all 7 fixes confirmed).
6. **Step 3** — product picker with the **faceted filter bar** — DONE
   (2026-12-28, uncommitted at time of writing). Files:
   `app/lib/utils/product_filters.dart` (pure Dart port of
   productFilters.ts: FilterField<T>, cascading availableOptions with
   own-value inclusion, numeric-aware compareOptions, filtersFromProduct),
   `app/lib/utils/order_format.dart` (formatINR, en-IN grouping,
   carry-safe 2-decimal rounding), `app/lib/providers/order_items_provider.dart`
   (port of useOrderItemsStore.ts — lines persist immediately, reload
   after each mutation with its own error handling), `app/lib/widgets/product_filter_bar.dart`
   + `product_picker.dart` + `product_picker_row.dart` (ports of
   ProductFilterBar/ProductPicker; row extracted for Rule 3 headroom;
   Add disables when the selected product left the catalogue),
   `app/lib/screens/order_step_products.dart` (port of
   OrderStepProducts.tsx; compact 28px steppers for narrow screens;
   two-panel layout at >=1024px — wizard page widened from 720 to 1024
   to match React max-w-5xl so the side-by-side layout actually renders).
   Built with two parallel nano-coder subagents (filter bar; picker) +
   main-session domain core/screen/wiring. Verification: 43/43 leg-6
   tests, analyze clean on all leg-6 files, reviewer "approve with
   minor issues" — findings fixed (dead 1024px branch, 300-line picker
   extracted, fraction rounding-carry, reload-error mislabeling,
   silent Add no-op, narrow-screen stepper overflow, error-path tests
   added); accepted: compareTo vs localeCompare (catalogue values
   consistently cased), type chip navy800 vs chipSubtleSurface.
   NOTE: the full suite currently shows 1 failure
   (in_memory_dropdown_option_repository_test.dart expects 14 catalog
   keys, the engine now has 15) and 2 analyze errors
   (appointments_page.dart) — both caused by another agent's
   in-flight WIP (dropdown key + appointments feature), not leg 6.
7. **Steps 4–5** — billing (discount/advance/payment method, balance due)
   + summary/confirm (draft→confirmed) — DONE (2026-12-28, committed
   as `feat(app): order wizard steps 4-5 — billing + summary/confirm`).
   Main-session domain core: `app/lib/providers/order_billing_provider.dart`
   (port of useOrderBillingStore.ts — exact React validation messages,
   blank=0, NaN rejected like React Number.isNaN, prefillFromOrder
   with React String() number formatting, paymentMethodDisplayLabels
   port of METHOD_LABELS, applyOrder keeps the cached draft fresh like
   React setOrder(updated)), `app/lib/providers/draft_order_provider.dart`
   (authoritative draft record via repo.getById + the confirmOrder port
   — kept out of order_wizard_provider.dart for Rule 3),
   `formatPrescription` added to `app/lib/utils/order_format.dart`.
   Screens: `app/lib/screens/order_step_billing.dart` (main session),
   `app/lib/widgets/order_total_panel.dart` + `order_confirmed_view.dart`
   (extracted for Rule 3), `app/lib/screens/order_step_summary.dart`
   (leg7-summary subagent, 268 lines after extraction). Wiring: wizard
   page steps 4–5 implemented, 'Start another order' resets all five
   wizard providers, shell onNewOrder resets billing + draftOrder too.
   **Bug found in review and fixed**: notifier methods invoked during
   the widget build phase get their post-await state update dropped
   under riverpod 3.5.0 — both step screens now call their loads
   inside `WidgetsBinding.instance.addPostFrameCallback` (same
   pattern as step 3); verified with scratch tests and a fresh-pump
   widget test per screen. **Validation hole found in review and
   fixed**: 'NaN' input parsed to double.nan and passed both client
   and engine validation (all NaN comparisons false) → persisted →
   crashed formatINR; now rejected client-side (React-exact message)
   AND by a new engine finite-guard in OrderBillingDraft.validate
   (engine + app tests). Reviewer: changes requested → all 7 findings
   fixed or accepted (hex-input parse gap and the prefill-pristine
   guard accepted as documented deviations; negative balance red400
   for lack of a red300 token, like the pill tints). Final gates:
   engine 154/154, server 113/113, app 269/269, all analyze clean.
8. **Customer order-history timeline** (owner request 2026-12-28) —
   DONE (2026-12-28). `app/lib/providers/customer_orders_provider.dart`
   — a `FutureProvider.family<List<CustomerOrderEntry>, String>` that
   watches `ordersProvider` (auto-refreshes when the list reloads),
   filters client-side (NO engine contract change — small-shop volume;
   revisit as `listByCustomer` on OrderRepository if volume grows),
   sorts newest first (orderDate desc, createdAt tie-break) and
   fetches each order's lines in parallel. `CustomerOrderEntry`
   carries `itemCount` = **total quantity across lines** (pieces
   bought — owner-facing semantic decision; the wizard summary's
   'Items (n)' stays line count) and `total`. Rule 6: full errors
   logged at the source (provider catch, once per failure). UI:
   `app/lib/widgets/customer_order_timeline.dart` (leg8-timeline
   subagent) — vertical timeline, status-colored dots + connecting
   rail, monospace order number, status + priority pills,
   'yyyy-MM-dd · N item(s) · ₹total'; integrated into
   `customer_preview_page.dart` under an 'Order history' heading.
   Display-only (no order detail screen — follow-up). Tests: 6
   provider + 5 widget (incl. deterministic loading via a slow-repo
   fake and error via a throwing-repo fake). Reviewer: approve with
   minor issues — all fixed (doc comment, source-level error logging,
   createdAt tie-break test, loading/error widget tests). Flutter-first;
   React parity moot when `web/` drops.
9. **PDF export** (owner decision 2026-12-28, added mid-port): export an
   order as a PDF — **full order document** (shop header, order
   number/date/priority, customer, consultation + prescription, item
   lines with quantities/prices, billing incl. discount/advance/
   payment/balance due). Lane: **engine + Flutter only** — a pure-Dart
   PDF document builder in `engine/` (the `pdf` package is pure Dart,
   unit-tested there) + save/share in the Flutter app (`pdf`/`printing`
   packages); no React/server work since `web/` is being retired.
   Buttons: wizard summary step + orders-list row action. Stands as
   leg 9 (after billing/summary exist in leg 7).
10. **Full gates** — `flutter analyze` clean, `flutter test` green,
   end-to-end Marionette walkthrough on device creating a real order
   **including the PDF export flow** (marionette config already in
   `app/lib/debug/marionette_config.dart`).

## Retirement readiness audit (2026-12-28, owner asked "is web/server ready to retire?")

Verdict: **NOT yet — do not delete `web/` or `server/` now.** Evidence:

Feature parity (web/ vs app/):

| Feature | web/ | app/ | Status |
|---|---|---|---|
| Dashboard | ComingSoon placeholder | ComingSoon placeholder | parity |
| Orders list | yes | yes (leg 3) | parity |
| Order wizard | 5 steps | 3/5 — leg 7 (steps 4–5) in flight, uncommitted | **BLOCKER** |
| Customers / consultants / products (list+form+preview) | yes | yes | parity |
| Settings + dropdown manager | yes | yes (`dropdown_manager.dart`) | parity |
| Appointments | never existed | yes (Flutter-first) | n/a |
| Mid-wizard create-customer | yes | no — deferred follow-up | known gap, decide before drop |

Hard blockers:
1. **Leg 7 uncommitted** — `OrderStepBilling.tsx` / `OrderStepSummary.tsx`
   are the active design reference being ported right now.
2. **Token canonical source still `web/src/index.css`** —
   `app/tool/generate_app_tokens.dart` reads it and exits(1) without it;
   Rule 15 + the CI token-sync check depend on it. Must be re-homed
   BEFORE `web/` is deleted (new prerequisite leg — see below).
3. **`server/` fate undecided** — every `apiGet`/`apiPatch`/`apiPost`
   caller lives in `web/src`; the server also serves `web/dist` and holds
   the service_role key. Zero consumers once web goes.

Retirement sequence (owner-approved direction, executing in order):
1. Finish leg 7 (wizard steps 4–5) — DONE.
2. Legs 8–9 (timeline, PDF) — owner-requested Flutter-only features.
3. Leg 10 E2E on device.
4. **Leg 7b (prerequisite, deliberately LAST before deletion): re-home
   the design-token source** — move the `@theme` CSS out of
   `web/src/index.css` to a neutral home, update
   `app/tool/generate_app_tokens.dart`, regenerate `app_tokens.dart`,
   re-run the CI sync check, update AGENTS.md Rule 15. Deferred until
   just before deletion because `web/src/index.css` is the theme
   agents' active workspace (commit `72f1ed3` added the 4-theme
   picker there) — moving it mid-theme-work would disrupt them.
5. Close or consciously accept the known gaps (mid-wizard
   create-customer, combobox keyboard nav, back-navigation).
6. Then: delete `web/`, decide `server/` fate, rewrite AGENTS.md rules
   2/5/7/15, drop the web lanes from CI/hooks.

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
