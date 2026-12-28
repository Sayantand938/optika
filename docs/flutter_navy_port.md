# Flutter Navy Port — Design Spec (React → Flutter)

The React app (`web/`) was redesigned to a premium navy theme. The Flutter
app (`app/`) still implements the OLD pre-navy design (OLED black pages,
neutral-900 tables, neutral pills). This document is the binding spec for
porting the new design. The React source of truth:

- Tokens: `web/src/index.css` (@theme block) → generated `app/lib/theme/app_tokens.dart`
- Recipes: `web/src/theme/surfaces.ts` → `AppDecorations` in `app/lib/theme/app_theme.dart`
- Components: `web/src/components/*.tsx`

## Hard rules (from AGENTS.md — apply to every file you touch)

- Use `package:material_ui/material_ui.dart` — NEVER `package:flutter/material.dart`.
- Import order: `dart:` → `package:` → relative; blank line between groups; alphabetized.
- Max 300 lines per file. One public widget/class per file; file name = widget
  name in snake_case. Private helpers allowed only if the file stays < 300 lines.
- Never hand-edit `lib/theme/app_tokens.dart` (GENERATED). Use `AppColors`,
  `AppFontSizes`, `AppText`, `AppDecorations` from `lib/theme/app_theme.dart`.
- Riverpod for state. This is a RESTYLE port: do not change providers,
  repositories, navigation logic, or engine contracts.
- The Flutter app imports the engine directly and never calls the optika server.
- DO NOT create or modify anything order-related (orders are not ported yet).
- Verify before reporting done:
  `cd /home/sayantan/Projects/optika/app && flutter analyze` (zero issues)
  `&& flutter test` (all pass — update tests that assert old colors to the new design).

## Design mapping (React class → Flutter)

