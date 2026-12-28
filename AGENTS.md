# AGENTS.md — Optika Project Rules

This file defines **hard rules** for the Optika project. These are not suggestions — they are constraints that must be enforced in every change, review, and commit.

---

## Architecture: Two Lanes to the Engine

The engine is reached through **two separate lanes** — never mix them:

- **React lane:** `web/` → HTTP → `server/` → `engine/` contracts → Supabase. The React frontend never imports the engine and never touches Supabase directly; the server's JSON API is its only contract with the engine, and the service_role key lives server-side only.
- **Flutter lane:** `app/` → direct import → `engine/`. The Flutter app imports the engine as a path dependency and **never calls the optika server's HTTP API**. Persistence lives in app-side implementations of the engine repository contracts that talk **directly to Supabase** (publishable key injected via `--dart-define=SUPABASE_URL` / `--dart-define=SUPABASE_PUBLISHABLE_KEY`, see `app/lib/config/supabase_config.dart`); without that config the repository providers fall back to in-memory implementations (tests, design-time runs). Never embed the service_role key in the app.

In short: **React + server, Flutter + engine.**

---

## 1. Engine Must Be Flutter-Free

The `engine/` package is a **pure Dart** package. It must have **zero Flutter dependencies**.

- **No** `flutter` SDK imports in any `engine/` file.
- **No** `flutter:` entries in `engine/pubspec.yaml` dependencies.
- **No** Flutter-specific types (`BuildContext`, `Widget`, `State`, etc.) anywhere in `engine/`.
- The engine must compile and test with `dart test` alone — no Flutter tooling required.

**Rationale:** The engine is shared across Flutter app, Dart server, and potentially other targets. Keeping it pure Dart ensures portability and fast iteration.

**Enforcement:**
- `engine/pubspec.yaml` must not contain `flutter:` under `dependencies:`.
- `dart analyze` in `engine/` must pass with zero Flutter-related warnings.
- CI must run `dart test` in `engine/` without Flutter installed.

---

## 2. No Engine Leaks in Frontend

The `web/` (React) frontend must **never** import, reference, or depend on the `engine/` package directly. All of the React frontend's engine communication goes through the `server/` API layer. (This rule scopes to `web/` only — the Flutter app is the other lane: it imports the engine directly and never calls the server. See "Architecture: Two Lanes" above.)

- **No** imports of `engine/` in any `web/` source file.
- **No** shared Dart types crossing the wire — the server exposes JSON APIs only.
- The frontend only knows about HTTP endpoints (`/api/engine`, etc.), never Dart classes.

**Rationale:** The frontend is TypeScript/React. The engine is Dart. They are separate runtimes. The server is the only bridge.

**Enforcement:**
- `web/package.json` must not list `engine` as a dependency.
- PR reviews must reject any `web/` file that references Dart engine types.
- The server API is the **only** contract between the React frontend and the engine.

---

## 3. File Size Limit: 300 Lines Maximum

**No file in the project may exceed 300 lines** (including blank lines and comments).

- Applies to **all** source files: `.dart`, `.tsx`, `.ts`, `.css`, `.yaml`, etc.
- Applies to `lib/`, `bin/`, `src/`, `test/` — everywhere.
- If a file approaches 300 lines, it must be split into smaller, focused modules.

**Rationale:** Large files are hard to read, review, and maintain. Small files force clear separation of concerns.

**Enforcement:**
- Pre-commit hook (or CI check) must fail if any source file exceeds 300 lines.
- Code reviews must flag files near the limit and require splitting.

**Exception:** Generated files (e.g., `*.g.dart`, `*.freezed.dart`) are exempt.

---

## 4. One Component Per File (Flutter + React)

Both the Flutter app (`app/`) and the React frontend (`web/`) follow the **one component per file** rule.

### Flutter (`app/`)
- One `StatelessWidget` or `StatefulWidget` class per `.dart` file.
- The file name must match the widget name (e.g., `HomePage` → `home_page.dart`).
- Private helper widgets used only by a single parent may live in the same file **only if** the total stays under 300 lines and the helper is genuinely private.

### React (`web/`)
- One React component (function or class) per `.tsx` file.
- The file name must match the component name (e.g., `HomePage` → `HomePage.tsx`).
- Private helper components used only by a single parent may live in the same file **only if** the total stays under 300 lines and the helper is genuinely private and not exported.
- Custom hooks, utilities, and types may share a file **only if** they are tightly coupled to the component and the file stays under 300 lines.

**Rationale:** One component per file makes navigation, testing, and reuse trivial. It prevents "god files" that accumulate unrelated UI.

