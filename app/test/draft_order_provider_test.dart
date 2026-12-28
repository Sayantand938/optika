import 'package:app/providers/draft_order_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late DraftOrderNotifier notifier;

  DraftOrderState state() => container.read(draftOrderProvider);

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
    notifier = container.read(draftOrderProvider.notifier);
  });

  tearDown(() => container.dispose());

  Future<String> createDraft() async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    return container.read(orderWizardProvider).draftId!;
  }

  test('initial state: no order, not loading, not confirming', () {
    final s = state();
    expect(s.order, isNull);
    expect(s.loading, isFalse);
    expect(s.confirming, isFalse);
    expect(s.error, isNull);
  });

  test('load without a draft is a no-op', () async {
    await notifier.load();
    final s = state();
    expect(s.order, isNull);
    expect(s.loading, isFalse);
    expect(s.error, isNull);
  });

  test('confirmOrder without a draft shows the React error message', () async {
    await notifier.confirmOrder();
    expect(state().error, 'No draft order — please complete the earlier steps');
    expect(state().confirming, isFalse);
  });

  group('with a draft', () {
    test('load fetches the authoritative record', () async {
      final draftId = await createDraft();
      await notifier.load();
      final s = state();
      expect(s.error, isNull);
      expect(s.loading, isFalse);
      expect(s.order?.id, draftId);
      expect(s.order?.status, OrderStatus.draft);
    });

    test('confirmOrder marks the order confirmed', () async {
      await createDraft();
      await notifier.load();
      await notifier.confirmOrder();
      final s = state();
      expect(s.error, isNull);
      expect(s.confirming, isFalse);
      expect(s.order?.status, OrderStatus.confirmed);
    });

    test('a second confirm surfaces the engine validation message', () async {
      await createDraft();
      await notifier.load();
      await notifier.confirmOrder();
      expect(state().error, isNull);
      await notifier.confirmOrder();
      expect(state().error, isNotNull);
      expect(state().confirming, isFalse);
      expect(state().order?.status, OrderStatus.confirmed);
    });
  });

  test('reset clears the state', () async {
    await createDraft();
    await notifier.load();
    notifier.reset();
    final s = state();
    expect(s.order, isNull);
    expect(s.error, isNull);
  });
}
