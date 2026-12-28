import 'package:material_ui/material_ui.dart';

import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'theme_swatch.dart';

/// One theme option card on the Settings page — port of the ThemeCard
/// in web/src/components/SettingsPage.tsx. Shows a live [ThemeSwatch]
/// painted from the option's own palette, the name, the description,
/// and a check badge when active.
class ThemeCard extends StatelessWidget {
  final ThemeOption option;
  final bool active;
  final VoidCallback onTap;

  const ThemeCard({
    super.key,
    required this.option,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = appThemePresets[option.id]!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navy900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? AppColors.white : AppColors.neutral800,
          width: active ? 2 : 1,
        ),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ThemeSwatch(palette: palette),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.name,
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    if (active)
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColors.accentFrom,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 14,
                          color: AppColors.onAccent,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  option.description,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColors.neutral500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
