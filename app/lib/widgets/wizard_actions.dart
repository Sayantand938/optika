import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shared action row for every wizard step — ports
/// web/src/components/WizardActions.tsx. 24px top padding; when
/// [error] is set, a tinted red banner (red-400 at 30% border / 10%
/// background, matching the app's red400 tints) sits above the row
/// with a 16px bottom margin. The row is a Wrap (12px spacing) of the
/// action [children] plus an optional 12px neutral-500 [hint].
class WizardActions extends StatelessWidget {
  final String? error;
  final String? hint;
  final List<Widget> children;

  const WizardActions({
    super.key,
    this.error,
    this.hint,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.red400.withValues(alpha: 0.3),
                  ),
                  color: AppColors.red400.withValues(alpha: 0.1),
                ),
                child: Text(
                  error!,
                  style: TextStyle(fontSize: 14, color: AppColors.red400),
                ),
              ),
            ),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...children,
              if (hint != null)
                Text(
                  hint!,
                  style: TextStyle(fontSize: 12, color: AppColors.neutral500),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
