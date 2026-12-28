import 'dart:convert';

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

  group('PATCH /api/v1/orders/<id>', () {
    test('saves consultation-mode details (walkIn=false)', () async {
      await postOrder(handlers, createDraft());
      final res = await handlers.updateDetails(
        idRequest(
          'PATCH',
          fakeId(1),
          body: jsonEncode(detailsBody(walkIn: false)),
        ),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['status'], 'draft'); // PATCH keeps lifecycle status
      expect(data['consultantId'], 'k1');
      expect(data['consultationDate'], '2026-12-20');
      expect(data['prescription']['odSph'], -2.25);
      expect(data['prescription']['pd'], 62);
      expect(data['orderNumber'], 'ABC-1'); // ID untouched by PATCH
    });

    test('saves walk-in details (consultant/date nulled)', () async {
      await postOrder(handlers, createDraft());
      final res = await handlers.updateDetails(
        idRequest('PATCH', fakeId(1), body: jsonEncode(detailsBody())),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['consultantId'], isNull);
      expect(data['consultationDate'], isNull);
      expect(data['prescription'], isNotNull);
    });

    test('rejects an out-of-range prescription with 400', () async {
      await postOrder(handlers, createDraft());
      final body = detailsBody();
      (body['prescription'] as Map<String, dynamic>)['odSph'] = 25.0;
      final res = await handlers.updateDetails(
        idRequest('PATCH', fakeId(1), body: jsonEncode(body)),
      );
      expect(res.statusCode, 400);
    });

    test('rejects a future consultation date with 400', () async {
      await postOrder(handlers, createDraft());
      final body = detailsBody(walkIn: false);
      body['consultationDate'] = '2999-01-01';
      final res = await handlers.updateDetails(
        idRequest('PATCH', fakeId(1), body: jsonEncode(body)),
      );
      expect(res.statusCode, 400);
    });

    test('unknown order id -> 404', () async {
      final res = await handlers.updateDetails(
        idRequest('PATCH', fakeId(99), body: jsonEncode(detailsBody())),
      );
      expect(res.statusCode, 404);
    });
  });
}
