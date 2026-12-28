import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Square "add" action button — port of web/src/components/AddButton.tsx.
/// Accent gradient (navy-800 → navy-700) with a white plus icon, radius 8,
/// elevated. Place inside an AspectRatio(aspectRatio: 1) within an
/// IntrinsicHeight row so it stretches to the search bar's height, as in
/// the React design.
class AddButton extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;

  const AddButton({super.key, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(8);
    return Container(
      decoration: BoxDecoration(
        gradient: AppDecorations.accentGradient,
        borderRadius: borderRadius,
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          hoverColor: AppDecorations.rowHover,
          child: Tooltip(
            message: tooltip,
            child: const Center(
              child: Icon(Icons.add, size: 20, color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