**Enforcement:**
- PR reviews must reject files containing multiple public component/widget classes.
- `flutter analyze` with custom lint rules (if configured) should flag violations.
- ESLint rules (if configured) should flag multiple component exports per file.

---

## 5. Feature Development Flow

Every feature follows this **strict sequential order**:

```
1. DEFINE   → 2. ENGINE  → 3. SERVER  → 4. REACT  → 5. FLUTTER
   feature      implement    expose API    design UI    port design
```

### Step-by-Step

1. **Define the feature** — Write a clear spec: what it does, inputs, outputs, edge cases.
2. **Implement in `engine/`** — Pure Dart logic. No UI, no Flutter, no server concerns. Write tests.
3. **Prepare `server/`** — Expose the engine capability as JSON API endpoints. The server is the only bridge between the engine and the React frontend (the Flutter app imports the engine directly and never calls these endpoints).
4. **Design in `web/` (React)** — Build the UI first in React. This is the **reference design**. Iterate quickly with Vite HMR.
5. **Port to `app/` (Flutter)** — Replicate the React design in Flutter. The React implementation is the source of truth for layout, spacing, colors, and interactions.

### Rules

- **Never skip a step.** No Flutter code before the React design exists. No React code before the server API exists. No server code before the engine logic exists.
- **React is the design reference.** When porting to Flutter, match the React implementation — same layout, same spacing, same visual hierarchy.
- **Engine first, always.** Business logic lives in `engine/`. Server and frontends are thin wrappers.
- **One feature at a time.** Complete the full chain (engine → server → React → Flutter) before starting the next feature.
- **Two lanes, one design reference.** The server step exists for the React lane (`web/` calls the server). The Flutter lane imports the engine directly and never interacts with the server — but it still ports the React design, so the step order is unchanged.

**Rationale:** This order ensures business logic is solid before any UI is built, the API contract is stable before frontends consume it, and the React design serves as a single source of truth for both frontends.

---

## 6. Error Handling Chain

Errors propagate in one direction only, along each lane: **engine → server → `web/` (React)** and **engine → `app/` (Flutter, direct import)**. Never the reverse.

### Engine (`engine/`)
- Throw typed exceptions (e.g., `EngineException`, `ValidationException`).
- Never catch and swallow — let errors bubble up.
- Error messages must be human-readable and actionable.

### Server (`server/`)
- Catch engine exceptions and convert to JSON error responses.
- Standard error format:
  ```json
  { "error": { "code": "VALIDATION_ERROR", "message": "Input must be positive" } }
  ```
- HTTP status codes: `400` for client errors, `500` for engine/unexpected errors.
- Never expose stack traces or internal Dart types in responses.

### Frontend (`web/` + `app/`)
- Display user-friendly messages: `web/` from the server's `message` field, `app/` from the engine exception's message (it never calls the server).
- Never show raw error codes or technical details to end users.
- Log full errors internally for debugging.

**Rationale:** A consistent error chain means errors are handled at the right layer, frontends get clean messages, and debugging is straightforward.

---

## 7. API Design & Versioning

All server endpoints follow strict conventions. These endpoints are consumed by the React frontend only — the Flutter app never calls the server.

### URL Structure
- Always prefix with `/api/v1/` (e.g., `/api/v1/engine`, `/api/v1/calculate`).
- Use plural nouns for resources: `/api/v1/calculations`, not `/api/v1/calculate`.
- Use HTTP methods correctly: `GET` (read), `POST` (create), `PUT` (replace), `PATCH` (update), `DELETE` (remove).

### Request/Response
- All bodies are JSON. `Content-Type: application/json` required.
- Response envelope for success:
  ```json
  { "data": { ... } }
  ```
- Response envelope for errors (see Rule 6).

### Versioning
- Breaking changes require a new version: `/api/v2/`.
- Old versions must be supported for at least one release cycle.
- Non-breaking additions (new fields, new endpoints) stay in the same version.

**Rationale:** Consistent API design means frontends can rely on predictable patterns. Versioning prevents breaking changes from silently breaking clients.

---

## 8. State Management

### Flutter (`app/`)
- Use **Riverpod** for all state management. No `setState` for shared/business state.
- `StatefulWidget` + `setState` is acceptable **only** for ephemeral UI state (e.g., animation controllers, text field focus).
- Providers live in their own files (one provider per file, follows Rule 4).

### React (`web/`)
- Use **Zustand** for global/shared state. No prop drilling beyond 2 levels.
- `useState` is acceptable for component-local UI state only.
- Stores live in `src/stores/` — one store per file.

