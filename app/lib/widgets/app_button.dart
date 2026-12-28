import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Button variants ported from the React design's button surfaces
/// (web/src/theme/surfaces.ts primaryButtonSurface / secondaryButtonSurface).
enum AppButtonVariant {
  /// Accent gradient (navy-800 → navy-700), white text, shadow.
  primary,

  /// navy-800 background, neutral-200 text (cancel / back actions).
  secondary,
}

/// Shared elevated button — ports the React button classNames:
/// `px-5 py-2.5 rounded-lg font-medium shadow-md` (forms) and the
/// denser `px-4 py-2` back buttons (previews).
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool dense;

  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = variant == AppButtonVariant.primary;
    final fg = primary ? AppColors.onAccent : AppColors.neutral200;
    final padding = dense
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
        : const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
    final borderRadius = BorderRadius.circular(8);
    return Container(
      decoration: BoxDecoration(
        gradient: primary ? AppDecorations.accentGradient : null,
        color: primary ? null : AppColors.navy800,
        borderRadius: borderRadius,
        boxShadow: primary
          ? AppDecorations.shadowMdStrong
          : AppDecorations.shadowMd,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          hoverColor: primary ? AppDecorations.rowHover : AppColors.navy700,
          child: Padding(
            padding: padding,
            // Center wraps the content row so the label stays centered
            // when the button is stretched (e.g. the 50/50 form actions
            // on compact widths); in natural-width rows it shrink-wraps
            // and changes nothing. Flexible + ellipsis keeps long labels
            // from overflowing narrow half-width buttons.
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
