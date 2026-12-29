#!/usr/bin/env bash
# Runs the Optika app HEADLESSLY — no display, no phone, no emulator —
# with the Marionette agent bridge active, so AI agents can drive the
# real UI through the Marionette MCP tools.
#
# Full guide: docs/features/headless_agent_access.md
#
# Usage:
#   app_material/tool/run_headless.sh [--dart-define=KEY=VALUE ...]
#
# The script stays in the foreground; run it as a background process
# and read its output. Stop with Ctrl-C or by killing the process.
# Data is the in-memory mock set unless Supabase --dart-defines are
# passed (then the login gate applies and agents log in via the UI).

set -euo pipefail

cd "$(dirname "$0")/.."

echo "Starting Optika headlessly (flutter-tester device, debug mode)."
echo "Watch the output for:"
echo "  A Dart VM Service ... is available at: http://127.0.0.1:PORT/TOKEN=/"
echo "Agents connect with:"
echo "  mcp_marionette.connect(uri=<that URI>, required_ui_libraries=['material_ui'])"
echo

exec flutter run -d flutter-tester --debug "$@"
