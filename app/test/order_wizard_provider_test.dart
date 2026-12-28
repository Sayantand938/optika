import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final past = DateTime(2024, 1, 15);

  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late OrderWizardNotifier notifier;

  OrderWizardState state() => container.read(orderWizardProvider);

  Future<Order> seedOrder(int seq, {String prefix = 'ABC'}) => repo.create(
    OrderDraft(
      customerId: 'c1',
      orderDate: past,
      orderPrefix: prefix,
      orderSeq: seq,
    ),
  );

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(orderWizardProvider.notifier);
  });

  tearDown(() => container.dispose());

  test('initial state: step 1, normal priority, ABC prefix, auto seq', () {
    final s = state();
    expect(s.currentStep, 1);
    expect(s.priority, 'normal');
    expect(s.orderPrefix, 'ABC');
    expect(s.orderSeq, '');
    expect(s.lastAutoSeq, '');
    expect(s.customerId, isNull);
    expect(s.submitting, isFalse);
    expect(s.error, isNull);
    expect(s.draftId, isNull);
  });

  group('setOrderPrefix', () {
    test(
      'clears an auto-filled seq (auto numbers are prefix-specific)',
      () async {
        await seedOrder(7);
        await notifier.loadNextSeq(); // fills '8', lastAutoSeq '8'
        notifier.setOrderPrefix('XYZ');
        expect(state().orderSeq, '');
        expect(state().lastAutoSeq, '');
      },
    );

    test('keeps a manually typed seq', () {
      notifier.setOrderSeq('42');
      notifier.setOrderPrefix('XYZ');
      expect(state().orderSeq, '42');
      expect(state().orderPrefix, 'XYZ');
    });
  });

  group('loadNextSeq', () {
    test('fills the next number for the current prefix', () async {
      await seedOrder(7);
      await notifier.loadNextSeq();
      expect(state().orderSeq, '8');
      expect(state().lastAutoSeq, '8');
    });

    test('blank prefix falls back to ABC for the fetch', () async {
      await seedOrder(3);
      notifier.setOrderPrefix('   ');
      await notifier.loadNextSeq();
      expect(state().orderSeq, '4');
    });

    test('never clobbers a seq typed before the fetch', () async {
      await seedOrder(7);
      notifier.setOrderSeq('42');
      await notifier.loadNextSeq();
      expect(state().orderSeq, '42');
    });

    test(
      'refills when the field still shows the previous auto value',
      () async {
        await seedOrder(7);
        await notifier.loadNextSeq(); // '8'
        await seedOrder(8);
        await notifier.loadNextSeq(); // current '8' == lastAutoSeq → '9'
        expect(state().orderSeq, '9');
      },
    );

    test(
      'does not clobber a seq typed while the fetch was in flight',
      () async {
        final slow = _SlowOrderRepository(repo);
        final c = ProviderContainer(
          overrides: [orderRepositoryProvider.overrideWithValue(slow)],
        );
        addTearDown(c.dispose);
        final n = c.read(orderWizardProvider.notifier);
        final future = n.loadNextSeq();
        n.setOrderSeq('42'); // user types while fetching
        slow.completeNextSeq(99);
        await future;
        expect(c.read(orderWizardProvider).orderSeq, '42');
      },
    );

    test('discards a result fetched under an old prefix', () async {
      final slow = _SlowOrderRepository(repo);
      final c = ProviderContainer(
        overrides: [orderRepositoryProvider.overrideWithValue(slow)],
      );
      addTearDown(c.dispose);
      final n = c.read(orderWizardProvider.notifier);
      final future = n.loadNextSeq();
      n.setOrderPrefix('XYZ'); // prefix changed mid-flight
      slow.completeNextSeq(5);
      await future;
      expect(c.read(orderWizardProvider).orderSeq, '');
    });
  });

  group('submitStepOne validations', () {
    test('no customer', () async {
      await notifier.submitStepOne();
      expect(state().error, 'Please choose a customer');
      expect(state().currentStep, 1);
      expect(state().submitting, isFalse);
      expect(await repo.list(), isEmpty);
    });

    test('blank prefix', () async {
      notifier.setCustomerId('c1');
      notifier.setOrderPrefix('  ');
      await notifier.submitStepOne();
      expect(state().error, 'Order ID prefix is required (e.g. ABC)');
      expect(await repo.list(), isEmpty);
    });

    test('non-numeric or non-positive seq', () async {
      notifier.setCustomerId('c1');
      for (final bad in ['12a', '0', '-5', '1.5']) {
        notifier.setOrderSeq(bad);
        await notifier.submitStepOne();
        expect(state().error, contains('positive whole number'));
        expect(state().currentStep, 1);
      }
      expect(await repo.list(), isEmpty);
    });
  });

  group('submitStepOne create', () {
    test(
      'creates a draft with the entered fields, advances to step 2',
      () async {
        notifier.setCustomerId('c1');
        notifier.setPriority('urgent');
        notifier.setNotes('  prefers morning pickup  ');
        notifier.setOrderSeq('7');
        notifier.setOrderDate(past);
        await notifier.submitStepOne();
        final s = state();
        expect(s.error, isNull);
        expect(s.submitting, isFalse);
        expect(s.currentStep, 2);
        expect(s.draftId, isNotNull);
        final orders = await repo.list();
        expect(orders, hasLength(1));
        final order = orders.single;
        expect(order.id, s.draftId);
        expect(order.customerId, 'c1');
        expect(order.priority, 'urgent');
        expect(order.notes, 'prefers morning pickup');
        expect(order.orderPrefix, 'ABC');
        expect(order.orderSeq, 7);
        expect(order.status, OrderStatus.draft);
      },
    );

    test('blank seq auto-assigns the next number inside create', () async {
      await seedOrder(7);
      notifier.setCustomerId('c2');
      await notifier.submitStepOne();
      final orders = await repo.list();
      expect(orders, hasLength(2));
      expect(orders.map((o) => o.orderSeq).toSet(), containsAll({7, 8}));
    });

    test('duplicate prefix+seq surfaces the validation message', () async {
      await seedOrder(7);
      notifier.setCustomerId('c2');
      notifier.setOrderSeq('7');
      await notifier.submitStepOne();
      final s = state();
      expect(s.currentStep, 1);
      expect(s.submitting, isFalse);
      expect(s.error, isNotNull);
      expect(await repo.list(), hasLength(1));
    });
  });

  group('previousStep / reset', () {
    test('previousStep walks back but not below step 1', () async {
      notifier.setCustomerId('c1');
      await notifier.submitStepOne();
      expect(state().currentStep, 2);
      notifier.previousStep();
      expect(state().currentStep, 1);
      notifier.previousStep();
      expect(state().currentStep, 1);
    });

    test('reset restores the initial state', () async {
      notifier.setCustomerId('c1');
      notifier.setPriority('urgent');
      await notifier.submitStepOne();
      notifier.reset();
      final s = state();
      expect(s.currentStep, 1);
      expect(s.customerId, isNull);
      expect(s.priority, 'normal');
      expect(s.orderPrefix, 'ABC');
      expect(s.orderSeq, '');
      expect(s.lastAutoSeq, '');
      expect(s.draftId, isNull);
      expect(s.error, isNull);
    });
  });
}

