import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shared dark input decoration — ports the React `inputClass` /
/// `readOnlyInputClass` Tailwind styles (inputFieldSurface recipe:
/// neutral-900 fill, hairline border, rounded-lg, white focus ring;
/// read-only uses the neutral-800 fill).
InputDecoration darkInputDecoration({String? hintText, bool readOnly = false}) {
  OutlineInputBorder border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(fontSize: 16, color: AppColors.neutral600),
    filled: true,
    fillColor: readOnly
        ? AppDecorations.inputFillReadOnly
        : AppDecorations.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: border(AppDecorations.hairline),
    enabledBorder: border(AppDecorations.hairline),
    focusedBorder: border(AppDecorations.focusRing, width: 2),
  );
}

/// Label + text input — port of web/src/components/FormField.tsx.
/// `fullWidth` is read by [FormGrid] to span both columns.
class AppFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool required;
  final bool multiline;
  final bool fullWidth;
  final bool readOnly;
  final String? Function(String?)? validator;

  const AppFormField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.required = false,
    this.multiline = false,
    this.fullWidth = false,
    this.readOnly = false,
    this.validator,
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
            if (readOnly)
              const Text(' (auto-generated)', style: AppText.caption)
            else if (required)
              const Text(' *', style: AppText.label)
            else
              const Text(' (optional)', style: AppText.caption),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: multiline ? 3 : 1,
          readOnly: readOnly,
          validator: validator,
          style: TextStyle(
            fontSize: 16,
            color: readOnly ? AppColors.neutral300 : AppColors.neutral100,
          ),
          cursorColor: AppColors.neutral100,
          decoration: darkInputDecoration(
            hintText: hintText,
            readOnly: readOnly,
          ),
        ),
      ],
    );
  }
}

/// Validator for required text fields (ports the HTML `required` attribute).
String? requiredValidator(String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required';
  return null;
}
