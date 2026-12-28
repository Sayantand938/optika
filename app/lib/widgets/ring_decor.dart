import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Decorative concentric "lens rings" — port of
/// web/src/components/CardDecor.tsx. Sixteen rings (radii 25..400 step 25)
/// in white at 5% opacity rise from the bottom-right corner of the card,
/// with a dashed ring at r=200 and a small center dot. A ShaderMask fades
/// the pattern out toward the left edge so it smudges away instead of
/// ending abruptly. Purely decorative: the widget paints inside a ClipRect
/// sized to its parent, and siblings painted after it sit above the rings.
class RingDecor extends StatelessWidget {
  const RingDecor({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        // Left→right transparent→white: fully transparent until ~45% of
        // the width, then ramping to fully visible at the right edge
        // (where the rings originate).
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0x00FFFFFF),
            Color(0x00FFFFFF),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(bounds),
        child: const CustomPaint(
          painter: _RingPainter(),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  /// White at 5% opacity, per the React SVG's strokeOpacity/fillOpacity.
  static final _ringColor = AppColors.white.withValues(alpha: 0.05);

  static const _radii = [
    25.0,
    50.0,
    75.0,
    100.0,
    125.0,
    150.0,
    175.0,
    200.0,
    225.0,
    250.0,
    275.0,
    300.0,
    325.0,
    350.0,
    375.0,
    400.0,
  ];

  static const _dashedRadius = 200.0;
  static const _dash = 3.0;
  static const _gap = 9.0;
  static const _dotRadius = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Anchored to the bottom-right corner, like the React SVG's
    // preserveAspectRatio="xMaxYMax slice".
    final center = Offset(size.width, size.height);
    final stroke = Paint()
      ..color = _ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final r in _radii) {
      if (r == _dashedRadius) {
        _drawDashedRing(canvas, center, r, stroke);
      } else {
        canvas.drawCircle(center, r, stroke);
      }
    }
    canvas.drawCircle(center, _dotRadius, Paint()..color = _ringColor);
  }

  /// Canvas has no dashed-circle primitive, so the r=200 ring is drawn as
  /// arcs along the circumference: 3px dash, 9px gap (arc lengths; the
  /// sweep angle is arc length / radius).
  void _drawDashedRing(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final circumference = 2 * math.pi * radius;
    var distance = 0.0;
    while (distance < circumference) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        distance / radius,
        _dash / radius,
        false,
        paint,
      );
      distance += _dash + _gap;
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => false;
}
