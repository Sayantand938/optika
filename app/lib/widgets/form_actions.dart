import 'package:material_ui/material_ui.dart';

import '../utils/responsive.dart';
import 'app_button.dart';

/// Save / Cancel actions for the form pages. On compact (phone) widths
/// the buttons stack full-width — two labels side by side overflow
/// narrow screens; on wider screens they sit in a row, as in React.
class FormActions extends StatelessWidget {
  final String saveLabel;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const FormActions({
    super.key,
    required this.saveLabel,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final save = AppButton(label: saveLabel, onTap: onSave);
    final cancel = AppButton(
      label: 'Cancel',
      variant: AppButtonVariant.secondary,
      onTap: onCancel,
    );
    if (context.isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [save, const SizedBox(height: 12), cancel],
      );
    }
    return Row(children: [save, const SizedBox(width: 12), cancel]);
  }
}
