import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'app_button.dart';

/// "X not found." + Back button — the React `editId && !existing` branch
/// (form pages) and the preview not-found state, shared so the wording
/// and layout stay identical everywhere.
class NotFoundView extends StatelessWidget {
  final String message;
  final VoidCallback onBack;
  final String backLabel;

  const NotFoundView({
    super.key,
    required this.message,
    required this.onBack,
    this.backLabel = 'Back',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      alignment: Alignment.topLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(fontSize: 16, color: AppColors.neutral400),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: backLabel,
            variant: AppButtonVariant.secondary,
            dense: true,
            onTap: onBack,
          ),
        ],
      ),
    );
  }
}
