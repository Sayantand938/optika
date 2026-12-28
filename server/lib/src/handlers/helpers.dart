import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:supabase/supabase.dart';

import '../postgrest_errors.dart';

/// JSON response helpers and the error-mapping chain.
///
/// Per AGENTS.md Rule 6: engine throws typed exceptions, the server
/// converts them to JSON error responses. Per Rule 7: success envelope
/// is {"data": ...}, error envelope is {"error": {code, message}}.

Response dataResponse(Object? data, {int status = 200}) => Response(
      status,
      body: jsonEncode({'data': data}),
      headers: {'Content-Type': 'application/json'},
    );

Response errorResponse(int status, String code, String message) => Response(
      status,
      body: jsonEncode(
        {'error': {'code': code, 'message': message}},
      ),
      headers: {'Content-Type': 'application/json'},
    );

/// Reads and decodes a JSON object body or throws [ValidationException].
Future<Map<String, dynamic>> readJsonBody(Request request) async {
  final body = await request.readAsString();
  if (body.trim().isEmpty) {
    throw const ValidationException('Request body is required');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException {
    throw const ValidationException('Request body is not valid JSON');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ValidationException('Request body must be a JSON object');
  }
  return decoded;
}

/// Reads a path parameter, requiring a well-formed UUID.
///
/// Malformed ids are treated as "not found" instead of letting the
/// database raise an invalid-uuid syntax error (which would surface as
/// a 500). Handlers for id routes call this instead of reading
/// `request.params[...]` directly.
String requireUuidParam(Request request, String name) {
  final value = request.params[name];
  if (value == null || !_uuidRegExp.hasMatch(value)) {
    throw NotFoundException('No record found for $name: ${value ?? '(missing)'}');
  }
  return value;
}

/// Reads the `<id>` path parameter (see [requireUuidParam]).
String requireIdParam(Request request) => requireUuidParam(request, 'id');

final _uuidRegExp = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Maps any thrown error to a shelf [Response].
Response errorToResponse(Object error) {
  if (error is ValidationException) {
    return errorResponse(400, 'VALIDATION_ERROR', error.message);
  }
  if (error is NotFoundException) {
    return errorResponse(404, 'NOT_FOUND', error.message);
  }
  if (error is ConflictException) {
    return errorResponse(409, 'CONFLICT', error.message);
  }
  if (error is PostgrestException) {
    final code = postgrestCode(error) ?? '';
    // 23505 = unique violation, 23503 = foreign key violation,
    // other 23xxx = Postgres integrity constraint violations.
    if (code == '23503') {
      return errorResponse(
        409,
        'CONFLICT',
        'This record is still referenced by other data and cannot be '
            'changed or removed',
      );
    }
    if (code.startsWith('23')) {
      return errorResponse(400, 'VALIDATION_ERROR', postgrestMessage(error));
    }
    // Never leak raw database internals to clients (AGENTS.md Rule 6).
    return errorResponse(502, 'DATABASE_ERROR', 'Database request failed');
  }
  return errorResponse(500, 'INTERNAL_ERROR', 'Unexpected server error');
}
