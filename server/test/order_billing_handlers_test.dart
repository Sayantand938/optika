import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:server/src/handlers/order_handlers.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';
import 'fake_product_repositories.dart';
import 'order_test_utils.dart';

void main() {
  late FakeOrderRepository repo;
  late FakeFrameRepository frameRepo;
  late OrderHandlers handlers;

  const frameId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

  setUp(() {
    repo = FakeOrderRepository();
    frameRepo = FakeFrameRepository()..seed(fakeFrame(frameId, 2999));
    handlers = OrderHandlers(repo, frameRepo, FakeLensRepository());
  });

  /// Creates a draft with one frame line x2 (total 5998).
  Future<String> createOrderWithItems() async {
    final res = await postOrder(handlers, createDraft());
    final order = jsonDecode(await res.readAsString())['data'];
    await handlers.addItem(
      idRequest(
        'POST',
        order['id'],
        body: jsonEncode({
          'productType': 'frame',
          'productId': frameId,
          'quantity': 2,
        }),
      ),
    );
    return order['id'];
  }

  Future<Response> patchBilling(String orderId, Map<String, dynamic> body) =>
      handlers.updateBilling(
        idRequest('PATCH', orderId, body: jsonEncode(body)),
      );

  group('PATCH /api/v1/orders/<id>/billing', () {
    test('applies discount, advance and method; balance is derived', () async {
      final orderId = await createOrderWithItems();
      final res = await patchBilling(orderId, {
        'discount': 500,
        'advance': 2000,
        'paymentMethod': 'upi',
      });
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['discount'], 500);
      expect(data['advance'], 2000);
      expect(data['paymentMethod'], 'upi');
      expect(data['totalAmount'], 5998);
      expect(data['balanceDue'], 5998 - 500 - 2000);
    });

    test('defaults discount/advance to 0 when omitted', () async {
      final orderId = await createOrderWithItems();
      final res = await patchBilling(orderId, {'paymentMethod': 'cash'});
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['discount'], 0);
      expect(data['advance'], 0);
      expect(data['balanceDue'], 5998);
    });

    test('advance above the balance -> 400', () async {
      final orderId = await createOrderWithItems();
      final res = await patchBilling(orderId, {
        'discount': 0,
        'advance': 99999,
        'paymentMethod': 'cash',
      });
      expect(res.statusCode, 400);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['code'], 'VALIDATION_ERROR');
    });

    test('discount above the total -> 400', () async {
      final orderId = await createOrderWithItems();
      final res = await patchBilling(orderId, {
        'discount': 99999,
        'advance': 0,
        'paymentMethod': 'card',
      });
      expect(res.statusCode, 400);
    });

    test('unknown payment method -> 400', () async {
      final orderId = await createOrderWithItems();
      final res = await patchBilling(orderId, {'paymentMethod': 'cheque'});
      expect(res.statusCode, 400);
    });

    test('unknown order -> 404', () async {
      final res = await patchBilling(fakeId(99), {'paymentMethod': 'cash'});
      expect(res.statusCode, 404);
    });
  });

  group('POST /api/v1/orders/<id>/confirm', () {
    test('confirms a draft (status -> confirmed)', () async {
      final orderId = await createOrderWithItems();
      final res = await handlers.confirm(idRequest('POST', orderId));
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['status'], 'confirmed');
    });

    test('re-confirming -> 400; unknown order -> 404', () async {
      final orderId = await createOrderWithItems();
      await handlers.confirm(idRequest('POST', orderId));
      final again = await handlers.confirm(idRequest('POST', orderId));
      expect(again.statusCode, 400);
      final missing = await handlers.confirm(idRequest('POST', fakeId(99)));
      expect(missing.statusCode, 404);
    });

    test('mutations are rejected once confirmed', () async {
      final orderId = await createOrderWithItems();
      await handlers.confirm(idRequest('POST', orderId));
      final billing = await patchBilling(orderId, {'paymentMethod': 'cash'});
      expect(billing.statusCode, 400);
      final item = await handlers.addItem(
        idRequest(
          'POST',
          orderId,
          body: jsonEncode({
            'productType': 'frame',
            'productId': frameId,
            'quantity': 1,
          }),
        ),
      );
      expect(item.statusCode, 400);
      final details = await handlers.updateDetails(
        idRequest('PATCH', orderId, body: jsonEncode(detailsBody())),
      );
      expect(details.statusCode, 400);
    });
  });

  group('priority on create', () {
    test('defaults to normal and accepts urgent', () async {
      final normal = await postOrder(handlers, createDraft());
      final normalData = jsonDecode(await normal.readAsString())['data'];
      expect(normalData['priority'], 'normal');
      final urgent = await postOrder(
        handlers,
        createDraft(priority: 'urgent'),
      );
      final urgentData = jsonDecode(await urgent.readAsString())['data'];
      expect(urgentData['priority'], 'urgent');
    });

    test('an invalid priority -> 400', () async {
      final res = await postOrder(handlers, createDraft(priority: 'low'));
      expect(res.statusCode, 400);
    });
  });
}
