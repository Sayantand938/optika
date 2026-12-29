# Headless agent access (2026-12-30)

The app runs with **no display, phone or emulator** — on Flutter's
headless `flutter-tester` device — with the Marionette bridge active
(debug builds), so an AI agent drives the real UI through the
Marionette MCP tools: screenshots, widget-tree inspection, taps,
typing, scrolling, logs, hot reload.

## Steps

**1. Start the app** (human or agent, as a background process):

    app_material/tool/run_headless.sh

Read the process output for the line:

    A Dart VM Service ... is available at: http://127.0.0.1:PORT/TOKEN=/

Done when: that URI appears (first build takes ~1 minute).

**2. Connect** (agent, in a session that has the Marionette MCP tools
— Vibe: launch with `--agent default`):

    mcp_marionette.connect(
      uri: <the VM service URI>,
      required_ui_libraries: ['material_ui'],
    )

Done when: connect returns `uiIntegrations: configured`.

**3. Drive the UI:**

- `get_interactive_elements` — what is on screen (text, type, bounds).
- `tap {text | key | type}` — press buttons, cards, nav entries.
- `scroll_to {text}` — reach below-fold content first: lazy
  ListViews build on demand, so an unbuilt element cannot be tapped.
- `enter_text` — type into a focused field.
- `take_screenshots` — PNGs straight from the Flutter engine; they
  work with no window at all.
- `get_logs`, `hot_reload` — read errors, pick up code changes.

Done when: the requested flow is verifiably complete on screen
(screenshot or widget tree shows the result).

**4. Stop:** kill the background process (or Ctrl-C if foreground).

Verified loop (2026-12-30): connect → tap Orders → tap ORDER OPT-101
→ scroll_to "Mark Ready" → tap → the status pill flips to Ready.

## Reference

- **Data:** in-memory mock set by default; every restart reseeds.
  Pass `--dart-define=SUPABASE_URL=...`
  `--dart-define=SUPABASE_PUBLISHABLE_KEY=...` to `run_headless.sh`
  for the real backend — the login gate then applies and the agent
  logs in through the UI like a user.
- **Debug builds only:** `main.dart` wires `MarionetteBinding` under
  `kDebugMode`; release builds carry no bridge.
- **No plugin backends on flutter-tester:** WhatsApp/phone links and
  PDF sharing no-op or throw; forms, lists, the order wizard and
  status moves all work.
- **Window:** the tester default size, so the wide layout
  (navigation rail) shows; the compact phone layout needs a device
  run (`flutter run -d <phone>`).
- **Session reports** (step log + screenshots) land in
  `app_material/.marionette/sessions/` (gitignored).
- The bridge itself lives in `lib/debug/marionette_config.dart`
  (`marionette_flutter` + `marionette_material` deps, wired in
  `main.dart`).
