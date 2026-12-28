import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Minimal in-memory repository for the deletion tests. The draft-only
/// rule itself lives in the engine (ensureOrderDeletable) and is shared
/// by every implementation, so the fake just calls it like the real
/// Supabase repository does.
class _FakeRepository implements OrderRepository {
  final _store = <String, Order>{};

  void seed(Order o) => _store[o.id] = o;

  @override
  Future<List<Order>> list() async => _store.values.toList();

  @override
  Future<Order?> getById(String id) async => _store[id];

  @override
  Future<int> nextSeq(String prefix) async => 1;

  @override
  Future<Order> create(OrderDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async =>
      throw UnimplementedError();

  @override
  Future<void> delete(String id) async {
    final existing = _store[id];
    if (existing == null) {
      throw NotFoundException('Order not found: $id');
    }
    ensureOrderDeletable(existing);
    _store.remove(id);
  }
}

Order _order(String id, OrderStatus status) => Order(
      id: id,
      customerId: 'c1',
      orderDate: DateTime.utc(2026, 12, 28),
      status: status,
      notes: null,
      createdAt: DateTime.utc(2026, 12, 28),
      orderPrefix: 'ABC',
      orderSeq: 1,
    );

void main() {
  group('ensureOrderDeletable', () {
    test('allows drafts', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.draft)),
        returnsNormally,
      );
    });

    test('rejects confirmed orders', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.confirmed)),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects cancelled orders', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.cancelled)),
        throwsA(isA<ValidationException>()),
      );
    });

    test('message names the actual status', () {
      expect(
        () => ensureOrderDeletable(_order('o1', OrderStatus.confirmed)),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('confirmed'),
          ),
        ),
      );
    });
  });

  group('OrderRepository.delete', () {
    test('deletes a draft order', () async {
      final repo = _FakeRepository()..seed(_order('o1', OrderStatus.draft));
      await repo.delete('o1');
      expect(await repo.getById('o1'), isNull);
    });

    test('rejects deleting a confirmed order and keeps the record', () async {
      final repo =
          _FakeRepository()..seed(_order('o1', OrderStatus.confirmed));
      await expectLater(repo.delete('o1'), throwsA(isA<ValidationException>()));
      expect(await repo.getById('o1'), isNotNull);
    });

    test('rejects deleting a cancelled order', () async {
      final repo =
          _FakeRepository()..seed(_order('o1', OrderStatus.cancelled));
      await expectLater(repo.delete('o1'), throwsA(isA<ValidationException>()));
    });

    test('unknown id -> NotFoundException', () async {
      final repo = _FakeRepository();
      await expectLater(repo.delete('nope'), throwsA(isA<NotFoundException>()));
    });
  });
}
