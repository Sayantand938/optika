import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Read-only derived Description field on the product forms — ports the
/// React readOnly FormField in FrameFormPage/LensFormPage.
///
/// Built from the live string (no TextEditingController) so it
/// re-renders on every keystroke via the parent's ListenableBuilder
/// without leaking controllers. Visuals mirror
/// darkInputDecoration(readOnly: true): inputFillReadOnly fill,
/// hairline border, radius 8.
class DerivedDescriptionField extends StatelessWidget {
  final String text;
  final String hintText;

  const DerivedDescriptionField({
    super.key,
    required this.text,
    this.hintText = 'Auto-fills from the properties above',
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
            Text('Description', style: AppText.label),
            const Text(' (auto-generated)', style: AppText.caption),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppDecorations.inputFillReadOnly,
            border: Border.all(color: AppDecorations.hairline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text.isEmpty ? hintText : text,
            style: TextStyle(
              fontSize: 16,
              color: text.isEmpty
                  ? AppColors.neutral600
                  : AppColors.neutral300,
            ),
          ),
        ),
      ],
    );
  }
}
