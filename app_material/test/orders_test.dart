import 'package:app_material/providers/pdf_share_provider.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/utils/order_pdf_export.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/hero_card.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Orders list + preview + PDF share tests. The share sheet itself
/// cannot run under flutter test (no platform channel), so
/// pdfShareProvider is stubbed: a throwing fake proves the UI flow
/// reaches the share step (generic error snack), a capturing fake
/// proves the document bytes and filename.
void main() {
  setUpAll(loadInterFont);

  /// Pumps the app composition (same as MyApp) around a container so
  /// tests can override providers — flutter_riverpod 3.5 does not
  /// export the Override type, so the container is built here.
  Future<void> pump(
    WidgetTester tester, {
    ProviderContainer? container,
  }) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final c = container ?? ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          title: 'Optika',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(oledLightScheme()),
          darkTheme: buildAppTheme(oledDarkScheme()),
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openOrders(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('orders list renders the mock orders with count',
      (tester) async {
    await pump(tester);
    await openOrders(tester);

    expect(find.text('4 of 4 orders'), findsOneWidget);
    expect(find.text('ORDER OPT-101'), findsOneWidget);
    expect(find.text('ORDER OPT-104'), findsOneWidget);
    // Reference-design cards: dotted status pills and per-order item
    // counts (o1/o3 have 2 lines, o2/o4 have 1).
    expect(find.text('Placed'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('2 items'), findsNWidgets(2));
    expect(find.text('1 item'), findsNWidgets(2));
  });

  testWidgets('order card opens the preview with items and totals',
      (tester) async {
    await pump(tester);
    await openOrders(tester);

    await tester.tap(find.text('ORDER OPT-101'));
    await tester.pumpAndSettle();

    expect(find.text('Status'), findsOneWidget);
    // The tracking card (o1 is placed) pushed the prescription card
    // below the 1000px test viewport — scroll down (lazy ListView
    // builds on demand).
    await tester.scrollUntilVisible(find.text('Prescription'), 200);
    expect(find.text('Prescription'), findsOneWidget); // o1 has one
    await tester.scrollUntilVisible(find.text('Balance'), 200);
    await tester.pumpAndSettle();
    expect(find.textContaining('Titan TT-1024'), findsOneWidget); // item line
    expect(find.text('Balance'), findsOneWidget);
  });

  testWidgets('preview hero puts the date on its own line with a calendar icon',
      (tester) async {
    await pump(tester);
    await openOrders(tester);

    await tester.tap(find.text('ORDER OPT-101'));
    await tester.pumpAndSettle();

    // Hero (o1: OPT-101, Mr. Rajesh Kumar, 28 Dec 2026): order
    // number, customer name, then the date row with its calendar
    // icon — three separate lines, no combined 'name · date' text.
    final hero = find.byType(HeroCard);
    expect(hero, findsOneWidget);
    expect(
      find.descendant(of: hero, matching: find.text('OPT-101')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.text('Mr. Rajesh Kumar'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: hero, matching: find.text('28 Dec 2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: hero,
        matching: find.byIcon(Icons.calendar_today_outlined),
      ),
      findsOneWidget,
    );
  });

  testWidgets('search filters orders by number or customer',
      (tester) async {
    await pump(tester);
    await openOrders(tester);

    await tester.enterText(find.byType(TextField), 'priya');
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 orders'), findsOneWidget);
    expect(find.text('ORDER OPT-102'), findsOneWidget);
    expect(find.text('ORDER OPT-101'), findsNothing);
  });

  testWidgets('preview kebab offers Share PDF', (tester) async {
    await pump(tester);
    await openOrders(tester);
    await tester.tap(find.text('ORDER OPT-101'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();

    expect(find.text('Share PDF'), findsOneWidget);
  });

  testWidgets('Share PDF tap runs the flow to the share step',
      (tester) async {
    // No platform channel under flutter test — the fake fails like a
    // platform without a share sheet, so the generic error snack
    // proves the tap reached the export flow end to end.
    final container = ProviderContainer(
      overrides: [
        pdfShareProvider.overrideWithValue(
          (bytes, filename) async => throw MissingPluginException(),
        ),
      ],
    );
    await pump(tester, container: container);
    await openOrders(tester);
    await tester.tap(find.text('ORDER OPT-101'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share PDF'));

    // The export chain does real async work (PDF bytes); poll with
    // real time until the error snack appears.
    const snack = 'Could not export the PDF on this device';
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find.text(snack).evaluate().isNotEmpty) break;
    }
    expect(find.text(snack), findsOneWidget);
  });

  group('PDF export service', () {
    /// Pumps a harness that captures a WidgetRef + BuildContext for
    /// direct service calls, with the share step stubbed.
    Future<({WidgetRef ref, BuildContext context})> captureHarness(
      WidgetTester tester, {
      required Future<void> Function(Uint8List bytes, String filename)
          share,
    }) async {
      final container = ProviderContainer(
        overrides: [pdfShareProvider.overrideWithValue(share)],
      );
      addTearDown(container.dispose);
      late WidgetRef capturedRef;
      late BuildContext capturedContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                capturedContext = context;
                return const Scaffold(body: SizedBox());
              },
            ),
          ),
        ),
      );
      return (ref: capturedRef, context: capturedContext);
    }

    testWidgets('buildOrderPdfData resolves names through providers',
        (tester) async {
      final h = await captureHarness(tester, share: (b, n) async {});

      final data = await buildOrderPdfData(h.ref, 'o1');

      expect(data.shopName, 'Optika');
      expect(data.orderNumber, 'OPT-101');
      expect(data.customerName, 'Mr. Rajesh Kumar');
      expect(data.consultantName, 'Dr. Vikram Singh');
      expect(data.lines, hasLength(2));
      expect(
        data.lines[0].description,
        'frame — Frame Titan TT-1024 Male Plastic Medium Square Red 3M '
            'Gift wrap requested',
      );
      expect(data.lines[1].description, 'lens — Essilor ES-2000');
      expect(data.discount, 200);
      expect(data.advance, 1000);
      expect(data.paymentMethod, 'upi');
    });

    testWidgets('exportOrderPdf builds %PDF bytes and shares them',
        (tester) async {
      Uint8List? sharedBytes;
      String? sharedName;
      final h = await captureHarness(tester, share: (bytes, filename) async {
        sharedBytes = bytes;
        sharedName = filename;
      });

      await exportOrderPdf(h.ref, h.context, 'o1');

      expect(sharedName, 'order-OPT-101.pdf');
      expect(sharedBytes, isNotNull);
      expect(String.fromCharCodes(sharedBytes!.take(4)), '%PDF');
    });
  });
}
