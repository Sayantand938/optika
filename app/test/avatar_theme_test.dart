import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/avatar.dart';
import 'package:app/widgets/ring_decor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Regression tests for theme-switch re-coloring.
///
/// AppColors/AppDecorations are dynamic getters over the ACTIVE palette,
/// but any widget that snapshots them into a `static final` (or a const
/// painter that never repaints) keeps the FIRST theme's colors forever.
/// These tests pump under one palette, switch AppColors.current, repump,
/// and assert the painted colors actually change.
void main() {
  setUp(() {
    AppColors.current = AppThemePresets.navy;
  });

  tearDown(() {
    AppColors.current = AppThemePresets.navy;
  });

  /// The avatar's background color as currently painted.
  Color avatarColor(WidgetTester tester) {
    final container = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(Avatar),
            matching: find.byType(Container),
          )
          .first,
    );
    return (container.decoration! as BoxDecoration).color!;
  }

  Widget avatarTree() => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Avatar(firstName: 'Rajesh', lastName: 'Kumar'),
        ),
      );

  testWidgets('avatar re-colors when the active theme changes', (tester) async {
    await tester.pumpWidget(avatarTree());
    final navyColor = avatarColor(tester);
    final navyPalette = AppThemePresets.navy;
    expect(
      [navyPalette.avatarTeal, navyPalette.avatarViolet, navyPalette.avatarAmber,
        navyPalette.avatarGreen, navyPalette.avatarRose, navyPalette.avatarBlue],
      contains(navyColor),
    );

    // Switch to Monochrome (gray avatar tints) and repump. A fresh widget
    // instance forces build; a static-final color list would keep navy.
    AppColors.current = AppThemePresets.monochrome;
    await tester.pumpWidget(avatarTree());
    final monoColor = avatarColor(tester);
    final mono = AppThemePresets.monochrome;
    expect(
      [mono.avatarTeal, mono.avatarViolet, mono.avatarAmber,
        mono.avatarGreen, mono.avatarRose, mono.avatarBlue],
      contains(monoColor),
    );
    expect(monoColor, isNot(navyColor));
  });

  testWidgets('ring decor repaints with the new theme ring color', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, height: 200, child: RingDecor()),
      ),
    );
    final oldPainter =
        tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;

    // Navy is dark (white rings); Material Stock is light (black rings).
    AppColors.current = AppThemePresets.material;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, height: 200, child: RingDecor()),
      ),
    );
    final newPainter =
        tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!;

    // A const painter would be identical and shouldRepaint == false,
    // leaving the old theme's rings on screen.
    expect(identical(oldPainter, newPainter), isFalse);
    expect(newPainter.shouldRepaint(oldPainter), isTrue);
  });
}
