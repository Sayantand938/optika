import 'package:app/providers/order_items_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late OrderItemsNotifier notifier;

  OrderItemsState state() => container.read(orderItemsProvider);

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(orderItemsProvider.notifier);
  });

  tearDown(() => container.dispose());

  Future<String> createDraft() async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    return container.read(orderWizardProvider).draftId!;
  }

  test('initial state: no items, not loading, no error', () {
    final s = state();
    expect(s.items, isEmpty);
    expect(s.loading, isFalse);
    expect(s.submitting, isFalse);
    expect(s.error, isNull);
  });

  test('loadItems without a draft is a no-op', () async {
    await notifier.loadItems();
    expect(state().items, isEmpty);
    expect(state().error, isNull);
  });

  test('addItem without a draft shows the React error message', () async {
    await notifier.addItem(OrderItemType.frame, 'f1', 1, 1999);
    expect(state().error, 'No draft order — please complete the earlier steps');
    expect(state().submitting, isFalse);
  });

  group('with a draft', () {
    test('addItem persists a line and reloads the list', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.frame, 'f1', 2, 1999);
      final s = state();
      expect(s.error, isNull);
      expect(s.submitting, isFalse);
      expect(s.items, hasLength(1));
      expect(s.items.single.productType, OrderItemType.frame);
      expect(s.items.single.productId, 'f1');
      expect(s.items.single.quantity, 2);
      expect(s.items.single.unitPrice, 1999);
      expect(s.items.single.lineTotal, 3998);
    });

    test('adding the same product again merges quantities', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.frame, 'f1', 1, 1999);
      await notifier.addItem(OrderItemType.frame, 'f1', 2, 1999);
      expect(state().items, hasLength(1));
      expect(state().items.single.quantity, 3);
    });

    test('setQuantity sets an absolute quantity', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.lens, 'l1', 1, 5200);
      final itemId = state().items.single.id;
      await notifier.setQuantity(itemId, 5);
      expect(state().items.single.quantity, 5);
    });

    test('removeItem deletes the line', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.lens, 'l1', 1, 5200);
      final itemId = state().items.single.id;
      await notifier.removeItem(itemId);
      expect(state().items, isEmpty);
      expect(state().error, isNull);
    });

    test('loadItems picks up lines stored in the repository', () async {
      final draftId = await createDraft();
      await repo.addItem(
        draftId,
        OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1999,
      );
      await notifier.loadItems();
      expect(state().items, hasLength(1));
      expect(state().loading, isFalse);
    });

    test('reset clears the state', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.frame, 'f1', 1, 1999);
      notifier.reset();
      expect(state().items, isEmpty);
      expect(state().error, isNull);
      expect(state().submitting, isFalse);
    });

    test('engine validation surfaces its clean message', () async {
      await createDraft();
      await notifier.addItem(OrderItemType.frame, 'f1', 1, 1999);
      final itemId = state().items.single.id;
      await notifier.setQuantity(itemId, 0);
      expect(state().error, isNotNull);
      expect(state().error, contains('quantity'));
      expect(state().submitting, isFalse);
      // The line is untouched.
      expect(state().items.single.quantity, 1);
    });

    test('removing a missing line shows the React fallback message', () async {
      await createDraft();
      await notifier.removeItem('no-such-item');
      expect(state().error, 'Failed to remove the item');
      expect(state().submitting, isFalse);
    });
  });
}
