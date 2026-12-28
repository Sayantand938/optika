import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  group('OrderPriority', () {
    test('fromLabel parses known labels', () {
      expect(OrderPriority.fromLabel('normal'), OrderPriority.normal);
      expect(OrderPriority.fromLabel('urgent'), OrderPriority.urgent);
    });

    test('fromLabel rejects unknown labels', () {
      expect(
        () => OrderPriority.fromLabel('low'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  test('OrderDraft defaults to normal priority', () {
    final draft = OrderDraft(customerId: 'c1', orderDate: todayOnly);
    expect(draft.priority, OrderPriority.normal);
  });

  group('OrderRepository.create with priority', () {
    late FakeOrderRepository repo;
    setUp(() => repo = FakeOrderRepository());

    test('persists the default normal priority', () async {
      final order = await repo.create(
        OrderDraft(customerId: 'c1', orderDate: todayOnly),
      );
      expect(order.priority, OrderPriority.normal);
    });

    test('persists an urgent priority', () async {
      final order = await repo.create(
        OrderDraft(
          customerId: 'c1',
          orderDate: todayOnly,
          priority: OrderPriority.urgent,
        ),
      );
      expect(order.priority, OrderPriority.urgent);
      expect((await repo.getById(order.id))!.priority, OrderPriority.urgent);
    });
  });
}
