import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Card wrapper shared by every wizard step — ports
/// web/src/components/WizardCard.tsx. cardGradient + cardShadow
/// surface, borderRadius 12, padding 20 (24 at >=768px). The title is
/// 18px w600 in the heading near-white; an optional description sits
/// 4px below it in 14px neutral-500; the child gets 20px top padding.
class WizardCard extends StatelessWidget {
  final String title;
  final String? description;
  final Widget child;

  const WizardCard({
    super.key,
    required this.title,
    this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // p-5 md:p-6 — 20px padding, 24px at the 768px breakpoint.
        final padding = constraints.maxWidth >= 768 ? 24.0 : 20.0;
        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            gradient: AppDecorations.cardGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppDecorations.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: AppFontSizes.title,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: 4),
                Text(
                  description!,
                  style: TextStyle(fontSize: 14, color: AppColors.neutral500),
                ),
              ],
              const SizedBox(height: 20),
              child,
            ],
          ),
        );
      },
    );
  }
}
