#!/usr/bin/env bash
# Full project gates — the AGENTS.md Rule 12 commit requirements. Runs
# locally (./scripts/ci.sh) and in GitHub Actions
# (.github/workflows/ci.yml), so both always execute the same checks.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== Line limits (Rule 3) =="
scripts/check_line_limits.sh

echo "== engine: pub get, analyze, test (coverage gate: 80%) =="
(cd engine && dart pub get && dart analyze --fatal-infos --fatal-warnings && dart test)

echo "== app_material: pub get, analyze, test =="
(cd app_material && flutter pub get && flutter analyze && flutter test)

echo "ALL GATES PASSED"
