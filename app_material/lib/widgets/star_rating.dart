import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Five-star loyalty rating for a customer (0 = unrated).
///
/// With [onChanged] null this is a read-only display (list cards,
/// preview screen); with a callback it becomes a tappable input (the
/// add/edit customer form). Tapping star N sets the rating to N;
/// tapping the star that matches the current rating clears it back
/// to 0 so a rating can be removed again. Filled stars use
/// [ratingStarColor]; empty stars use the M3 outline role.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 20,
  });

  /// Current rating, 0–5 (0 = unrated).
  final int value;

  /// Null → read-only display; non-null → tappable input.
  final ValueChanged<int>? onChanged;

  /// Star icon size in logical pixels.
  final double size;

  static const _max = 5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stars = [
      for (var i = 1; i <= _max; i++) _star(scheme, i),
    ];
    final onChanged = this.onChanged;
    if (onChanged == null) {
      return Semantics(
        label: value == 0 ? 'Unrated' : 'Rated $value of $_max stars',
        child: Row(mainAxisSize: MainAxisSize.min, children: stars),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  Widget _star(ColorScheme scheme, int index) {
    final filled = index <= value;
    final icon = Icon(
      filled ? Icons.star : Icons.star_border,
      size: size,
      color: filled ? ratingStarColor : scheme.outlineVariant,
    );
    final onChanged = this.onChanged;
    if (onChanged == null) return icon;
    return IconButton(
      tooltip:
          index == value ? 'Clear rating' : 'Rate $index of $_max stars',
      iconSize: size,
      onPressed: () => onChanged(index == value ? 0 : index),
      icon: icon,
    );
  }
}
