import 'dart:convert';

import 'package:server/src/handlers/helpers.dart';
import 'package:server/src/postgrest_errors.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

void main() {
  // The raw-body shape postgrest-dart sometimes produces: the whole JSON
  // error body sits in `message` and `code` is null.
  const rawBody =
      '{"code":"23503","details":"Key (id)=(abc) is still referenced from table '
      '\\"orders\\".","hint":null,"message":"update or delete on table '
      '\\"customers\\" violates foreign key constraint"}';

  group('postgrestCode', () {
    test('returns the direct code when parsed', () {
      const e = PostgrestException(message: 'duplicate key', code: '23505');
      expect(postgrestCode(e), '23505');
    });

    test('recovers the code from a raw JSON body in message', () {
      const e = PostgrestException(message: rawBody);
      expect(postgrestCode(e), '23503');
    });

    test('prefers the embedded code over an HTTP-status code field', () {
      // The shape postgrest-dart produces for DELETE failures: code holds
      // the HTTP status, the real Postgres code is inside the raw body.
      const e = PostgrestException(message: rawBody, code: '409');
      expect(postgrestCode(e), '23503');
    });

    test('returns null when no code is recoverable', () {
      const e = PostgrestException(message: 'connection refused');
      expect(postgrestCode(e), isNull);
    });
  });

  group('postgrestMessage', () {
    test('extracts the inner message from a raw JSON body', () {
      const e = PostgrestException(message: rawBody);
      expect(
        postgrestMessage(e),
        'update or delete on table "customers" violates foreign key '
            'constraint',
      );
    });

    test('passes through a plain message', () {
      const e = PostgrestException(message: 'row not found');
      expect(postgrestMessage(e), 'row not found');
    });

    test('never returns a raw JSON body', () {
      const e = PostgrestException(message: '{"code":"23505"}');
      expect(postgrestMessage(e), 'Database request failed');
    });
  });

  group('errorToResponse PostgrestException mapping', () {
    test('FK violation from raw body -> 409 CONFLICT, no raw leak', () async {
      const e = PostgrestException(message: rawBody, code: '409');
      final res = errorToResponse(e);
      expect(res.statusCode, 409);
      final body = jsonDecode(await res.readAsString());
      expect(body['error']['code'], 'CONFLICT');
      expect(body['error']['message'], isNot(contains('23503')));
      expect(body['error']['message'], isNot(contains('"details"')));
    });

    test('unique violation -> 400 VALIDATION_ERROR with clean message',
        () async {
      const e = PostgrestException(
        message: 'duplicate key value violates unique constraint',
        code: '23505',
      );
      final res = errorToResponse(e);
      expect(res.statusCode, 400);
      final body = jsonDecode(await res.readAsString());
      expect(body['error']['code'], 'VALIDATION_ERROR');
      expect(
        body['error']['message'],
        'duplicate key value violates unique constraint',
      );
    });

    test('unknown database error -> 502 with generic message', () async {
      const e = PostgrestException(message: 'connection refused');
      final res = errorToResponse(e);
      expect(res.statusCode, 502);
      final body = jsonDecode(await res.readAsString());
      expect(body['error']['message'], 'Database request failed');
    });
  });
}
