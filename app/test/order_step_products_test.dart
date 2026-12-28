import 'package:app/providers/frames_provider.dart';
import 'package:app/providers/lenses_provider.dart';
import 'package:app/providers/order_items_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/screens/order_step_products.dart';
import 'package:app/theme/app_theme.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  final item = OrderItem(
    id: 'i1',
    orderId: 'o1',
    productType: OrderItemType.frame,
    productId: 'f1',
    quantity: 2,
    unitPrice: 1999,
  );

  late _FakeItemsNotifier itemsNotifier;
  late _FakeWizardNotifier wizardNotifier;

  Future<void> pump(
    WidgetTester tester, {
    List<OrderItem> items = const [],
  }) async {
    itemsNotifier = _FakeItemsNotifier(items);
    wizardNotifier = _FakeWizardNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderItemsProvider.overrideWith(() => itemsNotifier),
          orderWizardProvider.overrideWith(() => wizardNotifier),
          framesProvider.overrideWith(() => _FakeFrames(frame)),
          lensesProvider.overrideWith(() => _FakeLenses()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            // The wizard page normally provides the scroll view.
            body: SingleChildScrollView(child: OrderStepProducts()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the card title and both panels', (tester) async {
    await pump(tester);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Add a product'), findsOneWidget);
    expect(find.text('Order lines (0)'), findsOneWidget);
    expect(find.textContaining('No items yet'), findsOneWidget);
  });

  testWidgets('renders order lines with label, qty and line total', (
    tester,
  ) async {
    await pump(tester, items: [item]);
    expect(find.text('Order lines (1)'), findsOneWidget);
    // Once in the picker list, once in the order line.
    expect(find.text('Titan TT-1024'), findsNWidgets(2));
    expect(find.text('frame'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    // 1999 x 2 = 3998 → ₹3,998; the same value appears as the total.
    expect(find.text('₹3,998'), findsNWidgets(2));
  });

  testWidgets('quantity steppers and remove call the notifier', (tester) async {
    await pump(tester, items: [item]);
    final increase = find.byTooltip('Increase quantity');
    await tester.ensureVisible(increase);
    await tester.tap(increase);
    expect(itemsNotifier.lastSetQuantity, ('i1', 3));
    final decrease = find.byTooltip('Decrease quantity');
    await tester.ensureVisible(decrease);
    await tester.tap(decrease);
    expect(itemsNotifier.lastSetQuantity, ('i1', 1));
    final remove = find.byTooltip('Remove line');
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    expect(itemsNotifier.removedId, 'i1');
  });

  testWidgets('Next advances the wizard to step 4', (tester) async {
    await pump(tester);
    final next = find.text('Next →');
    await tester.ensureVisible(next);
    await tester.tap(next);
    expect(wizardNotifier.wentToStep, 4);
  });
}

class _FakeItemsNotifier extends OrderItemsNotifier {
  final List<OrderItem> _items;
  _FakeItemsNotifier(this._items);

  (String, int)? lastSetQuantity;
  String? removedId;

  @override
  OrderItemsState build() => OrderItemsState(items: _items);

  @override
  Future<void> loadItems() async {}

  @override
  Future<void> setQuantity(String itemId, int quantity) async {
    lastSetQuantity = (itemId, quantity);
  }

  @override
  Future<void> removeItem(String itemId) async {
    removedId = itemId;
  }
}

class _FakeWizardNotifier extends OrderWizardNotifier {
  int? wentToStep;

  @override
  OrderWizardState build() =>
      OrderWizardState(orderDate: DateTime(2026, 1, 1), draftId: 'o1');

  @override
  void goToStep(int step) {
    wentToStep = step;
  }
}

class _FakeFrames extends FramesNotifier {
  final Frame _frame;
  _FakeFrames(this._frame);

  @override
  Future<List<Frame>> build() async => [_frame];
}

class _FakeLenses extends LensesNotifier {
  @override
  Future<List<Lens>> build() async => [];
}