| React | Flutter |
|---|---|
| Page bg `bg-navy-950` | `AppColors.navy950` (was `AppColors.black` — replace everywhere) |
| Card/table `navyCardGradient` + `cardShadow` | `BoxDecoration(gradient: AppDecorations.cardGradient, borderRadius: BorderRadius.circular(12), boxShadow: AppDecorations.cardShadow)` |
| Table header `bg-white/[0.07]` | `AppDecorations.headerBand` |
| Even row `bg-white/[0.03]` | `AppDecorations.rowStripe` |
| Row hover/press `bg-white/[0.08]` | `AppDecorations.rowHover` |
| Search bar (flat `#13151C`, border, radius 12) | fill `AppColors.surface`, border `AppDecorations.hairline`, radius 12, focus border `AppDecorations.focusRing` |
| Inputs (neutral-900, border, radius 8) | fill `AppDecorations.inputFill` (read-only `inputFillReadOnly`), border `hairline`, radius 8, focus `focusRing` |
| Primary button (gradient navy800→700, white, radius 8) | `gradient: AppDecorations.accentGradient`, white w500 text, radius 8, shadow |
| Secondary button (navy-800 bg, neutral-200 text) | `AppColors.navy800` bg, `AppColors.neutral200` text, radius 8 |
| Pill strong / subtle | bg `AppDecorations.pillStrongBg` / `pillSubtleBg`; text white / neutral300; FULLY rounded (radius 999), padding h10 v2, fontSize 12 w500, NO shadow |
| RoleBadge | Ophthalmologist → strong pill, else subtle pill (was neutral-600/800 — update) |
| Sidebar | bg navy950; logo `Image.asset('assets/images/logo.png')` 36px + 'Optika' 24 w700 (letterSpacing -0.5); active item: `AppDecorations.accentGradient` radius 8 + WHITE accent bar (width 4, height 24, flush left, rounded right end); inactive neutral400; width 256; shadow Color(0x73000000) blur 24 offset (8,0) |
| Mobile top bar / drawer | navy950 bg, bottom border navy800; drawer = sidebar content |
| DetailRow label | `AppText.detailLabel` (13px neutral400, sentence case, NO letterSpacing/uppercase) |
| Preview card | gradient + radius 12 + shadow + `RingDecor` (see below) + Avatar lg + name (24 w700 white) + pill |
| Mobile cards (below expanded 800) | Borderless + elevated, same recipe as the desktop cards: `AppDecorations.cardGradient` + `cardShadow`, radius 12, padding 16; press feedback `mobileCardPressed` (paints over the gradient). Content per entity mirrors the React mobile cards (see web/src/components/*Table.tsx `md:hidden` blocks) |
| ComingSoon | gradient card + RingDecor + navy800 rounded-16 icon tile 80px + title 30 w700 white + subtitle 18 neutral500 |
| Avatar (NEW `lib/widgets/avatar.dart`) | Initials from firstName+lastName. Deterministic color: hash over `"$firstName $lastName"` — `h = (h * 31 + codeUnit) & 0xFFFFFFFF` per char, start h=0 — mod 6 → `[avatarTeal, avatarViolet, avatarAmber, avatarGreen, avatarRose, avatarBlue]`. Squary block: sm 32px radius 8 fontSize 14; lg 64px radius 16 fontSize 24; white w500 text, centered. |
| RingDecor (NEW `lib/widgets/ring_decor.dart`) | CustomPainter port of `web/src/components/CardDecor.tsx`: 16 concentric rings, radii 25..400 step 25, stroke white opacity 0.05, width 1; dashed ring at r==200 (dash 3, gap 9); center dot r=12; anchored bottom-right; fades out toward the left (ShaderMask with a left→right transparent→white gradient, transparent until ~45%). Paint inside a ClipRect sized to the card. |

## Card content per entity (mobile, below expanded)

- Customer: Avatar sm + name (salutation first last, white w500, truncate) +
  "gender, ageGroup" (14 neutral400) + phone1 right (14 neutral300 tabular).
- Consultant: Avatar sm + name + RoleBadge below + fees right (white w500, ₹ formatted en-IN).
- Frame: "brandName modelCode" (white w500) + Pill(category) + "gender, material, shape"
  (14 neutral400); right column: offerPrice (white w500) over mrp (14 neutral500 strikethrough).
- Lens: same as Frame with lensType pill + "material, coating, index.toFixed(2)".
- Price formatting: `₹${value.toLocalString()}` — use the existing `lib/utils/format.dart`
  helper if present, else `toStringAsFixed(0)` with thousands separators matching React's
  `toLocaleString('en-IN')`.

## Wave file assignments

- Wave 1 A (theme/shell): `lib/widgets/app_shell.dart`, `lib/widgets/sidebar.dart`,
  `lib/widgets/coming_soon.dart`, NEW `lib/widgets/ring_decor.dart`.
- Wave 1 B (shared widgets): `lib/widgets/app_button.dart`, `app_search_bar.dart`,
  `add_button.dart`, `app_form_field.dart`, `form_select.dart`, `form_actions.dart`,
  `required_hint.dart`, `derived_description_field.dart`, `async_gate.dart`,
  `form_grid.dart`, `detail_row.dart`, `detail_grid.dart`, `kebab_menu.dart`,
  `role_badge.dart`, NEW `lib/widgets/avatar.dart`, NEW `lib/widgets/pill.dart`
  (generic pill; RoleBadge may compose it).
- Wave 2 C (customer): `lib/screens/customers_page.dart`, `customer_table.dart`,
  `customer_preview_page.dart`, `customer_form_page.dart`.
- Wave 2 D (consultant): `lib/screens/consultants_page.dart`, `consultant_table.dart`,
  `consultant_preview_page.dart`, `consultant_form_page.dart`.
- Wave 3 E (products list): `lib/screens/products_page.dart`, `frame_table.dart`,
  `lens_table.dart`.
- Wave 3 F (products detail/forms): `lib/screens/frame_preview_page.dart`,
  `lens_preview_page.dart`, `frame_form_page.dart`, `lens_form_page.dart`.

## Deliberately out of scope

- Orders (any order-related file) — not ported yet.
- Inter font (React uses Inter via Google Fonts; Flutter keeps its default
  font for now — tracked as a follow-up).
- `lib/debug/marionette_config.dart`, providers, repositories, navigation.

## Accepted deviations (post-review)

- **Form/detail grids keep the container-based 600px collapse** (React uses
  the viewport-based `md:` 768px). The Flutter content area is narrower than
  the viewport (256px sidebar), so a viewport-based check forces cramped
  ~232px columns at 800–1088px viewports; container-based adapts correctly.
- **Preview card padding breakpoint uses `isExpanded` (800)** rather than
  React's `md:` (768) — consistent across all four preview pages.
- **Sidebar items use MouseRegion + GestureDetector** instead of InkWell:
  material_ui's ink highlights render with their alpha ignored after a
  click (translucent hover colors paint opaque).
- **Frame/lens preview cards have no avatar header** — the React reference
  cards contain only CardDecor + the DetailRow grid.
- **Sidebar inactive-item hover** brightens text to neutral-200 like React
  (`hover:text-neutral-200`).
