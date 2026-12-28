import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/providers/customers_provider.dart';
import 'package:app/providers/dropdown_options_provider.dart';
import 'package:app/providers/order_wizard_provider.dart';
import 'package:app/screens/order_step_customer.dart';
import 'package:app/theme/app_theme.dart';

// Widget tests for OrderStepCustomer (app/lib/screens/order_step_customer.dart,
// port of web/src/components/OrderStepCustomer.tsx). ProviderScope
// overrides mirror app/test/orders_page_test.dart: the wizard provider
// is backed by a fake notifier (the real one would hit the repository),
// customersProvider serves seeded engine Customers, and
// dropdownOptionsProvider (not the family) returns the priority labels
// so dropdownLabelsProvider resolves.
void main() {
  final customers = [
    Customer(
      id: 'c1',
      salutation: 'Mr.',
      firstName: 'Rajesh',
      lastName: 'Kumar',
      gender: 'Male',
      ageGroup: 'Adult',
      phone1: '+91 90000 00000',
    ),
    Customer(
      id: 'c2',
      salutation: 'Ms.',
      firstName: 'Anita',
      lastName: 'Sharma',
      gender: 'Female',
      ageGroup: 'Adult',
      phone1: '+91 91111 11111',
    ),
  ];

  late _FakeWizardNotifier wizard;

  setUp(() {
    wizard = _FakeWizardNotifier(
      OrderWizardState(
        currentStep: 1,
        customerId: null,
        orderDate: DateTime(2025, 1, 15),
        priority: 'normal',
        notes: '',
        orderPrefix: '',
        orderSeq: '',
        submitting: false,
        error: null,
        draftId: null,
      ),
    );
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderWizardProvider.overrideWith(() => wizard),
          customersProvider.overrideWith(
            () => _FakeCustomersNotifier(customers),
          ),
          dropdownOptionsProvider.overrideWith(
            () => _FakeDropdownOptionsNotifier({
              'order_priority': ['normal', 'urgent'],
            }),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          // The step is taller than the default test viewport, so the
          // harness hosts it in a scroll view (the real wizard page
          // provides the scrolling).
          home: Scaffold(
            body: SingleChildScrollView(child: const OrderStepCustomer()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Background color of the segmented button labeled [label].
  Color? buttonBackground(WidgetTester tester, String label) {
    final container = tester.widget<Container>(
      find
          .ancestor(of: find.text(label), matching: find.byType(Container))
          .first,
    );
    final decoration = container.decoration;
    return decoration is BoxDecoration ? decoration.color : null;
  }

  testWidgets('renders the card title', (WidgetTester tester) async {
    await pumpScreen(tester);

    expect(find.text('Customer & order details'), findsOneWidget);
  });

  testWidgets('priority buttons show Normal/Urgent, state priority selected', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    // Seed state priority is 'normal'.
    expect(buttonBackground(tester, 'Normal'), AppColors.navy700);
    expect(buttonBackground(tester, 'Urgent'), isNull);
  });

  testWidgets('tapping Urgent calls setPriority on the fake', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Urgent'));
    await tester.pumpAndSettle();

    expect(wizard.lastPriority, 'urgent');
  });

  testWidgets('submit button invokes submitStepOne on the fake', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Next →'));
    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();

    expect(wizard.submitCount, 1);
  });

  testWidgets('order id preview renders ABC-... initially', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('ABC-...'), findsOneWidget);
  });
}

/// OrderWizardNotifier fake: build() serves a fixed state; the
/// repository-touching methods are no-ops or record calls.
class _FakeWizardNotifier extends OrderWizardNotifier {
  _FakeWizardNotifier(this.seed);
  final OrderWizardState seed;
  String? lastPriority;
  int submitCount = 0;

  @override
  OrderWizardState build() => seed;

  @override
  void setPriority(String p) => lastPriority = p;

  @override
  Future<void> loadNextSeq() async {}

  @override
  Future<void> submitStepOne() async {
    submitCount++;
  }
}

/// CustomersNotifier stub serving the seeded customer list.
class _FakeCustomersNotifier extends CustomersNotifier {
  _FakeCustomersNotifier(this.seed);
  final List<Customer> seed;

  @override
  Future<List<Customer>> build() async => seed;
}

/// DropdownOptionsNotifier stub serving a fixed label map.
class _FakeDropdownOptionsNotifier extends DropdownOptionsNotifier {
  _FakeDropdownOptionsNotifier(this.map);
  final Map<String, List<String>> map;

  @override
  Future<Map<String, List<String>>> build() async => map;
}
