import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// "Fields marked * are required" hint shown above both person forms —
/// ports the React subtitle in CustomerFormPage/ConsultantFormPage.
class RequiredHint extends StatelessWidget {
  const RequiredHint({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        style: AppText.bodySmall,
        children: [
          TextSpan(text: 'Fields marked '),
          TextSpan(
            text: '*',
            style: TextStyle(color: AppColors.neutral400),
          ),
          TextSpan(text: ' are required'),
        ],
      ),
    );
  }
}
