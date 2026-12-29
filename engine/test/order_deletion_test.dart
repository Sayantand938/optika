import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

/// The deletion rule itself lives in the engine (ensureOrderDeletable)
/// and is shared by every implementation, so the shared fake just calls
/// it like the real Supabase repository does.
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
  group('ensureOrderDeletable', () {
    test('allows drafts', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.draft)),
        returnsNormally,
      );
    });

    test('allows placed orders', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.placed)),
        returnsNormally,
      );
    });

    test('allows ready and delivered orders', () {
      for (final status in [OrderStatus.ready, OrderStatus.delivered]) {
        expect(
          () => ensureOrderDeletable(_order('o1', status)),
          returnsNormally,
        );
      }
    });

    test('rejects cancelled orders', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.cancelled)),
        throwsA(isA<ValidationException>()),
      );
    });

    test('message names the actual status', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.cancelled)),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('cancelled'),
          ),
        ),
      );
    });
  });

  group('OrderRepository.delete', () {
    test('deletes a draft order', () async {
      final repo = FakeOrderRepository()..seed(_order('o1', OrderStatus.draft));
      await repo.delete('o1');
      expect(await repo.getById('o1'), isNull);
    });

    test('deletes a placed order', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.placed));
      await repo.delete('o1');
      expect(await repo.getById('o1'), isNull);
    });

    test('rejects deleting a cancelled order and keeps the record', () async {
      final repo =
          FakeOrderRepository()..seed(_order('o1', OrderStatus.cancelled));
      await expectLater(repo.delete('o1'), throwsA(isA<ValidationException>()));
      expect(await repo.getById('o1'), isNotNull);
    });

    test('unknown id -> NotFoundException', () async {
      final repo = FakeOrderRepository();
      await expectLater(repo.delete('nope'), throwsA(isA<NotFoundException>()));
    });
  });
}
