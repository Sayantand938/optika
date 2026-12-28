import 'package:app/providers/order_billing_provider.dart';
import 'package:app/providers/order_items_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/screens/order_step_billing.dart';
import 'package:app/theme/app_theme.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Widget tests for OrderStepBilling (app/lib/screens/order_step_billing.dart,
// port of web/src/components/OrderStepBilling.tsx). The real wizard,
// draft-order, billing and order-items notifiers run against an
// InMemoryOrderRepository (overridden orderRepositoryProvider), like
// app/test/order_step_summary_test.dart.
void main() {
  late InMemoryOrderRepository repo;

  setUp(() => repo = InMemoryOrderRepository());

  /// Pumps the app shell hosting [home] under the provider scope and
  /// returns the scope's container, so tests can drive the real
  /// notifiers (create a draft, add lines) and read state back.
  Future<ProviderContainer> pumpApp(WidgetTester tester, Widget home) async {
    late BuildContext scopeContext;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [orderRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            // The wizard page normally provides the scroll view.
            body: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  scopeContext = context;
                  return home;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(scopeContext);
  }

  Future<ProviderContainer> pumpScreen(WidgetTester tester) =>
      pumpApp(tester, const OrderStepBilling());

  /// Creates a draft through the wizard notifier (step 1).
  Future<String> createDraft(ProviderContainer container) async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    return container.read(orderWizardProvider).draftId!;
  }

  /// Adds one frame line (step 3): 2 × 1999 = ₹3,998 total.
  Future<void> addFrameLine(ProviderContainer container) => container
      .read(orderItemsProvider.notifier)
      .addItem(OrderItemType.frame, 'f1', 2, 1999);

  testWidgets('no draft: empty panel, zero balance, and the no-draft '
      'error on Next', (tester) async {
    await pumpScreen(tester);

    expect(find.text('No items on this order.'), findsOneWidget);
    expect(find.text('Balance due'), findsOneWidget);
    // The Total row and the Balance due box both render ₹0.
    expect(find.text('₹0'), findsNWidgets(2));

    final next = find.text('Next →');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(
      find.text('No draft order — please complete the earlier steps'),
      findsOneWidget,
    );
  });

  testWidgets('draft with one frame line shows the line, the total and '
      'the balance due', (tester) async {
    final container = await pumpScreen(tester);
    await createDraft(container);
    await addFrameLine(container);
    await tester.pumpAndSettle();

    expect(find.text('frame × 2'), findsOneWidget);
    // Line total, Total row and Balance due all render ₹3,998.
    expect(find.text('₹3,998'), findsNWidgets(3));
  });

  testWidgets('discount and advance update the balance due live', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    await createDraft(container);
    await addFrameLine(container);
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), '500');
    await tester.pump();
    // 3998 − 500 = 3498.
    expect(find.text('₹3,498'), findsOneWidget);

    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '100');
    await tester.pump();
    // 3498 − 100 = 3398.
    expect(find.text('₹3,398'), findsOneWidget);
  });

  testWidgets('submit without a payment method shows the validation '
      'error', (tester) async {
    final container = await pumpScreen(tester);
    await createDraft(container);
    await tester.pumpAndSettle();

    final next = find.text('Next →');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(find.text('Please choose a payment method'), findsOneWidget);
  });

  testWidgets('happy path: choose Cash, submit, the wizard advances to '
      'step 5 and the repo stores the method', (tester) async {
    final container = await pumpScreen(tester);
    final draftId = await createDraft(container);
    await addFrameLine(container);
    await tester.pumpAndSettle();

    final dropdown = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();

    expect(container.read(orderBillingProvider).paymentMethod, 'cash');

    final next = find.text('Next →');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(container.read(orderBillingProvider).error, isNull);
    expect(find.text('Please choose a payment method'), findsNothing);
    expect(container.read(orderWizardProvider).currentStep, 5);
    expect((await repo.getById(draftId))!.paymentMethod, 'cash');
  });

  testWidgets('fresh pump with saved billing prefills the form via the '
      'screen load', (tester) async {
    // Seed first: mount a placeholder so the container exists, create
    // the draft through the wizard notifier, add the line, and save
    // billing directly in the repo.
    final container = await pumpApp(tester, const SizedBox());
    final draftId = await createDraft(container);
    await addFrameLine(container);
    await repo.updateBilling(
      draftId,
      const OrderBillingDraft(
        discount: 100,
        advance: 50,
        paymentMethod: 'card',
      ),
    );

    // Fresh pump of the screen in the same provider scope: its own
    // post-frame load must fetch the draft and prefill the form.
    await pumpApp(tester, const OrderStepBilling());
    await tester.pumpAndSettle();

    final billing = container.read(orderBillingProvider);
    expect(billing.discount, '100');
    expect(billing.advance, '50');
    expect(billing.paymentMethod, 'card');
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      '100',
    );
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).last)
          .controller!
          .text,
      '50',
    );
  });
}
