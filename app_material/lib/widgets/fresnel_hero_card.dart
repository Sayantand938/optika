import 'package:material_ui/material_ui.dart';

/// Hero header card for the preview screens — user-requested visual:
/// a tonal gradient base with a **fresnel-lens ring pattern**
/// (concentric ridges, like a lighthouse lens) painted behind the
/// content. Custom-component exception like PremiumBottomNav /
/// RoundedAvatar; all colors come from M3 colorScheme roles so it
/// follows the OLED black & white theme.
class FresnelHeroCard extends StatelessWidget {
  const FresnelHeroCard({
    super.key,
    required this.child,
    this.height = 140,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Tonal gradient base.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.surfaceContainerHighest,
                    scheme.surfaceContainerLow,
                  ],
                ),
              ),
            ),
            // Fresnel lens rings.
            CustomPaint(
              painter: _FresnelRingsPainter(color: scheme.onSurface),
            ),
            // Content on top of the pattern.
            Padding(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the fresnel-lens pattern: concentric rings radiating from a
/// point right of center, inner rings brighter and thicker — the ridge
/// structure of a fresnel lens, kept subtle so text stays readable.
class _FresnelRingsPainter extends CustomPainter {
  const _FresnelRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.82, size.height * 0.5);
    final paint = Paint()..style = PaintingStyle.stroke;
    const rings = 10;
    const spacing = 22.0;
    for (var i = 1; i <= rings; i++) {
      final fade = 1 - i / (rings + 1);
      paint
        ..color = color.withValues(alpha: 0.03 + 0.06 * fade)
        ..strokeWidth = 1 + 2.5 * fade;
      canvas.drawCircle(center, i * spacing, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FresnelRingsPainter oldDelegate) =>
      oldDelegate.color != color;
}
