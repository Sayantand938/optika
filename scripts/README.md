# Development gates

Every gate from AGENTS.md Rule 12 is automated in three places that all
run the same checks:

| Where | What runs | When |
|---|---|---|
| `scripts/hooks/pre-commit` | Line limits, `dart analyze` (engine), `flutter analyze` (app) | Every `git commit` |
| `scripts/ci.sh` | Everything above **plus** all test suites and the token-sync check | On demand: `./scripts/ci.sh` |
| `.github/workflows/ci.yml` | `scripts/ci.sh` on ubuntu + stable Flutter | Every push to `main` and every PR (activates on first push to a GitHub remote) |

## One-time setup per clone

Activate the versioned pre-commit hook (no dependencies required):

```bash
git config core.hooksPath scripts/hooks
```

The hook lives in the repo (`scripts/hooks/pre-commit`), so it travels
with every clone — unlike `.git/hooks/`, which git never versions.

## What each gate enforces

- **Line limits** (`scripts/check_line_limits.sh`) — AGENTS.md Rule 3:
  no source file over 300 lines. Generated files are exempt
  (`*.g.dart`, `*.freezed.dart`, `app/lib/theme/app_tokens.dart`).
- **Analyze** — zero issues required in `engine/` (dart analyze with
  `--fatal-infos --fatal-warnings`) and `app/` (flutter analyze).
- **Tests** — `dart test` in engine/, `flutter test` in app/.
- **Token sync** — CI re-runs `app/tool/generate_app_tokens.dart` and
  fails if `app/lib/theme/app_tokens.dart` would change (AGENTS.md
  Rule 15: tokens and the generated file must never drift).

Coverage minimums (AGENTS.md Rule 9) are tracked separately:
engine 80%, app 60%.