**Rationale:** Predictable state management prevents spaghetti updates and makes debugging tractable as the app grows.

---

## 9. Test Coverage Minimums

| Package | Minimum Coverage | Enforcement |
|---------|-----------------|-------------|
| `engine/` | **80%** | CI fails below threshold |
| `server/` | **70%** | CI fails below threshold |
| `app/` | **60%** | CI warns below threshold |
| `web/` | **60%** | CI warns below threshold |

- All public engine APIs **must** have tests.
- All server endpoints **must** have integration tests.
- Test files mirror source structure: `lib/src/foo.dart` → `test/src/foo_test.dart`.

**Rationale:** The engine is the core — it needs the highest coverage. Server and frontends have slightly lower bars but still enforce quality.

---

## 10. Naming Conventions

### Files & Directories
| Type | Convention | Example |
|------|-----------|---------|
| Dart files | `snake_case` | `engine_base.dart` |
| React components | `PascalCase` | `HomePage.tsx` |
| React hooks | `camelCase` starting with `use` | `useEngine.ts` |
| React stores | `camelCase` starting with `use` | `useEngineStore.ts` |
| Directories | `snake_case` (Dart) / `camelCase` (web) | `lib/src/`, `src/components/` |
| Test files (Dart) | `snake_case` + `_test` | `engine_base_test.dart` |
| Test files (web) | `PascalCase` + `.test` | `HomePage.test.tsx` |

### Code Identifiers
| Type | Dart | TypeScript |
|------|------|-----------|
| Classes | `PascalCase` | `PascalCase` |
| Variables | `camelCase` | `camelCase` |
| Constants | `camelCase` | `camelCase` or `SCREAMING_SNAKE_CASE` |
| Private members | `_camelCase` | `camelCase` (use TS `private`) |
| Enums | `PascalCase` values | `PascalCase` values |

**Rationale:** Consistent naming reduces cognitive load and makes code reviews faster.

---

## 11. Import Ordering

Imports must be grouped and ordered consistently.

### Dart
```dart
// 1. Dart SDK imports
import 'dart:io';
import 'dart:convert';

// 2. Package imports
import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';

// 3. Relative imports
import 'src/engine_base.dart';
```

### TypeScript / React
```typescript
// 1. React / framework imports
import { useState } from 'react'

// 2. Third-party packages
import { create } from 'zustand'

// 3. Local absolute imports (via @/ alias)
import { Engine } from '@/types'

// 4. Relative imports
import './App.css'
```

- Groups separated by a single blank line.
- Within each group, imports are alphabetized.

**Rationale:** Consistent import ordering makes diffs cleaner and helps identify dependencies at a glance.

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

**Scopes:** `engine`, `server`, `web`, `app`, `ci`

Examples:
- `feat(engine): add vector multiplication`
- `fix(server): handle null response body`
- `test(web): add HomePage component tests`

### Branch Naming
- `feat/short-description` — new features
- `fix/short-description` — bug fixes
- `refactor/short-description` — refactoring
- `chore/short-description` — maintenance

### PR Requirements
Every PR must pass:
- [ ] `dart analyze` in `engine/` and `server/` — zero issues
- [ ] `flutter analyze` in `app/` — zero issues
- [ ] `npm run build` in `web/` — succeeds
- [ ] `dart test` in `engine/` and `server/` — all pass
- [ ] `npm test` in `web/` — all pass
- [ ] No file exceeds 300 lines (Rule 3)
- [ ] AGENTS.md rules followed

**Rationale:** Conventional commits enable automated changelogs. Branch naming and PR checks catch issues before merge.

---

## 13. Environment & Dependencies

### Environment Variables
- Never commit `.env` files. Use `.env.example` as a template.
- All env vars must be documented in `.env.example` with descriptions.
- Server reads `PORT` (default `8080`) and `WEB_DIST` (default `../web/dist`).

### Adding Dependencies

**Engine (`engine/`):**
- Pure Dart packages only. No Flutter, no UI libraries.
- Run `dart pub add <package>` from `engine/`.

**Server (`server/`):**
- Add via `dart pub add <package>` from `server/`.
- Engine is added as a path dependency (already configured).

**Web (`web/`):**
- Add via `npm install <package>` from `web/`.
- Dev dependencies via `npm install -D <package>`.

**App (`app/`):**
- Add via `flutter pub add <package>` from `app/`.
- Engine is added as a path dependency (already configured).
- The app never calls the optika server — it implements the engine repository contracts directly (Supabase-backed via the publishable key, or in-memory).

