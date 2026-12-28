import 'package:material_ui/material_ui.dart';

/// Rounded-square initials avatar — user-requested exception to the
/// stock-widgets rule (like [PremiumBottomNav]). A square tile with a
/// 25% corner radius (10dp at the default 40dp size) showing initials,
/// colored from M3 roles exactly like the stock CircleAvatar it
/// replaces (primaryContainer fill, onPrimaryContainer text).
class RoundedAvatar extends StatelessWidget {
  const RoundedAvatar({super.key, required this.text, this.size = 40});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}
