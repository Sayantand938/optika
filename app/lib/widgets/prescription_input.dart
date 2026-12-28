import 'package:material_ui/material_ui.dart';

import '../providers/order_consultation_provider.dart';
import '../theme/app_theme.dart';
import 'app_form_field.dart';
import 'form_grid.dart';

/// Prescription input for wizard step 2 — port of
/// web/src/components/PrescriptionInput.tsx.
///
/// Deliberate simplification: the React `<fieldset>`/`<legend>` renders
/// the "Prescription *" label on the border; here it is a plain label
/// Text above the bordered container.
///
/// The number fields use `initialValue` + `onChanged` with NO
/// TextEditingControllers (keeps the widget stateless). This is safe:
/// the values map only changes via onChanged while the widget is
/// mounted, and any reset happens before the widget is mounted.
class PrescriptionInput extends StatelessWidget {
  final Map<PrescriptionField, String> values;
  final void Function(PrescriptionField field, String value) onChanged;

  const PrescriptionInput({
    super.key,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Prescription *', style: AppText.label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.navy800),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(16),
          child: FormGrid(
            fields: [
              (
                child: _EyeFields(
                  title: 'Right eye (OD)',
                  sph: PrescriptionField.odSph,
                  cyl: PrescriptionField.odCyl,
                  axis: PrescriptionField.odAxis,
                  values: values,
                  onChanged: onChanged,
                ),
                fullWidth: false,
              ),
              (
                child: _EyeFields(
                  title: 'Left eye (OS)',
                  sph: PrescriptionField.osSph,
                  cyl: PrescriptionField.osCyl,
                  axis: PrescriptionField.osAxis,
                  values: values,
                  onChanged: onChanged,
                ),
                fullWidth: false,
              ),
              (
                child: _PrescriptionNumberField(
                  field: PrescriptionField.pd,
                  value: values[PrescriptionField.pd],
                  onChanged: onChanged,
                ),
                fullWidth: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One eye's SPH/CYL/AXIS group — port of the React `EyeFields`
/// private component (bg-navy-900/50 rounded box).
class _EyeFields extends StatelessWidget {
  final String title;
  final PrescriptionField sph;
  final PrescriptionField cyl;
  final PrescriptionField axis;
  final Map<PrescriptionField, String> values;
  final void Function(PrescriptionField field, String value) onChanged;

  const _EyeFields({
    required this.title,
    required this.sph,
    required this.cyl,
    required this.axis,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fields = [sph, cyl, axis];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navy900.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.neutral400,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < fields.length; i++) ...[
            _PrescriptionNumberField(
              field: fields[i],
              value: values[fields[i]],
              onChanged: onChanged,
            ),
            if (i < fields.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Label row + number TextFormField for one prescription field —
/// port of the React `FormField` usage inside PrescriptionInput.
class _PrescriptionNumberField extends StatelessWidget {
  final PrescriptionField field;
  final String? value;
  final void Function(PrescriptionField field, String value) onChanged;

  const _PrescriptionNumberField({
    required this.field,
    required this.value,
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
            Text(field.label, style: AppText.label),
            Text(' *', style: AppText.label),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(field),
          initialValue: value,
          // signed+decimal: SPH/CYL are negative and PD can be x.5 —
          // the plain number pad offers neither '-' nor '.' on phones.
          keyboardType: TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          decoration: darkInputDecoration(hintText: field.hint),
          style: TextStyle(fontSize: 16, color: AppColors.neutral100),
          cursorColor: AppColors.neutral100,
          onChanged: (v) => onChanged(field, v),
        ),
      ],
    );
  }
}