### Updating Dependencies
- Update one sub-project at a time.
- Run full test suite after each update.
- Never mix dependency updates with feature work in the same PR.

**Rationale:** Isolated dependency changes make rollbacks safe and regressions easy to trace.

---

## 14. Products Are a Catalogue, Not Inventory

`Frame` and `Lens` are **catalogue entries**, not stock items.

- **No quantity, stock, or inventory fields** on products — in the engine, the database, the API, or any UI.
- Products have **infinite availability**: an order that references a product never checks, decrements, or reserves stock.
- We create and maintain products (brand, model, specs) — we do not track how many exist.
- Any future stock-like concept (e.g., supplier availability) must be modeled as a **separate feature**, never as fields on `Frame`/`Lens`.

**Rationale:** The optical center sells catalogue items made to order; treating products as inventory would introduce false constraints (stock checks, decrements) into every order flow.

**Enforcement:**
- PR reviews must reject any `quantity`/`stock`/`inventory` field on product models, tables, or API payloads.
- Order features reference products by id only.

---

## 15. Design Tokens Have One Canonical Home

Design tokens (colors, text sizes) live in **exactly one machine-readable location**: the `@theme` block of `web/src/index.css` (Tailwind v4 CSS-first config). React is the design reference (Rule 5), so tokens are authored there — never hand-copied into Flutter.

- **Never hand-port token values to Flutter.** `app/lib/theme/app_tokens.dart` is **generated** from the `@theme` block by `app/tool/generate_app_tokens.dart`. After changing any token, regenerate:
  ```bash
  cd app && dart run tool/generate_app_tokens.dart
  ```
- `app/lib/theme/app_theme.dart` imports and re-exports the generated file, so widgets keep importing `app_theme.dart` — token changes never touch widget code.
- Where tokens overlap the Tailwind default palette, values must match it exactly (e.g. `--color-neutral-900: #171717`) so existing utility classes render unchanged.
- New scales use semantic names that do not collide with Tailwind defaults (e.g. `--text-caption`, not `--text-xs`).
- The generated file carries a `GENERATED CODE - DO NOT EDIT` header and is exempt from the 300-line rule (Rule 3).

**Rationale:** Hand-ported constants drift silently — a color changed in React stays stale in Flutter until someone catches it in a screenshot diff. One token source plus a generator turns the Flutter theme into a build artifact of the React design, making Rule 5 step 5 (port to Flutter) mechanical.

**Enforcement:**
- PR reviews must reject hand-edited values in `app/lib/theme/app_tokens.dart` and new hardcoded `Color(0x...)` literals outside the generated file.
- CI should re-run the generator and fail if `app_tokens.dart` would change (tokens and generated file out of sync).

---

## Project Structure Reference

```
optika/
├── engine/          # Pure Dart — no Flutter, no UI
├── app/             # Flutter app — engine contracts + Supabase direct, never the optika server
├── server/          # Dart shelf — wraps engine, serves web/ (React's only engine access)
└── web/             # React + Vite + Tailwind — NO engine imports, talks to server only
```

---

## Summary Table

| Rule | Applies To | Hard Constraint |
|------|-----------|-----------------|
| Flutter-free engine | `engine/` | Zero Flutter imports or deps |
| No engine leaks | `web/` | No direct engine references; API only |
| Two lanes | `app/` + `web/` | React → server → engine → Supabase; Flutter → engine contracts → Supabase direct, never the optika server |
| 300-line max | All source files | Hard limit, split if exceeded |
| One component per file | `app/` + `web/` | One public widget/component class per file |
| Feature flow | All features | engine → server → React → Flutter (never skip steps) |
| Error handling | All layers | engine throws → server converts → frontend displays |
| API versioning | `server/` | `/api/v1/` prefix, JSON envelope, semantic versions |
| State management | `app/` + `web/` | Riverpod (Flutter), Zustand (React) |
| Test coverage | All packages | engine 80%, server 70%, app/web 60% |
| Naming conventions | All code | snake_case files (Dart), PascalCase components (React) |
| Import ordering | All code | SDK → package → relative, grouped + alphabetized |
| Git workflow | All commits | Conventional commits, branch naming, PR checks |
| Environment & deps | All packages | No .env commits, isolated dependency updates |
| Products = catalogue | All layers | No quantity/stock fields on Frame/Lens; infinite availability |
| Design tokens | `web/` + `app/` | One canonical `@theme` source in `web/src/index.css`; Flutter constants generated, never hand-ported |

---

*These rules are binding. When in doubt, split the file, remove the dependency, or route through the server.*
