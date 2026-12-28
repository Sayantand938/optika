import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:server/src/handlers/dropdown_option_handlers.dart';
import 'package:test/test.dart';

import 'fake_dropdown_option_repository.dart';

void main() {
  late FakeDropdownOptionRepository repo;
  late DropdownOptionHandlers handlers;

  setUp(() {
    repo = FakeDropdownOptionRepository();
    handlers = DropdownOptionHandlers(repo);
  });

  Request request(
    String method,
    String path, {
    String? key,
    Map<String, String>? query,
    Object? body,
  }) {
    final uri = Uri.parse('http://test$path').replace(
      queryParameters: query,
    );
    return Request(
      method,
      uri,
      context: {
        if (key != null) 'shelf_router/params': {'key': key},
      },
      body: body,
    );
  }

  group('GET /api/v1/dropdown-options', () {
    test('lists all 15 dropdowns with display names and labels', () async {
      final res = await handlers.list(
        request('GET', '/api/v1/dropdown-options'),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'] as List;
      expect(data, hasLength(15));
      final salutation = data.firstWhere((g) => g['key'] == 'salutation');
      expect(salutation['displayName'], 'Salutation');
      expect(salutation['labels'], contains('Dr.'));
      final payment = data.firstWhere((g) => g['key'] == 'payment_method');
      expect(payment['labels'], ['cash', 'upi', 'card']);
    });
  });

  group('POST /api/v1/dropdown-options', () {
    test('adds an option (201) and it appears in the list', () async {
      final res = await handlers.add(
        request(
          'POST',
          '/api/v1/dropdown-options',
          body: jsonEncode({'key': 'gender', 'label': 'Non-binary'}),
        ),
      );
      expect(res.statusCode, 201);
      expect(repo.labels['gender'], contains('Non-binary'));
    });

    test('unknown key -> 400', () async {
      final res = await handlers.add(
        request(
          'POST',
          '/api/v1/dropdown-options',
          body: jsonEncode({'key': 'nope', 'label': 'X'}),
        ),
      );
      expect(res.statusCode, 400);
    });

    test('missing label -> 400', () async {
      final res = await handlers.add(
        request(
          'POST',
          '/api/v1/dropdown-options',
          body: jsonEncode({'key': 'gender'}),
        ),
      );
      expect(res.statusCode, 400);
    });

    test('duplicate label -> 400', () async {
      final res = await handlers.add(
        request(
          'POST',
          '/api/v1/dropdown-options',
          body: jsonEncode({'key': 'gender', 'label': 'Male'}),
        ),
      );
      expect(res.statusCode, 400);
    });
  });

  group('PATCH /api/v1/dropdown-options/<key>', () {
    test('renames and returns the cascaded record count', () async {
      repo.usage['gender/Other'] = {'customers.gender': 2, 'frames.gender': 1};
      final res = await handlers.rename(
        request(
          'PATCH',
          '/api/v1/dropdown-options/gender',
          key: 'gender',
          body: jsonEncode({'oldLabel': 'Other', 'newLabel': 'Non-binary'}),
        ),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['updated'], 3);
      expect(repo.labels['gender'], contains('Non-binary'));
      expect(repo.labels['gender'], isNot(contains('Other')));
    });

    test('unknown old label -> 404', () async {
      final res = await handlers.rename(
        request(
          'PATCH',
          '/api/v1/dropdown-options/gender',
          key: 'gender',
          body: jsonEncode({'oldLabel': 'Alien', 'newLabel': 'X'}),
        ),
      );
      expect(res.statusCode, 404);
    });

    test('new label already in use -> 400', () async {
      final res = await handlers.rename(
        request(
          'PATCH',
          '/api/v1/dropdown-options/gender',
          key: 'gender',
          body: jsonEncode({'oldLabel': 'Other', 'newLabel': 'Male'}),
        ),
      );
      expect(res.statusCode, 400);
    });

    test('unknown key -> 400', () async {
      final res = await handlers.rename(
        request(
          'PATCH',
          '/api/v1/dropdown-options/nope',
          key: 'nope',
          body: jsonEncode({'oldLabel': 'a', 'newLabel': 'b'}),
        ),
      );
      expect(res.statusCode, 400);
    });
  });

  group('GET /api/v1/dropdown-options/<key>/usage', () {
    test('returns per-column counts', () async {
      repo.usage['role/Optometrist'] = {'consultants.role': 4};
      final res = await handlers.usage(
        request(
          'GET',
          '/api/v1/dropdown-options/role/usage',
          key: 'role',
          query: {'label': 'Optometrist'},
        ),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data, {'consultants.role': 4});
    });

    test('missing label param -> 400', () async {
      final res = await handlers.usage(
        request('GET', '/api/v1/dropdown-options/role/usage', key: 'role'),
      );
      expect(res.statusCode, 400);
    });
  });

  group('DELETE /api/v1/dropdown-options/<key>', () {
    test('deletes an unused option', () async {
      final res = await handlers.delete(
        request(
          'DELETE',
          '/api/v1/dropdown-options/lens_coating',
          key: 'lens_coating',
          query: {'label': 'Green'},
        ),
      );
      expect(res.statusCode, 200);
      expect(repo.labels['lens_coating'], isNot(contains('Green')));
    });

    test('in-use option -> 409 CONFLICT with the count', () async {
      repo.usage['gender/Male'] = {'customers.gender': 5};
      final res = await handlers.delete(
        request(
          'DELETE',
          '/api/v1/dropdown-options/gender',
          key: 'gender',
          query: {'label': 'Male'},
        ),
      );
      expect(res.statusCode, 409);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['code'], 'CONFLICT');
      expect(error['message'], contains('5'));
      expect(repo.labels['gender'], contains('Male'));
    });

    test('unknown option -> 404', () async {
      final res = await handlers.delete(
        request(
          'DELETE',
          '/api/v1/dropdown-options/gender',
          key: 'gender',
          query: {'label': 'Alien'},
        ),
      );
      expect(res.statusCode, 404);
    });
  });
}
