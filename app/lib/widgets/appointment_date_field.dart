import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_form_field.dart';

/// Label + read-only date field that opens the platform date picker on
/// tap — extracted from the appointment form (Rule 3 line limit).
/// Appointments may be booked in the future (unlike order dates), so
/// the picker range is wide open. The ValueKey re-syncs the displayed
/// text whenever [date] changes.
class AppointmentDateField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const AppointmentDateField({
    super.key,
    required this.date,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Date', style: AppText.label),
            Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(date),
          initialValue: formatDate(date),
          readOnly: true,
          decoration: darkInputDecoration(readOnly: true),
          style: TextStyle(fontSize: 16, color: AppColors.neutral300),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}
