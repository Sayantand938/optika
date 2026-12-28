import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Pill visual variants — ports the React `Pill` variant prop.
enum PillVariant {
  /// navy-700 background, white text (Ophthalmologist, Sunglass, ...).
  strong,

  /// Translucent white background, neutral-300 text (Optometrist, Frame, ...).
  subtle,
}

/// Generic label pill — port of web/src/components/Pill.tsx.
/// Fully rounded, padding h10 v2, 12px w500 text, no shadow.
/// [RoleBadge] and the product category chips compose this widget.
class Pill extends StatelessWidget {
  final String label;
  final PillVariant variant;

  const Pill({
    super.key,
    required this.label,
    this.variant = PillVariant.subtle,
  });

  @override
  Widget build(BuildContext context) {
    final strong = variant == PillVariant.strong;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: strong
            ? AppDecorations.pillStrongBg
            : AppDecorations.pillSubtleBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: strong ? AppColors.white : AppColors.neutral300,
        ),
      ),
    );
  }
}
