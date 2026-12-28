# Feature: Theme Picker (Settings → Appearance)

Status: **Shipped** (web + Flutter, 4 themes).

## What it does

Settings → Appearance offers four themes, applied instantly and
persisted per device:

| Theme | Character |
|-------|-----------|
| Navy (default) | Deep navy surfaces on OLED black — the original Optika look |
| Monochrome | Pure black/white/gray, zero hue; the accent inverts to a white button with black ink |
| Material Stock | Default Material 3 **light** — purple primary, clean surfaces |
| Cosmic | Deep-space indigo, violet-tinted neutrals, violet→magenta accent |

## Architecture (AGENTS.md Rule 15 — one canonical token home)

- **Single source of truth:** `web/src/index.css` — the `@theme` base
  block (navy default) plus `[data-theme='...']` override blocks
  (navy, monochrome, material, cosmic). Only `--color-*` slots that
  differ from the base are listed per theme; the rest inherit.
- **Web runtime:** Tailwind v4 utilities compile to `var(--color-*)`
  references, so the override blocks re-theme every component without
  touching them. `useThemeStore` (Zustand) persists the choice in
  localStorage (`optika-theme`); `main.tsx` and a pre-paint script in
  `index.html` apply `data-theme` on `<html>` before first paint.
- **Light-theme inversion:** in the material block `--color-white`
  becomes the dark on-surface ink and the neutral scale inverts
  role-for-role, so `text-white`/`bg-white`/white-alpha overlays flip
  to their light counterparts automatically. Semantic tokens
  `--color-on-accent` / `--color-on-avatar` do NOT invert (ink on
  accent buttons and avatar initials stays contrast-correct).
  `[data-theme='navy']` mirrors the base so nested preview swatches
  render true navy inside any active theme.
- **Flutter:** `app/tool/generate_app_tokens.dart` parses the same
  CSS blocks and emits `AppPalette` + 4 presets + getter-based
  `AppColors` into `app/lib/theme/app_tokens.dart` (GENERATED — never
  hand-edit). It fails on navy-block drift or unknown tokens. The
  active palette is switched via `AppColors.current`; `ThemeNotifier`
  (Riverpod) persists with SharedPreferences (`optika-theme`, stored
  as `flutter.optika-theme` on web) and `main()` awaits
  `loadStoredTheme()` before `runApp` so the first frame is already
  themed. Light palettes drive `Brightness.light` in `buildAppTheme`,
  black-alpha overlays, and softened shadows.
- **Regenerate after any token change:**
  `cd app && dart run tool/generate_app_tokens.dart`

## Verification

- Web: build + lint clean; all 4 themes screenshot-verified at 375px
  and 1440px (docs/theme-*.png); persistence across reload verified.
- Flutter: `flutter analyze` clean, 54/54 tests (6 in
  `test/theme_settings_test.dart`); all 4 themes screenshot-verified
  in-browser (docs/fl-theme-*.png, fl-cosmic-*.png, fl-material-*);
  persistence across reload verified (boots straight into the stored
  theme).
