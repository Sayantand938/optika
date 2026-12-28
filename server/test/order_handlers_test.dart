import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:server/src/handlers/order_handlers.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';
import 'fake_product_repositories.dart';
import 'order_test_utils.dart';

void main() {
  late FakeOrderRepository repo;
  late OrderHandlers handlers;

  setUp(() {
    repo = FakeOrderRepository();
    handlers = OrderHandlers(
      repo,
      FakeFrameRepository(),
      FakeLensRepository(),
    );
  });

  group('POST /api/v1/orders', () {
    test('creates a draft with auto seq ABC-1 (201)', () async {
      final res = await postOrder(handlers, createDraft());
      expect(res.statusCode, 201);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['status'], 'draft');
      expect(data['orderPrefix'], 'ABC');
      expect(data['orderSeq'], 1);
      expect(data['orderNumber'], 'ABC-1');
      expect(repo.orders, hasLength(1));
    });

    test('auto-increments within a prefix: ABC-1, ABC-2', () async {
      await postOrder(handlers, createDraft());
      final res = await postOrder(handlers, createDraft());
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['orderNumber'], 'ABC-2');
    });

    test('a new prefix starts at 1', () async {
      await postOrder(handlers, createDraft());
      final res = await postOrder(handlers, createDraft(prefix: 'DEF'));
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['orderNumber'], 'DEF-1');
    });

    test('a manual seq is honored and advances the counter', () async {
      final res = await postOrder(handlers, createDraft(seq: 5));
      expect(res.statusCode, 201);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['orderNumber'], 'ABC-5');
      final next = await postOrder(handlers, createDraft());
      final nextData = jsonDecode(await next.readAsString())['data'];
      expect(nextData['orderNumber'], 'ABC-6');
    });

    test('a duplicate prefix+seq is rejected with 400', () async {
      await postOrder(handlers, createDraft(seq: 3));
      final res = await postOrder(handlers, createDraft(seq: 3));
      expect(res.statusCode, 400);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['code'], 'VALIDATION_ERROR');
      expect(error['message'], contains('ABC-3'));
    });

    test('same seq under a different prefix is allowed', () async {
      await postOrder(handlers, createDraft(seq: 3));
      final res =
          await postOrder(handlers, createDraft(prefix: 'DEF', seq: 3));
      expect(res.statusCode, 201);
    });

    test('missing customerId -> 400', () async {
      final res = await postOrder(handlers, {'orderDate': '2026-12-28'});
      expect(res.statusCode, 400);
    });

    test('empty prefix -> 400', () async {
      final res = await postOrder(handlers, createDraft(prefix: ''));
      expect(res.statusCode, 400);
    });
  });

  group('GET /api/v1/orders/next-seq', () {
    test('returns 1 for a brand-new prefix', () async {
      final res = await handlers.nextSeq(
        Request(
          'GET',
          Uri.parse('http://test/api/v1/orders/next-seq?prefix=ZZZ'),
        ),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data, {'prefix': 'ZZZ', 'nextSeq': 1});
    });

    test('returns max+1 for an existing prefix', () async {
      await postOrder(handlers, createDraft());
      await postOrder(handlers, createDraft());
      final res = await handlers.nextSeq(
        Request(
          'GET',
          Uri.parse('http://test/api/v1/orders/next-seq?prefix=ABC'),
        ),
      );
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['nextSeq'], 3);
    });

    test('defaults the prefix to ABC when omitted', () async {
      await postOrder(handlers, createDraft(prefix: 'DEF', seq: 4));
      final res = await handlers.nextSeq(
        Request('GET', Uri.parse('http://test/api/v1/orders/next-seq')),
      );
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data, {'prefix': 'ABC', 'nextSeq': 1});
    });
  });

  group('GET /api/v1/orders', () {
    test('lists created orders newest first', () async {
      await postOrder(handlers, createDraft());
      await postOrder(handlers, createDraft());
      final res = await handlers
          .list(Request('GET', Uri.parse('http://test/api/v1/orders')));
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'] as List;
      expect(data, hasLength(2));
      expect(data.first['orderNumber'], 'ABC-2');
      expect(data.last['orderNumber'], 'ABC-1');
    });
  });

  group('GET /api/v1/orders/<id>', () {
    test('returns the order when found', () async {
      await postOrder(handlers, createDraft());
      final res = await handlers.getById(idRequest('GET', fakeId(1)));
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['id'], fakeId(1));
      expect(data['orderNumber'], 'ABC-1');
    });

    test('returns 404 when missing', () async {
      final res = await handlers.getById(idRequest('GET', 'nope'));
      expect(res.statusCode, 404);
    });
  });

  group('DELETE /api/v1/orders/<id>', () {
    test('deletes a draft order (200)', () async {
      await postOrder(handlers, createDraft());
      final res = await handlers.delete(idRequest('DELETE', fakeId(1)));
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data, {'deleted': fakeId(1)});
      expect(repo.orders, isEmpty);
    });

    test('rejects deleting a confirmed order (400) and keeps it', () async {
      repo.orders.add(
        Order(
          id: fakeId(9),
          customerId: 'c1',
          orderDate: DateTime.utc(2026, 12, 28),
          status: OrderStatus.confirmed,
          priority: OrderPriority.normal,
          notes: null,
          createdAt: DateTime.utc(2026, 12, 28),
          orderPrefix: 'ABC',
          orderSeq: 9,
          discount: 0,
          advance: 0,
          paymentMethod: null,
        ),
      );
      final res = await handlers.delete(idRequest('DELETE', fakeId(9)));
      expect(res.statusCode, 400);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['code'], 'VALIDATION_ERROR');
      expect(error['message'], contains('draft'));
      expect(repo.orders, hasLength(1));
    });

    test('rejects deleting a cancelled order (400)', () async {
      repo.orders.add(
        Order(
          id: fakeId(9),
          customerId: 'c1',
          orderDate: DateTime.utc(2026, 12, 28),
          status: OrderStatus.cancelled,
          priority: OrderPriority.normal,
          notes: null,
          createdAt: DateTime.utc(2026, 12, 28),
          orderPrefix: 'ABC',
          orderSeq: 9,
          discount: 0,
          advance: 0,
          paymentMethod: null,
        ),
      );
      final res = await handlers.delete(idRequest('DELETE', fakeId(9)));
      expect(res.statusCode, 400);
    });

    test('unknown id -> 404', () async {
      // Well-formed but nonexistent UUID: reaches the repository.
      final res = await handlers.delete(
        idRequest('DELETE', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'),
      );
      expect(res.statusCode, 404);
    });

    test('malformed id -> 404 via the param guard (no DB error)', () async {
      final res = await handlers.delete(idRequest('DELETE', 'nope'));
      expect(res.statusCode, 404);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['code'], 'NOT_FOUND');
    });

    test('deleting the max-seq draft drops the next auto seq back', () async {
      await postOrder(handlers, createDraft());
      await postOrder(handlers, createDraft()); // ABC-2
      await handlers.delete(idRequest('DELETE', fakeId(2)));
      final res = await handlers.nextSeq(
        Request(
          'GET',
          Uri.parse('http://test/api/v1/orders/next-seq?prefix=ABC'),
        ),
      );
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['nextSeq'], 2); // max existing is ABC-1 again
    });
  });
}
