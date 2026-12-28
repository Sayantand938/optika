import 'package:material_ui/material_ui.dart';

import '../utils/responsive.dart';
import 'app_button.dart';

/// Save / Cancel actions for the form pages. One row at every width:
/// on compact (phone) widths the two buttons share the row 50/50
/// (React: `flex-1 md:flex-none`); on wider screens they sit side by
/// side at their natural widths, as in React.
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
      return Row(
        children: [
          Expanded(child: save),
          const SizedBox(width: 12),
          Expanded(child: cancel),
        ],
      );
    }
    return Row(children: [save, const SizedBox(width: 12), cancel]);
  }
}
