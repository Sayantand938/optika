# Flutter Scaffolder — Coolmouse

A production-ready project scaffolder with a strict architecture: **pure Dart engine**, **Dart shelf server**, **React + Vite + Tailwind frontend**, and **Flutter app** — all wired together with hard rules enforced via `AGENTS.md`.

## What's Inside

```
flutter_scaffolder_coolmouse/
├── AGENTS.md              # 5 hard rules (read this first)
├── engine/                # Pure Dart package (zero Flutter deps)
├── server/                # Dart shelf server (wraps engine, serves web/)
├── web/                   # React + Vite + Tailwind (no engine imports)
└── app/                   # Flutter app (imports engine, one widget per file)
```

## The 5 Hard Rules

1. **Engine is Flutter-free** — pure Dart, zero Flutter dependencies
2. **No engine leaks in frontend** — React never imports engine; API only
3. **300-line max per file** — split files that exceed the limit
4. **One component per file** — Flutter widgets and React components
5. **Feature flow** — engine → server → React → Flutter (never skip steps)

## Quick Start

```bash
# 1. Unzip
unzip flutter_scaffolder_coolmouse.zip -d my_project
cd my_project

# 2. Engine (pure Dart)
cd engine && dart pub get && dart test

# 3. Server (wraps engine + serves React)
cd ../server && dart pub get

# 4. Web (React + Vite + Tailwind)
cd ../web && npm install && npm run build

# 5. Run the full stack
cd ../server && dart run bin/server.dart
# → API:  http://localhost:8080/api/engine
# → Web:  http://localhost:8080/

# 6. Flutter app (separate)
cd ../app && flutter pub get && flutter run
```

## Feature Development Flow

Every feature follows this strict order:

```
DEFINE → ENGINE → SERVER → REACT → FLUTTER
```

1. **Define** — Write a spec
2. **Engine** — Pure Dart logic + tests
3. **Server** — Expose as JSON API
4. **React** — Design the UI (reference design)
5. **Flutter** — Port the React design

## Optional: Supabase Persistence

Both lanes run without a database by default (in-memory implementations of the
engine contracts). To add real persistence later, follow **Rule 16** in the
scaffold's `AGENTS.md`: the engine stays pure, the server implements the engine
contracts against Supabase with the service_role key (React lane), and the
Flutter app implements the same contracts itself with the publishable key via
`--dart-define` (Flutter lane) — with in-memory fallback when unconfigured.

## Requirements

- Dart SDK ^3.14.3
- Flutter SDK (for `app/`)
- Node.js (for `web/`)
