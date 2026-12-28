import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_form_field.dart';

/// Label + dropdown — port of web/src/components/FormSelect.tsx.
/// Uses initialValue + ValueKey because `value` is deprecated in
/// Flutter 3.50's DropdownButtonFormField.
class FormSelect extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const FormSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppText.label),
            const Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(value),
          initialValue: value,
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.neutral100,
                  ),
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          dropdownColor: AppColors.navy900,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.neutral400),
          style: const TextStyle(fontSize: 16, color: AppColors.neutral100),
          decoration: darkInputDecoration(),
        ),
      ],
    );
  }
}
