import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Avatar size presets — ports the React `size` prop ('sm' | 'lg').
enum AvatarSize {
  /// Table rows: 32px block, radius 8, 14px initials.
  sm,

  /// Preview headers: 64px block, radius 16, 24px initials.
  lg,
}

/// Initials avatar for people — port of web/src/components/Avatar.tsx.
/// No image data is stored: the initials come from the name and the
/// background color is derived deterministically from the full name
/// ("$firstName $lastName", 32-bit hash mod 6), so a person keeps the
/// same color in every table and preview.
class Avatar extends StatelessWidget {
  final String firstName;
  final String lastName;
  final AvatarSize size;

  const Avatar({
    super.key,
    required this.firstName,
    required this.lastName,
    this.size = AvatarSize.sm,
  });

  /// Muted lens-coating tints, in the React AVATAR_COLOR_CLASSES order.
  /// A getter, not a static final: the colors must be re-read from the
  /// ACTIVE palette on every build so a theme switch re-colors avatars
  /// (a static final would snapshot the first theme's colors forever).
  static List<Color> get _colors => [
    AppColors.avatarTeal,
    AppColors.avatarViolet,
    AppColors.avatarAmber,
    AppColors.avatarGreen,
    AppColors.avatarRose,
    AppColors.avatarBlue,
  ];

  /// Deterministic non-negative 32-bit hash (ports React hashName).
  static int _hashName(String name) {
    var hash = 0;
    for (final codeUnit in name.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0xFFFFFFFF;
    }
    return hash;
  }

  @override
  Widget build(BuildContext context) {
    final first = firstName.trim();
    final last = lastName.trim();
    final initials = [
      if (first.isNotEmpty) first[0],
      if (last.isNotEmpty) last[0],
    ].join().toUpperCase();
    final color = _colors[_hashName('$firstName $lastName') % _colors.length];
    final dimension = size == AvatarSize.lg ? 64.0 : 32.0;
    final radius = size == AvatarSize.lg ? 16.0 : 8.0;
    final fontSize = size == AvatarSize.lg ? 24.0 : 14.0;
    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        // React Avatar: shadow-md shadow-black/40.
        boxShadow: AppDecorations.shadowMd,
      ),
      child: Center(
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            // Initials sit on the saturated avatar colors, which keep
            // their hues in every theme — use onAvatar (always
            // contrast-correct), not white (which inverts in light
            // themes). Mirrors the web's text-on-avatar.
            color: AppColors.onAvatar,
          ),
        ),
      ),
    );
  }
}
