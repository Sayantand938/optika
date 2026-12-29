import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Maps a workflow status label ('draft', 'scheduled', ...) to its
/// semantic pill color. Unknown labels fall back to the neutral
/// onSurfaceVariant so a future status never renders unstyled.
Color statusColorFor(String label, ColorScheme scheme) {
  switch (label.toLowerCase()) {
    case 'draft':
      return statusDraftColor;
    case 'placed':
    case 'scheduled':
      return statusScheduledColor;
    case 'ready':
      return statusReadyColor;
    case 'delivered':
    case 'completed':
      return statusActiveColor;
    case 'cancelled':
      return statusCancelledColor;
    default:
      return scheme.onSurfaceVariant;
  }
}

/// Status pill for the list cards (owner-requested reference
/// designs): a stadium chip with a low-alpha tinted fill, a hairline
/// border in the semantic color, and the label in that color.
/// [showDot] prepends a small dot — the orders reference has dots,
/// the appointments reference does not. Custom-component exception
/// like RoundedAvatar; the semantic colors live in app_theme.dart
/// with the other user-requested palette exceptions.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.showDot = false});

  final String label;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = statusColorFor(label, scheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.38)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: text.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
