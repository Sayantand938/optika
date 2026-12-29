# AGENTS.md — Optika Project Rules

This file defines **hard rules** for the Optika project. These are not
suggestions — they are constraints that must be enforced in every
change, review, and commit.

> Rule numbers are stable identifiers referenced in code comments.
> Retired rules are omitted without renumbering the survivors.

---

## Architecture: Engine + App

The project is two packages plus migrations:

- **`engine/`** — pure Dart package. All business logic, domain models,
  and repository contracts. Zero Flutter dependencies.
- **`app/`** — Flutter app. Imports the engine as a path dependency and
  implements the engine's repository contracts against **Supabase
  directly** (publishable key injected via `--dart-define=SUPABASE_URL`
  / `--dart-define=SUPABASE_PUBLISHABLE_KEY`, see
  `app/lib/config/supabase_config.dart`; without that config the
  repository providers fall back to in-memory implementations for
  tests and design-time runs). Never embed the service_role key in
  the app.
- **`supabase/`** — database migrations only.

In short: **Flutter app → engine contracts → Supabase direct.**

---

## 1. Engine Must Be Flutter-Free

The `engine/` package is a **pure Dart** package. It must have **zero
Flutter dependencies**.

- **No** `flutter` SDK imports in any `engine/` file.
- **No** `flutter:` entries in `engine/pubspec.yaml` dependencies.
- **No** Flutter-specific types (`BuildContext`, `Widget`, `State`,
  etc.) anywhere in `engine/`.
- The engine must compile and test with `dart test` alone — no Flutter
  tooling required.

**Rationale:** The engine is shared across targets and keeps business
logic portable and fast to iterate.

**Enforcement:**
- `engine/pubspec.yaml` must not contain `flutter:` under
  `dependencies:`.
- `dart analyze` in `engine/` must pass with zero issues.
- CI runs `dart test` in `engine/` without Flutter installed.

---

## 3. File Size Limit: 300 Lines Maximum

**No file in the project may exceed 300 lines** (including blank lines
and comments).

- Applies to **all** source files: `.dart`, `.css`, `.yaml`, `.sh`,
  `.sql`, etc.
- Applies to `lib/`, `bin/`, `tool/`, `test/` — everywhere.
- If a file approaches 300 lines, it must be split into smaller,
  focused modules.

**Rationale:** Large files are hard to read, review, and maintain.
Small files force clear separation of concerns.

**Enforcement:**
- `scripts/check_line_limits.sh` (run by the pre-commit hook and CI)
  fails if any source file exceeds 300 lines.
- Code reviews must flag files near the limit and require splitting.

**Exception:** Generated files (e.g. `*.g.dart`, `*.freezed.dart`,
`app/lib/theme/app_tokens.dart`) are exempt.

---

## 4. One Widget Per File (Flutter)

- One `StatelessWidget` or `StatefulWidget` class per `.dart` file.
- The file name must match the widget name in `snake_case`
  (e.g. `HomePage` → `home_page.dart`).
- Private helper widgets used only by a single parent may live in the
  same file **only if** the total stays under 300 lines and the helper
  is genuinely private.
- Providers live in their own files (one provider per file).

**Rationale:** One widget per file makes navigation, testing, and reuse
trivial. It prevents "god files" that accumulate unrelated UI.

**Enforcement:**
- PR reviews must reject files containing multiple public widget
  classes.

---

## 5. Feature Development Flow

Every feature follows this **strict sequential order**:

```
1. DEFINE   → 2. ENGINE  → 3. APP
   feature      implement    build UI
```

### Step-by-Step

1. **Define the feature** — Write a clear spec: what it does, inputs,
   outputs, edge cases.
2. **Implement in `engine/`** — Pure Dart logic. No UI. Write tests.
3. **Build in `app/`** — Flutter UI on top of the engine contracts,
   Riverpod for state, widget tests.

### Rules

- **Never skip a step.** No app UI before the engine logic exists.
- **Engine first, always.** Business logic lives in `engine/`. The app
  is a thin wrapper over the engine contracts.
- **One feature at a time.** Complete the full chain
  (engine → app) before starting the next feature.
- **Design tokens are the design reference** (Rule 15) — visual
  consistency comes from the generated token file, never from
  hand-copied values.

**Rationale:** This order ensures business logic is solid before any UI
is built and the app stays a thin, testable wrapper.

---

## 6. Error Handling Chain

Errors propagate in one direction only: **engine → app**. Never the
reverse.

### Engine (`engine/`)
- Throw typed exceptions (e.g. `EngineException`,
  `ValidationException`, `NotFoundException`).
- Never catch and swallow — let errors bubble up.
- Error messages must be human-readable and actionable.

### App (`app/`)
- Display user-friendly messages: the engine exception's `message` or
  a clean fallback string.
