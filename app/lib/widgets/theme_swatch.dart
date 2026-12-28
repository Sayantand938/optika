import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Miniature preview of a theme, painted from THAT theme's palette —
/// independent of the currently active theme. The Flutter equivalent
/// of the web SettingsPage swatches (which nest a data-theme attribute
/// so the CSS override blocks re-color them).
class ThemeSwatch extends StatelessWidget {
  final AppPalette palette;

  const ThemeSwatch({super.key, required this.palette});

  Widget _bar(Color color, double widthFactor) => Align(
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      height: 112,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.navy950,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: p.avatarTeal,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    'OP',
                    style: TextStyle(fontSize: 8, color: p.onAvatar),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  children: [_bar(p.neutral300, 0.7), _bar(p.neutral600, 0.4)],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.navy800,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [_bar(p.neutral400, 0.5), _bar(p.neutral700, 0.75)],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 64,
              height: 20,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [p.accentFrom, p.accentTo],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.onAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
