import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Rounded-square initials avatar — user-requested exception to the
/// stock-widgets rule (like [PremiumBottomNav]). A square tile with a
/// 25% corner radius (10dp at the default 40dp size) showing initials.
/// Fill comes from the eye-soothing pastel [avatarPalette], picked
/// deterministically from the initials so each person keeps their
/// color; text is the dark [avatarTextColor] for contrast.
class RoundedAvatar extends StatelessWidget {
  const RoundedAvatar({super.key, required this.text, this.size = 40});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: avatarColorFor(text),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: avatarTextColor,
            fontWeight: FontWeight.w600,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}
