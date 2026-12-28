import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_form_field.dart';

/// Label + dropdown whose options are (id, label) pairs: the menu shows
/// the label but the value carried is the id. Used by the appointment
/// form for the customer / consultant pickers — [FormSelect] carries
/// the label itself, which cannot key a foreign-key reference.
/// A null [value] shows the [hintText] (nothing selected yet).
class IdSelect extends StatelessWidget {
  final String label;
  final String? value;
  final List<({String id, String label})> options;
  final ValueChanged<String> onChanged;
  final String? hintText;

  const IdSelect({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hintText,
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
            Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(value),
          initialValue: value,
          isExpanded: true,
          hint: hintText == null
              ? null
              : Text(
                  hintText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.neutral600,
                  ),
                ),
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option.id,
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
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
          icon: Icon(Icons.arrow_drop_down, color: AppColors.neutral400),
          style: TextStyle(fontSize: 16, color: AppColors.neutral100),
          decoration: darkInputDecoration(),
        ),
      ],
    );
  }
}
