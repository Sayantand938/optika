import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

/// PostgREST interaction helpers for the app-side Supabase repositories:
/// error mapping (AGENTS.md Rule 6 — raw Postgres/PostgREST internals
/// never reach the UI) and search-filter sanitizing.

/// Postgres error code for a [PostgrestException], or null if none.
///
/// postgrest-dart does not always parse the error response body into
/// [PostgrestException.code] — depending on the failing statement, `code`
/// can hold the HTTP status (e.g. '409') while the raw JSON body (with the
/// real Postgres code) sits in [message]. Prefer the code embedded in the
/// body; fall back to the direct field.
String? postgrestCode(PostgrestException e) {
  final embedded = _decodeRawBody(e.message)?['code'];
  if (embedded is String && embedded.isNotEmpty) return embedded;
  final direct = e.code;
  return direct != null && direct.isNotEmpty ? direct : null;
}

/// Human-readable message for a [PostgrestException].
///
/// Never returns the raw response body: when the body is unparseable or
/// has no inner message, falls back to a generic string.
String postgrestMessage(PostgrestException e) {
  final decoded = _decodeRawBody(e.message);
  if (decoded != null) {
    final inner = decoded['message'];
    if (inner is String && inner.isNotEmpty) return inner;
    return 'Database request failed';
  }
  return e.message;
}

/// Rethrows a [PostgrestException] as an engine [ValidationException]
/// with a clean, human-readable message (AGENTS.md Rule 6).
Never rethrowAsValidation(PostgrestException e) =>
    throw ValidationException(postgrestMessage(e));

/// Strips characters that would break the PostgREST or() filter syntax.
String sanitizeSearch(String? search) {
  if (search == null) return '';
  return search.replaceAll(RegExp(r'[%(),\\]'), ' ').trim();
}

Map<String, dynamic>? _decodeRawBody(String message) {
  final raw = message.trim();
  if (!raw.startsWith('{')) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}
