import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';
import 'package:app/screens/frame_card_list.dart';
import 'package:app/screens/frame_table.dart';
import 'package:app/screens/lens_card_list.dart';
import 'package:app/screens/lens_table.dart';
import 'package:app/screens/products_page.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/pill.dart';

/// Navy-design assertions for the products list (wave 3E). Lives in its
/// own file — test/widget_test.dart is already near the 300-line cap.
void main() {
  /// Fill colors (Container.color or BoxDecoration.color) of every
  /// Container under [root], plus the gradients, for style assertions.
  List<Container> containersUnder(
    WidgetTester tester,
    Finder root,
  ) {
    return tester
        .widgetList<Container>(
          find.descendant(of: root, matching: find.byType(Container)),
        )
        .toList();
  }

  List<Color?> fillsOf(List<Container> containers) => containers
      .map((c) => c.color ?? (c.decoration as BoxDecoration?)?.color)
      .toList();

  testWidgets('Products page uses the navy page and segmented toggle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    final fills = fillsOf(containersUnder(tester, find.byType(ProductsPage)));
    expect(fills, contains(AppColors.navy950)); // page background
    expect(fills, contains(AppColors.navy800)); // segmented container
    expect(fills, contains(AppColors.navy700)); // active segment
  });

  testWidgets('Desktop frame table is the navy gradient card with pills', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    final containers = containersUnder(tester, find.byType(FrameTable));
    final fills = fillsOf(containers);
    // Navy card gradient, translucent header band, odd-index row stripes.
    expect(
      containers.any(
        (c) =>
            (c.decoration as BoxDecoration?)?.gradient ==
            AppDecorations.cardGradient,
      ),
      isTrue,
    );
    expect(fills, contains(AppDecorations.headerBand));
    expect(fills, contains(AppDecorations.rowStripe));

    // Category pills: Sunglass is the strong variant, Frame is subtle.
    final pills = tester
        .widgetList<Pill>(
          find.descendant(of: find.byType(FrameTable), matching: find.byType(Pill)),
        )
        .toList();
    expect(pills.length, 5);
    expect(
      pills.where((p) => p.label == 'Sunglass' && p.variant == PillVariant.strong),
      hasLength(2),
    );
    expect(
      pills.where((p) => p.label == 'Frame' && p.variant == PillVariant.subtle),
      hasLength(3),
    );
  });

  testWidgets('Desktop lens table shows the type pills', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    expect(find.text('Coating'), findsOneWidget); // table header
    final pills = tester
        .widgetList<Pill>(
          find.descendant(of: find.byType(LensTable), matching: find.byType(Pill)),
        )
        .toList();
    expect(pills.length, 5);
    expect(
      pills.where(
        (p) => p.label == 'Progressive' && p.variant == PillVariant.strong,
      ),
      hasLength(2),
    );
  });

  testWidgets('Mobile frames render navy cards with pill and prices', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    expect(find.byType(FrameCardList), findsOneWidget);
    expect(find.text('Model Code'), findsNothing); // no table header
    expect(find.text('Titan TT-1024'), findsOneWidget); // card title
    // ₹1,999 is both Titan's offer price and Fastrack's MRP.
    expect(find.text('₹1,999'), findsWidgets);
    expect(find.text('₹2,500'), findsOneWidget); // Titan's struck MRP
    expect(find.byType(Pill), findsWidgets);

    // Cards are borderless + elevated: the shared gradient + shadow,
    // no fill color and no border.
    final containers = containersUnder(tester, find.byType(FrameCardList));
    expect(
      containers.any(
        (c) =>
            (c.decoration as BoxDecoration?)?.gradient ==
            AppDecorations.cardGradient,
      ),
      isTrue,
    );
    expect(
      containers.any(
        (c) =>
            (c.decoration as BoxDecoration?)?.boxShadow ==
            AppDecorations.cardShadow,
      ),
      isTrue,
    );
    expect(
      containers.any((c) => (c.decoration as BoxDecoration?)?.border != null),
      isFalse,
    );

    // Tapping a card opens the same preview as a desktop row tap.
    await tester.tap(find.text('Titan TT-1024'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back to Products'), findsOneWidget);
  });

  testWidgets('Mobile lenses render cards with the type pill', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    expect(find.byType(LensCardList), findsOneWidget);
    expect(find.text('Essilor ES-2000'), findsOneWidget);
    final pills = tester
        .widgetList<Pill>(
          find.descendant(
            of: find.byType(LensCardList),
            matching: find.byType(Pill),
          ),
        )
        .toList();
    // ListView.builder builds lazily — only the visible cards exist, so
    // at least the first Progressive pill (Essilor ES-2000) is present.
    expect(
      pills.where(
        (p) => p.label == 'Progressive' && p.variant == PillVariant.strong,
      ),
      isNotEmpty,
    );
  });
}
