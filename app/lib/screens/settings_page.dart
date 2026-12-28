import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dropdown_manager.dart';
import '../widgets/theme_card.dart';

/// Settings page — port of web/src/components/SettingsPage.tsx.
/// Theme cards show a live miniature of each theme painted from that
/// theme's generated palette (ThemeSwatch), so previews always show
/// true colors regardless of the active theme.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(themeProvider);
    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1024),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: AppFontSizes.h2,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Make Optika yours.',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'APPEARANCE',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w500,
                    color: AppColors.neutral400,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Mirrors the web grid: 1 column on phones,
                    // 2 on tablets, 4 on wide screens.
                    final width = constraints.maxWidth;
                    final perRow = width < 600 ? 1 : (width < 1200 ? 2 : 4);
                    final rows = <Widget>[];
                    for (var i = 0; i < themeOptions.length; i += perRow) {
                      if (i > 0) rows.add(const SizedBox(height: 16));
                      rows.add(
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var j = i;
                                j < i + perRow && j < themeOptions.length;
                                j++) ...[
                              Expanded(
                                child: ThemeCard(
                                  option: themeOptions[j],
                                  active: activeId == themeOptions[j].id,
                                  onTap: () => ref
                                      .read(themeProvider.notifier)
                                      .setTheme(themeOptions[j].id),
                                ),
                              ),
                              if (j < i + perRow - 1 &&
                                  j < themeOptions.length - 1)
                                const SizedBox(width: 16),
                            ],
                          ],
                        ),
                      );
                    }
                    return Column(children: rows);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'The theme applies instantly and is remembered on this device.',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColors.neutral600,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'DROPDOWNS',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w500,
                    color: AppColors.neutral400,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage the option lists used across the app\'s forms. '
                  'Renaming an option updates every record that uses it; '
                  'deleting is blocked while records still reference it.',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColors.neutral500,
                  ),
                ),
                const SizedBox(height: 12),
                const DropdownManager(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
