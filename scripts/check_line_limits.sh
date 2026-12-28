#!/usr/bin/env bash
# AGENTS.md Rule 3: no source file may exceed 300 lines (blank lines and
# comments count). Generated files are exempt: *.g.dart, *.freezed.dart,
# and app/lib/theme/app_tokens.dart (carries a GENERATED CODE header).
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
while IFS= read -r f; do
  lines=$(wc -l < "$f")
  if [ "$lines" -gt 300 ]; then
    echo "LINE LIMIT: $f has $lines lines (max 300 — AGENTS.md Rule 3)"
    fail=1
  fi
done < <(find engine app server web supabase scripts \
  -type f \( -name '*.dart' -o -name '*.ts' -o -name '*.tsx' -o -name '*.css' \
             -o -name '*.yaml' -o -name '*.yml' -o -name '*.sh' -o -name '*.sql' \) \
  -not -path '*/node_modules/*' -not -path '*/build/*' -not -path '*/dist/*' \
  -not -path '*/.dart_tool/*' \
  -not -name '*.g.dart' -not -name '*.freezed.dart' \
  -not -path 'app/lib/theme/app_tokens.dart' 2>/dev/null)

if [ "$fail" -ne 0 ]; then
  echo "Split the files above (AGENTS.md Rule 3)."
  exit 1
fi
echo "Line-limit check passed (<= 300 lines; generated files exempt)."
