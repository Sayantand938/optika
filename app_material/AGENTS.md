# AGENTS.md — app_material (Material 3 rebuild)

Sibling of `app/` — the stock-Material-3 rebuild of the Optika
frontend. Root `AGENTS.md` rules apply here too (300-line max, one
public widget per file, providers in their own files, engine-first,
error chain engine → app, Riverpod, import ordering). Where this file
conflicts with the root file inside `app_material/`, this file wins.

## Stock widgets and stock themes only

- **No custom component widgets.** Screens are built from stock
  Material 3 widgets (Scaffold, AppBar, Card, ListTile, NavigationBar,
  NavigationRail, FilledButton/OutlinedButton/TextButton, TextField,
  Chip, Dialog, SnackBar…) with **stock themes** — no hand-rolled
  buttons/cards/badges. Component theme *data* tuned purely from
  `colorScheme` roles is allowed when the user asks for visual polish.
- **Exceptions (user-requested):** six custom components —
  `PremiumBottomNav` (`lib/widgets/premium_bottom_nav.dart`), the
  floating pill bottom nav with a sliding selection indicator;
  `RoundedAvatar` (`lib/widgets/rounded_avatar.dart`), the
  rounded-square initials avatar (25% corner radius);
  `HeroCard` (`lib/widgets/hero_card.dart`), the preview
  hero card with a dark-navy gradient + dot-grid pattern;
  `CustomerCombobox` (`lib/widgets/customer_combobox.dart`), the
  searchable customer picker with an inline add-customer row used by
  the order wizard; `StatusPill` (`lib/widgets/status_pill.dart`),
  the semantic-colored status chip on the appointments/orders list
  cards; and `StarRating` (`lib/widgets/star_rating.dart`), the
  five-star customer loyalty rating (tappable input in the customer
  form, read-only display on the list/preview). Every other screen
  stays stock widgets only.
- The only custom classes allowed are composition roots (`MyApp`,
  `AppShell`) that assemble stock widgets, plus plain data (enums) and
  providers.
- **Colors/type come from M3 roles**: `Theme.of(context).colorScheme`
  and `textTheme`. Never hardcode `Color(0x...)` literals — the only
  exceptions are the OLED palette constants, the avatar pastel
  palette, the white nav accent, the WhatsApp green, the hero
  navy gradient, the status pill colors and the rating star amber,
  all in `lib/theme/app_theme.dart`.
- **All text uses the bundled Inter font** (user-requested; Jost and
  Spectral came before): static weights in `assets/fonts/` (SIL OFL,
  instanced from the variable font with fonttools, opsz pinned to 14),
  declared in `pubspec.yaml`, applied via `textTheme.apply(fontFamily:)`
  in `buildAppTheme` — the family string there is the single switch
  point for future font changes.
- **Buttons follow the 25% rounded-corner rule** (user-requested):
  button / icon-button / FAB corner radii are 25% of their standard
  heights (10 / 12 / 14dp), set via the button themes in
  `buildAppTheme` and `fabCornerRadius` for the list FABs.
- **OLED black & white palette only** (user decision — the
  system/dynamic and monochrome palettes were removed): true
  `#000000` dark surfaces with pure white content, pure-white light
  inverse; follows system brightness. Cards use the owner-requested
  borderless elevated design (cardTheme in `buildAppTheme`): near-black
  fill, no hairline border, subtle shadow elevation.
- The old generated-token system (root Rule 15,
  `app/tool/design_tokens.css`) applies to `app/` only — not here.

## Build order (screen by screen)

1. App shell — **done**. 2. Customers + Consultants lists — **done**.
3. Their preview screens — **done**. 4. Add/edit forms — **done**
   (dual-mode `CustomerFormPage` / `ConsultantFormPage`).
5. Products — **lenses only** (frames left the catalogue; they are
   order-line snapshots, see `docs/features/frame_order_lines.md`).
   List, add/edit form, preview — **done**.
6. Orders — list, preview, PDF share, delete/edit, cancel — **done**;
   wizard steps 1–5 **done** (billing + summary included); status
   lifecycle placed/ready/delivered — **done**.
7. Appointments, Settings + dropdown manager — **done**.

## Backend

- Engine as a path dependency (`../engine`); repository contracts
  implemented app-side against Supabase directly (publishable key via
  `--dart-define`), in-memory fallback without config — the same
  pattern as `app/`. When this project is feature-complete it replaces
  `app/`, which is then deleted.

## Headless agent access

To drive the running app UI without a phone (verify flows, QA,
demos): `docs/features/headless_agent_access.md` — starts the app on
the headless flutter-tester device via
`app_material/tool/run_headless.sh` and connects through Marionette
MCP.