/// Wraps the in-memory repository with a manually-completed nextSeq so
/// tests can change wizard state while a fetch is in flight.
class _SlowOrderRepository implements OrderRepository {
  final OrderRepository _inner;
  _SlowOrderRepository(this._inner);

  int? _nextSeqResult;
  bool _completed = false;

  void completeNextSeq(int value) {
    _nextSeqResult = value;
    _completed = true;
  }

  @override
  Future<int> nextSeq(String prefix) async {
    await Future<void>.delayed(Duration.zero);
    while (!_completed) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    return _nextSeqResult!;
  }

  @override
  Future<List<Order>> list() => _inner.list();
  @override
  Future<Order?> getById(String id) => _inner.getById(id);
  @override
  Future<Order> create(OrderDraft draft) => _inner.create(draft);
  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) =>
      _inner.updateDetails(id, draft);
  @override
  Future<List<OrderItem>> listItems(String orderId) =>
      _inner.listItems(orderId);
  @override
  Future<OrderItem> addItem(
    String orderId,
    OrderItemDraft draft,
    double unitPrice,
  ) => _inner.addItem(orderId, draft, unitPrice);
  @override
  Future<OrderItem> setItemQuantity(
    String orderId,
    String itemId,
    int quantity,
  ) => _inner.setItemQuantity(orderId, itemId, quantity);
  @override
  Future<void> removeItem(String orderId, String itemId) =>
      _inner.removeItem(orderId, itemId);
  @override
  Future<Order> updateBilling(String id, OrderBillingDraft draft) =>
      _inner.updateBilling(id, draft);
  @override
  Future<Order> confirm(String id) => _inner.confirm(id);
  @override
  Future<void> delete(String id) => _inner.delete(id);
}
