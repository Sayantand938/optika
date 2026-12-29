import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Hero header card for the preview screens — user-requested visual:
/// a **dark-navy gradient** base (deep navy tones in dark mode, pale
/// navy-blue tints in light mode, so the theme text colors stay
/// readable) with a
/// **dot-grid pattern** (small dots that brighten and grow toward a
/// focal point right of center) painted behind the content.
/// Custom-component exception like PremiumBottomNav / RoundedAvatar;
/// the navy constants live in app_theme.dart with the other
/// user-requested palette exceptions.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.height = 140,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Dark-navy gradient base (brightness-aware).
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: brightness == Brightness.dark
                      ? heroNavyDarkGradient
                      : heroNavyLightGradient,
                ),
              ),
            ),
            // Dot-grid pattern.
            CustomPaint(
              painter: _DotGridPainter(color: scheme.onSurface),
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

/// Dot grid: evenly spaced dots whose opacity and size fade with
/// distance from a focal point right of center — a subtle texture
/// that keeps the header text readable.
class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 22.0;
    final focus = Offset(size.width * 0.85, size.height * 0.5);
    final corners = <Offset>[
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final maxDistance =
        corners.map((c) => (c - focus).distance).reduce(math.max);
    final paint = Paint()..style = PaintingStyle.fill;
    for (var x = spacing / 2; x < size.width; x += spacing) {
      for (var y = spacing / 2; y < size.height; y += spacing) {
        final distance = (Offset(x, y) - focus).distance;
        final t = (1 - distance / maxDistance).clamp(0.0, 1.0);
        paint.color = color.withValues(alpha: 0.02 + 0.10 * t * t);
        canvas.drawCircle(Offset(x, y), 1.2 + 1.2 * t, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
