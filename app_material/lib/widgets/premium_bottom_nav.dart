import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One destination in the [PremiumBottomNav] — plain data.
class BottomNavItem {
  const BottomNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating pill bottom navigation — the one custom component in the
/// project (user-requested exception to the stock-widgets rule,
/// scoped to the compact bottom nav only).
///
/// Premium treatment: a floating rounded bar inset from the screen
/// edges, tonal `surfaceContainerHigh` fill, hairline `outlineVariant`
/// border, soft lifted shadow — the bar itself follows the 25% corner
/// rule (25% of its height) — and a rounded-square selection pill
/// (32dp tile, 25% corners, same ratio as the RoundedAvatar, sized
/// tight around the icon to keep the icon-label gap small) that
/// **slides** between destinations (AnimatedPositioned) while the
/// icon crossfades and the label color/weight animate. The selected
/// destination uses the user-requested white accent ([navAccent]) for
/// the pill, with [onNavAccent] for the icon on the pill; the selected
/// label is white on dark bars and near-black on light bars so it
/// stays readable. Tap feedback
/// is the selection animation itself — no ink ripple (user-requested).
/// Other colors come from M3 `colorScheme` roles; motion uses M3
/// emphasized-decelerate timing (300ms ease-out-cubic).
class PremiumBottomNav extends StatelessWidget {
  const PremiumBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<BottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _height = 64.0;
  static const _duration = Duration(milliseconds: 300);
  static const _curve = Curves.easeOutCubic;

  /// Square selection pill — 32dp tile with 25% corners (8dp), the
  /// same corner ratio as the RoundedAvatar. Sized tight around the
  /// icon so the icon-to-label gap stays small.
  static const _pillSize = 32.0;
  static const _pillTop = 7.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Material(
          color: scheme.surfaceContainerHigh,
          elevation: 6,
          shadowColor: scheme.shadow.withValues(alpha: 0.15),
          shape: RoundedRectangleBorder(
            // The floating bar follows the same 25% corner rule
            // (25% of its height) as the pill and the avatars.
            borderRadius: BorderRadius.circular(_height * 0.25),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    // Sliding selection pill — glides between items.
                    AnimatedPositioned(
                      duration: _duration,
                      curve: _curve,
                      left: selectedIndex * itemWidth +
                          (itemWidth - _pillSize) / 2,
                      top: _pillTop,
                      width: _pillSize,
                      height: _pillSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: navAccent,
                          borderRadius:
                              BorderRadius.circular(_pillSize * 0.25),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(child: _item(context, i)),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final item = items[index];
    final selected = index == selectedIndex;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        // No InkWell: the stock ripple/highlight flash looked like a
        // second selected pill (user-reported). The sliding neon pill
        // + icon crossfade are the tap feedback instead.
        behavior: HitTestBehavior.opaque,
        onTap: () => onDestinationSelected(index),
        child: Padding(
          padding: const EdgeInsets.only(top: _pillTop),
          child: Column(
            children: [
              SizedBox(
                height: _pillSize,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: _duration,
                    child: Icon(
                      key: ValueKey(selected),
                      selected ? item.selectedIcon : item.icon,
                      size: 24,
                      color: selected
                          ? onNavAccent
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: _duration,
                curve: _curve,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? (scheme.brightness == Brightness.dark
                          ? navAccent
                          : onNavAccent)
                      : scheme.onSurfaceVariant,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
