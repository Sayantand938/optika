import 'package:material_ui/material_ui.dart';

import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';

/// Primary destinations sit directly on the bar; the rest live in the
/// More sheet (mirrors web/src/components/BottomNav.tsx).
const primaryPageIds = [PageId.dashboard, PageId.orders, PageId.customers];

/// Bottom navigation — replaces the burger menu below the expanded
/// breakpoint. Big screens keep the side rail (Sidebar). Primary items
/// (Dashboard, Orders, Customers) sit on the bar; the remaining items
/// open in the More sheet above it. The active item carries a white
/// accent bar on the top edge, echoing the sidebar.
class BottomNav extends StatelessWidget {
  final PageId activePage;
  final ValueChanged<PageId> onNavigate;

  const BottomNav({
    super.key,
    required this.activePage,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final primary = menuItems.where((m) => primaryPageIds.contains(m.id));
    final more = menuItems.where((m) => !primaryPageIds.contains(m.id)).toList();
    final moreActive = more.any((m) => m.id == activePage);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.navy950,
        border: Border(top: BorderSide(color: AppColors.navy800)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final item in primary)
              Expanded(
                child: _NavItem(
                  item: item,
                  active: activePage == item.id,
                  tooltip: 'Go to ${item.label}',
                  onTap: () => onNavigate(item.id),
                ),
              ),
            Expanded(
              child: _NavItem(
                item: (
                  id: PageId.settings,
                  label: 'More',
                  icon: Icons.more_horiz,
                ),
                active: moreActive,
                tooltip: 'More destinations',
                onTap: () => _openMoreSheet(context, more),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// More sheet — the remaining destinations, port of the React sheet:
  /// navy-900 panel, active row on the accent gradient with the white
  /// accent bar flush left.
  void _openMoreSheet(
    BuildContext context,
    List<({PageId id, String label, IconData icon})> more,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.navy900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in more)
              _SheetRow(
                item: item,
                active: activePage == item.id,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onNavigate(item.id);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final ({PageId id, String label, IconData icon}) item;
  final bool active;
  final String tooltip;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.active,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.white : AppColors.neutral400;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          // Opaque press feedback — translucent ink colors render with
          // their alpha ignored after a click in material_ui.
          splashColor: AppColors.navy800,
          highlightColor: AppColors.navy800,
          child: Stack(
            // Center the shrink-wrapped column within the cell (Stack
            // defaults to topStart, which left-aligns the items).
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 20, color: fg),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
              if (active)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 2,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  final ({PageId id, String label, IconData icon}) item;
  final bool active;
  final VoidCallback onTap;

  const _SheetRow({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          splashColor: AppColors.navy800,
          highlightColor: AppColors.navy800,
          child: Container(
            decoration: BoxDecoration(
              gradient: active ? AppDecorations.accentGradient : null,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (active)
                  // White accent bar flush with the left end of the row.
                  Container(
                    width: 4,
                    height: 24,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(12),
                      ),
                    ),
                  ),
                Icon(
                  item.icon,
                  size: 20,
                  color: active ? AppColors.white : AppColors.neutral300,
                ),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: active ? AppColors.white : AppColors.neutral300,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
