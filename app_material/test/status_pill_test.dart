import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/status_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// StatusPill tests — the semantic color mapping and the pill's
/// structure (tinted stadium fill, optional leading dot).
void main() {
  test('statusColorFor maps workflow labels to semantic colors', () {
    final scheme = oledDarkScheme();
    expect(statusColorFor('draft', scheme), statusDraftColor);
    expect(statusColorFor('placed', scheme), statusScheduledColor);
    expect(statusColorFor('ready', scheme), statusReadyColor);
    expect(statusColorFor('delivered', scheme), statusActiveColor);
    expect(statusColorFor('completed', scheme), statusActiveColor);
    expect(statusColorFor('cancelled', scheme), statusCancelledColor);
    expect(statusColorFor('scheduled', scheme), statusScheduledColor);
    // Case-insensitive, and unknown labels fall back to neutral.
    expect(statusColorFor('Scheduled', scheme), statusScheduledColor);
    expect(
      statusColorFor('archived', scheme),
      scheme.onSurfaceVariant,
    );
  });

  testWidgets('pill renders the label in its semantic color',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(oledDarkScheme()),
        home: const Scaffold(body: StatusPill(label: 'Scheduled')),
      ),
    );
    expect(find.text('Scheduled'), findsOneWidget);
    // No dot by default — the pill's outer Container is the only one.
    expect(find.byType(Container), findsOneWidget);
    final container = tester.widget<Container>(find.byType(Container));
    final decoration = container.decoration! as BoxDecoration;
    expect(
      decoration.color,
      statusScheduledColor.withValues(alpha: 0.12),
    );
    final label = tester.widget<Text>(find.text('Scheduled'));
    expect(label.style?.color, statusScheduledColor);
  });

  testWidgets('showDot prepends a dot container', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(oledDarkScheme()),
        home: const Scaffold(
          body: StatusPill(label: 'Draft', showDot: true),
        ),
      ),
    );
    expect(find.text('Draft'), findsOneWidget);
    // Outer pill Container + the dot Container.
    expect(find.byType(Container), findsNWidgets(2));
  });
}
