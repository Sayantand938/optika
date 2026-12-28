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
  late FakeLensRepository lensRepo;
  late OrderHandlers handlers;

  const frameId = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
  const lensId = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

  setUp(() {
    repo = FakeOrderRepository();
    frameRepo = FakeFrameRepository()..seed(fakeFrame(frameId, 2999));
    lensRepo = FakeLensRepository()..seed(fakeLens(lensId, 1500));
    handlers = OrderHandlers(repo, frameRepo, lensRepo);
  });

  Future<Map<String, dynamic>> createOrder() async {
    final res = await postOrder(handlers, createDraft());
    return jsonDecode(await res.readAsString())['data'];
  }

  Future<Response> postItem(String orderId, Map<String, dynamic> body) =>
      handlers.addItem(
        idRequest('POST', orderId, body: jsonEncode(body)),
      );

  Map<String, dynamic> itemBody({
    String type = 'frame',
    String productId = frameId,
    int quantity = 1,
  }) =>
      {'productType': type, 'productId': productId, 'quantity': quantity};

  group('POST /api/v1/orders/<id>/items', () {
    test('adds a line, snapshotting the catalogue offer price (201)', () async {
      final order = await createOrder();
      final res = await postItem(order['id'], itemBody(quantity: 2));
      expect(res.statusCode, 201);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['items'], hasLength(1));
      final line = data['items'][0];
      expect(line['productType'], 'frame');
      expect(line['productId'], frameId);
      expect(line['quantity'], 2);
      expect(line['unitPrice'], 2999);
      expect(line['lineTotal'], 5998);
      expect(data['totalAmount'], 5998);
    });

    test('a full-eyewear order is one frame line + one lens line', () async {
      final order = await createOrder();
      await postItem(order['id'], itemBody());
      final res = await postItem(
        order['id'],
        itemBody(type: 'lens', productId: lensId),
      );
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['items'], hasLength(2));
      expect(data['totalAmount'], 2999 + 1500);
    });

    test('re-adding the same product merges quantities, keeps the price',
        () async {
      final order = await createOrder();
      await postItem(order['id'], itemBody());
      final res = await postItem(order['id'], itemBody(quantity: 3));
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['items'], hasLength(1));
      expect(data['items'][0]['quantity'], 4);
      expect(data['items'][0]['unitPrice'], 2999);
    });

    test('unknown product -> 404', () async {
      final order = await createOrder();
      final res = await postItem(
        order['id'],
        itemBody(productId: 'cccccccc-cccc-cccc-cccc-cccccccccccc'),
      );
      expect(res.statusCode, 404);
      final error = jsonDecode(await res.readAsString())['error'];
      expect(error['message'], contains('Frame not found'));
    });

    test('unknown lens product -> 404', () async {
      final order = await createOrder();
      final res = await postItem(
        order['id'],
        itemBody(
          type: 'lens',
          productId: 'cccccccc-cccc-cccc-cccc-cccccccccccc',
        ),
      );
      expect(res.statusCode, 404);
    });

    test('unknown order -> 404', () async {
      final res = await postItem(fakeId(99), itemBody());
      expect(res.statusCode, 404);
    });

    test('invalid body -> 400', () async {
      final order = await createOrder();
      final res = await postItem(order['id'], {'productType': 'frame'});
      expect(res.statusCode, 400);
      final badType = await postItem(
        order['id'],
        itemBody(type: 'contact'),
      );
      expect(badType.statusCode, 400);
      final badQty = await postItem(order['id'], itemBody(quantity: 0));
      expect(badQty.statusCode, 400);
    });
  });

  group('PATCH /api/v1/orders/<id>/items/<itemId>', () {
    test('sets an absolute quantity', () async {
      final order = await createOrder();
      await postItem(order['id'], itemBody());
      final itemId = repo.items[order['id']]!.first.id;
      final res = await handlers.setItemQuantity(
        itemRequest(
          'PATCH',
          order['id'],
          itemId,
          body: jsonEncode({'quantity': 5}),
        ),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['items'][0]['quantity'], 5);
      expect(data['totalAmount'], 5 * 2999);
    });

    test('quantity below 1 -> 400; unknown line -> 404', () async {
      final order = await createOrder();
      await postItem(order['id'], itemBody());
      final itemId = repo.items[order['id']]!.first.id;
      final low = await handlers.setItemQuantity(
        itemRequest(
          'PATCH',
          order['id'],
          itemId,
          body: jsonEncode({'quantity': 0}),
        ),
      );
      expect(low.statusCode, 400);
      final missing = await handlers.setItemQuantity(
        itemRequest(
          'PATCH',
          order['id'],
          fakeId(777),
          body: jsonEncode({'quantity': 2}),
        ),
      );
      expect(missing.statusCode, 404);
    });
  });

  group('DELETE /api/v1/orders/<id>/items/<itemId>', () {
    test('removes the line and updates the totals', () async {
      final order = await createOrder();
      await postItem(order['id'], itemBody());
      await postItem(order['id'], itemBody(type: 'lens', productId: lensId));
      final itemId = repo.items[order['id']]!.first.id;
      final res = await handlers.removeItem(
        itemRequest('DELETE', order['id'], itemId),
      );
      expect(res.statusCode, 200);
      final data = jsonDecode(await res.readAsString())['data'];
      expect(data['items'], hasLength(1));
      expect(data['totalAmount'], 1500);
    });

    test('unknown line -> 404', () async {
      final order = await createOrder();
      final res = await handlers.removeItem(
        itemRequest('DELETE', order['id'], fakeId(777)),
      );
      expect(res.statusCode, 404);
    });
  });
}
