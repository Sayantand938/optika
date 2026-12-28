import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Inline WhatsApp-active toggle for a phone field (docs/features/
/// whatsapp_contact.md). The brand glyph sits inside the input as a
/// suffix: green400 when the number is marked WhatsApp-active, muted
/// neutral600 when not. Tapping flips the flag.
class WhatsappToggle extends StatelessWidget {
  final bool active;
  final VoidCallback onToggle;

  const WhatsappToggle({
    super.key,
    required this.active,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: active
          ? 'WhatsApp active — tap to remove'
          : 'Mark this number as WhatsApp-active',
      onPressed: onToggle,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      icon: FaIcon(
        FontAwesomeIcons.whatsapp,
        size: 18,
        color: active ? AppColors.green400 : AppColors.neutral600,
      ),
    );
  }
}
