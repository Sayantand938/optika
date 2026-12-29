import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

/// Repository-level tests for the manual order tracking moves
/// (placed ↔ ready ↔ delivered via updateStatus) and the Cancel
/// action. The rules live in the engine (order_rules_test.dart); the
/// shared fake enforces them like the real repository does.
Order _order(String id, OrderStatus status) => Order(
      id: id,
      customerId: 'c1',
      orderDate: DateTime.utc(2026, 12, 28),
      status: status,
      priority: 'normal',
      notes: null,
      createdAt: DateTime.utc(2026, 12, 28),
      orderPrefix: 'ABC',
      orderSeq: 1,
      discount: 0,
      advance: 0,
      paymentMethod: null,
    );

void main() {
  group('OrderRepository.updateStatus', () {
    test('moves placed -> ready -> delivered', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.placed));
      expect(
        (await repo.updateStatus('o1', OrderStatus.ready)).status,
        OrderStatus.ready,
      );
      expect(
        (await repo.updateStatus('o1', OrderStatus.delivered)).status,
        OrderStatus.delivered,
      );
      expect(
        (await repo.getById('o1'))!.status,
        OrderStatus.delivered,
      );
    });

    test('moves backward to correct a mistake', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.delivered));
      expect(
        (await repo.updateStatus('o1', OrderStatus.ready)).status,
        OrderStatus.ready,
      );
      expect(
        (await repo.updateStatus('o1', OrderStatus.placed)).status,
        OrderStatus.placed,
      );
    });

    test('rejects moves on a draft order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.draft));
      await expectLater(
        repo.updateStatus('o1', OrderStatus.ready),
        throwsA(isA<ValidationException>()),
      );
      expect((await repo.getById('o1'))!.status, OrderStatus.draft);
    });

    test('rejects moves on a cancelled order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.cancelled));
      await expectLater(
        repo.updateStatus('o1', OrderStatus.ready),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects draft and cancelled as the target', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.placed));
      await expectLater(
        repo.updateStatus('o1', OrderStatus.draft),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        repo.updateStatus('o1', OrderStatus.cancelled),
        throwsA(isA<ValidationException>()),
      );
      expect((await repo.getById('o1'))!.status, OrderStatus.placed);
    });

    test('unknown id -> NotFoundException', () async {
      final repo = FakeOrderRepository();
      await expectLater(
        repo.updateStatus('nope', OrderStatus.ready),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('OrderRepository.cancel', () {
    test('cancels a placed order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.placed));
      expect(
        (await repo.cancel('o1')).status,
        OrderStatus.cancelled,
      );
      expect((await repo.getById('o1'))!.status, OrderStatus.cancelled);
    });

    test('cancels a draft order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.draft));
      expect(
        (await repo.cancel('o1')).status,
        OrderStatus.cancelled,
      );
    });

    test('rejects cancelling a delivered order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.delivered));
      await expectLater(
        repo.cancel('o1'),
        throwsA(isA<ValidationException>()),
      );
      expect((await repo.getById('o1'))!.status, OrderStatus.delivered);
    });

    test('rejects cancelling a cancelled order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.cancelled));
      await expectLater(
        repo.cancel('o1'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('unknown id -> NotFoundException', () async {
      final repo = FakeOrderRepository();
      await expectLater(
        repo.cancel('nope'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
