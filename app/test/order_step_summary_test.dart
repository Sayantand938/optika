import 'package:app/providers/consultants_provider.dart';
import 'package:app/providers/customers_provider.dart';
import 'package:app/providers/draft_order_provider.dart';
import 'package:app/providers/frames_provider.dart';
import 'package:app/providers/lenses_provider.dart';
import 'package:app/providers/order_items_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/screens/order_step_summary.dart';
import 'package:app/theme/app_theme.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Widget tests for OrderStepSummary (app/lib/screens/order_step_summary.dart,
// port of web/src/components/OrderStepSummary.tsx). The real wizard,
// draft-order and order-items notifiers run against an
// InMemoryOrderRepository (overridden orderRepositoryProvider); the
// catalogue providers serve seeded engine models via fake notifiers.
void main() {
  final frame = Frame(
    id: 'f1',
    brandName: 'Titan',
    modelCode: 'TT-1024',
    size: 'Medium',
    frameCategory: 'Full Rim',
    gender: 'Men',
    frameMaterial: 'Metal',
    frameShape: 'Rectangle',
    frameColor: 'Black',
    warranty: '1 Year',
    mrp: 2999,
    offerPrice: 1999,
  );
  final customer = Customer(
    id: 'c1',
    salutation: 'Ms.',
    firstName: 'Asha',
    lastName: 'Verma',
    gender: 'Female',
    ageGroup: 'Adult',
    phone1: '+91 90000 00000',
  );
  final consultant = Consultant(
    id: 'k1',
    salutation: 'Dr.',
    firstName: 'Rajesh',
    lastName: 'Kumar',
    gender: 'Male',
    role: 'Optometrist',
    phone1: '+91 90000 00000',
    fees: 500,
  );

  late InMemoryOrderRepository repo;

  setUp(() => repo = InMemoryOrderRepository());

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester, {
    VoidCallback? onStartAnother,
    Order? confirmedOrder,
    Future<void> Function(ProviderContainer)? seedFirst,
  }) async {
    late BuildContext scopeContext;
    final overrides = [
      orderRepositoryProvider.overrideWithValue(repo),
      customersProvider.overrideWith(() => _FakeCustomers([customer])),
      consultantsProvider.overrideWith(() => _FakeConsultants([consultant])),
      framesProvider.overrideWith(() => _FakeFrames([frame])),
      lensesProvider.overrideWith(() => _FakeLenses()),
      if (confirmedOrder != null) ...[
        draftOrderProvider.overrideWith(
          () => _FakeDraftOrder(DraftOrderState(order: confirmedOrder)),
        ),
        orderItemsProvider.overrideWith(() => _FakeOrderItems()),
      ],
    ];
    Widget app(Widget child) => ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          // The wizard page normally provides the scroll view.
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) {
                scopeContext = context;
                return child;
              },
            ),
          ),
        ),
      ),
    );
    if (seedFirst != null) {
      // Two-pump: a placeholder first yields the container (the
      // ProviderScope state — and its container — survives the
      // re-pump), the draft is seeded, then the screen is pumped
      // fresh so its OWN post-frame load fetches the draft.
      await tester.pumpWidget(app(const SizedBox()));
      await seedFirst(ProviderScope.containerOf(scopeContext));
    }
    await tester.pumpWidget(
      app(OrderStepSummary(onStartAnother: onStartAnother ?? () {})),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(scopeContext);
  }

  /// Creates a draft through the wizard notifier (step 1), adds one
  /// frame line (step 3) and sets billing (step 4) in the repo.
  Future<void> createDraftWithItems(ProviderContainer container) async {
    final wizard = container.read(orderWizardProvider.notifier);
    wizard.setCustomerId('c1');
    await wizard.submitStepOne();
    final draftId = container.read(orderWizardProvider).draftId!;
    await container
        .read(orderItemsProvider.notifier)
        .addItem(OrderItemType.frame, 'f1', 2, 1999);
    await repo.updateBilling(
      draftId,
      const OrderBillingDraft(
        discount: 500,
        advance: 1000,
        paymentMethod: 'upi',
      ),
    );
  }

  /// Re-reads the draft record and its lines (what the screen's
  /// initState load does when it opens with an existing draft).
  Future<void> reloadDraft(ProviderContainer container) async {
    await container.read(draftOrderProvider.notifier).load();
    await container.read(orderItemsProvider.notifier).loadItems();
  }

  testWidgets('no draft order shows the fallback message', (tester) async {
    await pumpScreen(tester);

    expect(
      find.text('No draft order — please complete the earlier steps.'),
      findsOneWidget,
    );
  });

  testWidgets('fresh pump with an existing draft loads via the screen itself', (
    tester,
  ) async {
    // Seeded BEFORE the screen pumps: the review view must appear
    // through the screen's own initState post-frame load, with no
    // manual reloadDraft call.
    await pumpScreen(tester, seedFirst: createDraftWithItems);

    expect(find.text('Review & confirm'), findsOneWidget);
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.text('₹2,498'), findsOneWidget);
  });

  testWidgets('draft shows the review sections with computed totals', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    await createDraftWithItems(container);
    await reloadDraft(container);
    await tester.pumpAndSettle();

    expect(find.text('Review & confirm'), findsOneWidget);
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.text('ABC-1'), findsWidgets); // auto-assigned order number
    expect(find.text('Walk-in (no consultant)'), findsOneWidget);
    expect(find.text('Items (1)'), findsOneWidget);
    expect(find.text('Titan TT-1024 × 2'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Balance due'), findsOneWidget);
    // 2 × 1999 = 3998: the line total and the Total row.
    expect(find.text('₹3,998'), findsNWidgets(2));
    expect(find.text('₹500'), findsOneWidget); // Discount
    expect(find.text('₹1,000'), findsOneWidget); // Advance paid
    expect(find.text('UPI'), findsOneWidget); // Payment method
    // Balance due: 3998 − 500 − 1000 = 2498.
    expect(find.text('₹2,498'), findsOneWidget);
  });

  testWidgets('tapping Confirm order switches to the success view', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    await createDraftWithItems(container);
    await reloadDraft(container);
    await tester.pumpAndSettle();

    final confirm = find.text('Confirm order');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.text('Order ABC-1 confirmed'), findsOneWidget);
    expect(find.textContaining('permanent record'), findsOneWidget);
    expect(find.text('Start another order'), findsOneWidget);
  });

  testWidgets('already-confirmed order shows success immediately and '
      'Start another order fires onStartAnother', (tester) async {
    var started = 0;
    final confirmedOrder = Order(
      id: 'o1',
      customerId: 'c1',
      orderDate: DateTime(2026, 1, 1),
      status: OrderStatus.confirmed,
      priority: 'normal',
      createdAt: DateTime(2026, 1, 1),
      orderPrefix: 'ABC',
      orderSeq: 7,
      discount: 0,
      advance: 0,
      paymentMethod: null,
    );
    await pumpScreen(
      tester,
      onStartAnother: () => started++,
      confirmedOrder: confirmedOrder,
    );

    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.text('Order ABC-7 confirmed'), findsOneWidget);

    final startAnother = find.text('Start another order');
    await tester.ensureVisible(startAnother);
    await tester.tap(startAnother);
    expect(started, 1);
  });
}