- Never show raw error codes or technical details to end users.
- Log full errors internally for debugging via `dart:developer`
  **with stack trace** — log at the source (provider / repository
  catch blocks, once per failure), not inside build methods.

**Rationale:** A consistent error chain means errors are handled at
the right layer, users get clean messages, and debugging is
straightforward.

---

## 8. State Management

- Use **Riverpod** for all state management. No `setState` for
  shared/business state.
- `StatefulWidget` + `setState` is acceptable **only** for ephemeral
  UI state (e.g. animation controllers, text field focus).
- Providers live in their own files (one provider per file).

**Rationale:** Predictable state management prevents spaghetti updates
and makes debugging tractable as the app grows.

---

## 9. Test Coverage Minimums

| Package | Minimum Coverage | Enforcement |
|---------|-----------------|-------------|
| `engine/` | **80%** | CI fails below threshold |
| `app/` | **60%** | CI warns below threshold |

- All public engine APIs **must** have tests.
- Test files mirror source structure where practical:
  `lib/src/foo.dart` → `test/src/foo_test.dart` (app tests live flat
  in `app/test/`).

**Rationale:** The engine is the core — it needs the highest coverage.

---

## 10. Naming Conventions

### Files & Directories
| Type | Convention | Example |
|------|-----------|---------|
| Dart files | `snake_case` | `engine_base.dart` |
| Directories | `snake_case` | `lib/src/` |
| Test files | `snake_case` + `_test` | `engine_base_test.dart` |

### Code Identifiers
| Type | Convention |
|------|-----------|
| Classes | `PascalCase` |
| Variables | `camelCase` |
| Constants | `camelCase` or `SCREAMING_SNAKE_CASE` |
| Private members | `_camelCase` |
| Enums | `PascalCase` values |

**Rationale:** Consistent naming reduces cognitive load and makes code
reviews faster.

---

## 11. Import Ordering

Imports must be grouped and ordered consistently:

```dart
// 1. Dart SDK imports
import 'dart:io';
import 'dart:convert';

// 2. Package imports
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 3. Relative imports
import 'src/engine_base.dart';
```

- Groups separated by a single blank line.
- Within each group, imports are alphabetized.
- App `lib/` files use relative imports; `test/` files use
  `package:app/...` imports.

**Rationale:** Consistent import ordering makes diffs cleaner and helps
identify dependencies at a glance.

---

## 12. Git Workflow

### Commit Messages (Conventional Commits)
Format: `<type>(<scope>): <description>`

| Type | Usage |
|------|-------|
| `feat` | New feature |
| `fix` | Bug fix |
| `refactor` | Code change that neither fixes nor adds |
| `test` | Adding or updating tests |
| `docs` | Documentation only |
| `chore` | Build, CI, dependencies |

**Scopes:** `engine`, `app`, `ci`, `repo`

Examples:
- `feat(engine): add vector multiplication`
- `fix(app): handle null response body`
- `test(app): add HomePage widget tests`

### Branch Naming
- `feat/short-description` — new features
- `fix/short-description` — bug fixes
- `refactor/short-description` — refactoring
- `chore/short-description` — maintenance

### Commit Requirements
Every commit must pass (pre-commit hook `scripts/hooks/pre-commit`;
full gates `scripts/ci.sh`):
- [ ] `dart analyze` in `engine/` — zero issues
- [ ] `flutter analyze` in `app/` — zero issues
- [ ] `dart test` in `engine/` — all pass
- [ ] `flutter test` in `app/` — all pass
- [ ] No file exceeds 300 lines (Rule 3)
- [ ] AGENTS.md rules followed

**Rationale:** Conventional commits enable automated changelogs;
branch naming and gates catch issues before they land.

---

## 13. Environment & Dependencies

### Environment Variables
- Never commit `.env` files.
- App Supabase config is injected at build/run time:
  `--dart-define=SUPABASE_URL` and
  `--dart-define=SUPABASE_PUBLISHABLE_KEY` (see
  `app/lib/config/supabase_config.dart`).
- **Publishable key only** — the service_role key must never enter
  the app or any client-side artifact.

### Adding Dependencies

**Engine (`engine/`):**
- Pure Dart packages only. No Flutter, no UI libraries.
- Run `dart pub add <package>` from `engine/`.

**App (`app/`):**
- Add via `flutter pub add <package>` from `app/`.
- Engine is added as a path dependency (already configured).

### Updating Dependencies
- Update one package at a time.
- Run the full gates (`scripts/ci.sh`) after each update.
- Never mix dependency updates with feature work in the same commit.

**Rationale:** Isolated dependency changes make rollbacks safe and
regressions easy to trace.

---

## 14. Lenses Are a Catalogue, Not Inventory; Frames Are Order-Line Data

