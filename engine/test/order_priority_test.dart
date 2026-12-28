import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);


  test('OrderDraft defaults to normal priority', () {
    final draft = OrderDraft(customerId: 'c1', orderDate: todayOnly);
    expect(draft.priority, 'normal');
  });

  group('OrderRepository.create with priority', () {
    late FakeOrderRepository repo;
    setUp(() => repo = FakeOrderRepository());

    test('persists the default normal priority', () async {
      final order = await repo.create(
        OrderDraft(customerId: 'c1', orderDate: todayOnly),
      );
      expect(order.priority, 'normal');
    });

    test('persists an urgent priority', () async {
      final order = await repo.create(
        OrderDraft(
          customerId: 'c1',
          orderDate: todayOnly,
          priority: 'urgent',
        ),
      );
      expect(order.priority, 'urgent');
      expect((await repo.getById(order.id))!.priority, 'urgent');
    });
  });
}
