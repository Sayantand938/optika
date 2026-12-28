import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Vertical three-dot menu with Edit / Delete — port of
/// web/src/components/KebabMenu.tsx. Panel: navy-900 background,
/// navy-700 border, radius 8, elevated shadow; the icon button hovers
/// navy-800. Delete carries the destructive red and is omitted when
/// [onDelete] is null — order rows use that to keep Delete draft-only
/// while offering Export PDF on every row. [onEdit] is optional:
/// order rows are delete-only until the wizard port lands, so the Edit
/// item is omitted when no callback is given.
///
/// Callers can inject additional entries via [extraItems] (placed
/// between Edit and Delete so the destructive action stays last); their
/// values route to [onExtraSelected]. Used by the person preview screens
/// for the WhatsApp/Call actions (docs/features/whatsapp_contact.md),
/// the appointment preview for Cancel/Complete
/// (docs/features/appointments.md), and the orders table for Export PDF.
class KebabMenu extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final List<PopupMenuEntry<String>> extraItems;
  final void Function(String value)? onExtraSelected;

  const KebabMenu({
    super.key,
    this.onEdit,
    this.onDelete,
    this.extraItems = const [],
    this.onExtraSelected,
  });

  @override
  Widget build(BuildContext context) {
    return IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.neutral400,
          hoverColor: AppColors.navy800,
        ),
      ),
      child: PopupMenuButton<String>(
        tooltip: 'More actions',
        icon: const Icon(Icons.more_vert, size: 20),
        color: AppColors.navy900,
        elevation: 8,
        shadowColor: AppColors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.navy700),
        ),
        onSelected: (value) {
          if (value == 'edit') {
            onEdit?.call();
          } else if (value == 'delete') {
            onDelete?.call();
          } else {
            onExtraSelected?.call(value);
          }
        },
        itemBuilder: (context) => [
          if (onEdit != null)
            menuItem(
              'edit',
              Icon(Icons.edit_outlined, size: 16, color: AppColors.neutral200),
              'Edit',
            ),
          ...extraItems,
          if (onDelete != null)
            menuItem(
              'delete',
              Icon(Icons.delete_outline, size: 16, color: AppColors.red400),
              'Delete',
              labelColor: AppColors.red400,
            ),
        ],
      ),
    );
  }

  /// Builds a consistent menu entry: 16px icon, 12px gap, 14px label.
  /// Public so callers can build [extraItems] that match the built-ins.
  static PopupMenuItem<String> menuItem(
    String value,
    Widget icon,
    String label, {
    Color? labelColor,
  }) {
    final color = labelColor ?? AppColors.neutral200;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          // Expanded + ellipsis: long labels (e.g. "Call +91 98765…")
          // must not overflow the menu — the test font renders every
          // glyph full-width, so fixed-size Rows overflow in tests.
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