`Lens` is a **catalogue entry**, not a stock item. `Frame` is **not**
a catalogue entry at all — frame details are typed directly into the
order wizard and each frame order line embeds a `FrameSnapshot`.

- **No quantity, stock, or inventory fields** on lenses — in the
  engine, the database, or any UI. (Quantity lives on the order line,
  never on the product.)
- Lenses have **infinite availability**: an order that references a
  lens never checks, decrements, or reserves stock.
- We create and maintain lenses (brand, model, specs) — we do not
  track how many exist.
- Any future stock-like concept (e.g. supplier availability) must be
  modeled as a **separate feature**, never as fields on `Lens`.
- **Frame order lines never reference a catalogue product**: they
  carry a `FrameSnapshot` (brand, model, size, category, gender,
  material, shape, color, warranty, prices, description) embedded on
  the line. Lens lines reference the catalogue by `productId` only.
  The `OrderItemDraft` invariant (frame line = snapshot + null
  productId; lens line = productId + null frame) is enforced in
  `OrderItemDraft.validate()` and by the DB CHECK
  `order_items_line_shape_check`.

**Rationale:** The optical center sells made-to-order eyewear; treating
products as inventory would introduce false constraints (stock checks,
decrements) into every order flow. Frames are bespoke per order — the
client types the exact frame sold — so they are historical line data,
not catalogue rows.

**Enforcement:**
- PR reviews must reject any `quantity`/`stock`/`inventory` field on
  lens models, tables, or payloads.
- PR reviews must reject any frame catalogue table, repository, or
  product-id reference on frame order lines.

---

## 15. Design Tokens Have One Canonical Home

Design tokens (colors, text sizes) live in **exactly one
machine-readable location**: **`app/tool/design_tokens.css`** — the
`@theme` base block plus `[data-theme='...']` override blocks (navy
default, monochrome, material, cosmic).

- **`app/lib/theme/app_tokens.dart` is GENERATED** from that file by
  `app/tool/generate_app_tokens.dart`. After changing any token,
  regenerate:
  ```bash
  cd app && dart run tool/generate_app_tokens.dart
  ```
- `app/lib/theme/app_theme.dart` imports and re-exports the generated
  file, so widgets keep importing `app_theme.dart` — token changes
  never touch widget code.
- **Never hand-edit the generated file** (it carries a
  `GENERATED CODE - DO NOT EDIT` header and is exempt from the
  300-line rule, Rule 3).
- **Never hardcode `Color(0x...)` literals** outside the generated
  file — widgets read tokens via `AppColors` / `AppFontSizes` /
  `AppDecorations`.
- Token values are 6-digit hex colors and `<number>px` text sizes
  (generator requirements). The `[data-theme='navy']` block must
  mirror the `@theme` base exactly — the generator fails on drift.
- `AppColors` / `AppText` members are theme-aware **getters, not
  consts** — never write `const` on anything referencing them, and
  never use them as default parameter values.

**Rationale:** One token source plus a generator turns the app theme
into a build artifact of the design, so colors and text sizes can
never drift between screens.

**Enforcement:**
- PR reviews must reject hand-edited values in
  `app/lib/theme/app_tokens.dart` and new hardcoded `Color(0x...)`
  literals outside the generated file.
- CI re-runs the generator and fails if `app_tokens.dart` would
  change (tokens and generated file out of sync).

---

## Project Structure Reference

```
optika/
├── engine/          # Pure Dart — models, logic, repository contracts
├── app/             # Flutter app — engine contracts + Supabase direct
├── app_material/    # M3 rebuild (stock widgets/themes only) — replaces app/ when complete; see its AGENTS.md
├── supabase/        # Database migrations
├── scripts/         # Gates: pre-commit hook, ci.sh, line-limit check
└── docs/            # Feature docs and coordination
```

---

## Summary Table

| Rule | Applies To | Hard Constraint |
|------|-----------|-----------------|
| Flutter-free engine | `engine/` | Zero Flutter imports or deps |
| 300-line max | All source files | Hard limit, split if exceeded |
| One widget per file | `app/` | One public widget class per file |
| Feature flow | All features | engine → app (never skip steps) |
| Error handling | All layers | engine throws → app displays + logs |
| State management | `app/` | Riverpod |
| Test coverage | All packages | engine 80%, app 60% |
| Naming conventions | All code | snake_case files, PascalCase classes |
| Import ordering | All code | SDK → package → relative, grouped |
| Git workflow | All commits | Conventional commits, gates |
| Environment & deps | All packages | No .env commits; publishable key only |
| Products = catalogue | All layers | No stock fields on Lens; frames are order-line snapshots |
| Design tokens | `app/` | One canonical source; generated, never hand-edited |

---

*These rules are binding. When in doubt, split the file, remove the
dependency, or push the logic down into the engine.*
