import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Vertical three-dot menu with Edit / Delete — port of
/// web/src/components/KebabMenu.tsx. Panel: navy-900 background,
/// navy-700 border, radius 8, elevated shadow; the icon button hovers
/// navy-800. Delete carries the destructive red. [onEdit] is optional:
/// order rows are delete-only until the wizard port lands, so the Edit
/// item is omitted when no callback is given.
class KebabMenu extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback onDelete;

  const KebabMenu({super.key, this.onEdit, required this.onDelete});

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
          if (value == 'edit') onEdit?.call();
          if (value == 'delete') onDelete();
        },
        itemBuilder: (context) => [
          if (onEdit != null)
            PopupMenuItem(
              value: 'edit',
              child: _item(Icons.edit_outlined, 'Edit', AppColors.neutral200),
            ),
          PopupMenuItem(
            value: 'delete',
            child: _item(Icons.delete_outline, 'Delete', AppColors.red400),
          ),
        ],
      ),
    );
  }

  static Widget _item(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(fontSize: 14, color: color)),
      ],
    );
  }
}