/// CustomersNotifier stub serving the seeded customer list.
class _FakeCustomers extends CustomersNotifier {
  _FakeCustomers(this.seed);
  final List<Customer> seed;

  @override
  Future<List<Customer>> build() async => seed;
}

/// ConsultantsNotifier stub serving the seeded consultant list.
class _FakeConsultants extends ConsultantsNotifier {
  _FakeConsultants(this.seed);
  final List<Consultant> seed;

  @override
  Future<List<Consultant>> build() async => seed;
}

/// FramesNotifier stub serving the seeded frame list.
class _FakeFrames extends FramesNotifier {
  _FakeFrames(this.seed);
  final List<Frame> seed;

  @override
  Future<List<Frame>> build() async => seed;
}

/// LensesNotifier stub serving an empty lens list.
class _FakeLenses extends LensesNotifier {
  @override
  Future<List<Lens>> build() async => [];
}

/// DraftOrderNotifier fake: build() serves a fixed state (an
/// already-confirmed order); load() is a no-op.
class _FakeDraftOrder extends DraftOrderNotifier {
  _FakeDraftOrder(this.seed);
  final DraftOrderState seed;

  @override
  DraftOrderState build() => seed;

  @override
  Future<void> load() async {}
}

/// OrderItemsNotifier fake: empty lines; loadItems() is a no-op.
class _FakeOrderItems extends OrderItemsNotifier {
  @override
  OrderItemsState build() => const OrderItemsState();

  @override
  Future<void> loadItems() async {}
}
