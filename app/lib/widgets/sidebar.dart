import 'package:material_ui/material_ui.dart';

import '../navigation/app_nav.dart';
import '../theme/app_theme.dart';

/// Left navigation sidebar — port of web/src/components/Sidebar.tsx.
/// Fixed 256px on navy950; the active item sits on the accent gradient
/// with a white accent bar flush with its left end, inactive items are
/// neutral400 with a navy800 hover.
class Sidebar extends StatelessWidget {
  final PageId activePage;
  final ValueChanged<PageId> onNavigate;
  /// Mobile drawer only — shows the X close button (React `md:hidden`).
  final VoidCallback? onClose;

  const Sidebar({
    super.key,
    required this.activePage,
    required this.onNavigate,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 256,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.navy950,
        boxShadow: AppDecorations.sidebarShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 36,
                  height: 36,
                ),
                const SizedBox(width: 12),
                // Expanded + ellipsis: the row must not overflow when the
                // close button is present (test fonts render wider than
                // the real Inter font).
                Expanded(
                  child: Text(
                    'Optika',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                if (onClose != null)
                  // React mobile drawer: X close button, neutral-400 with a
                  // navy-800 hover (md:hidden ml-auto in Sidebar.tsx).
                  IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(
                        foregroundColor: AppColors.neutral400,
                        hoverColor: AppColors.navy800,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      tooltip: 'Close menu',
                      onPressed: onClose,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final item in menuItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _SidebarItem(
                      item: item,
                      active: activePage == item.id,
                      onTap: () => onNavigate(item.id),
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('v1.0.0', style: AppText.caption),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final ({PageId id, String label, IconData icon}) item;
  final bool active;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    // React: active item keeps the gradient (no hover change); inactive items
    // get hover:bg-navy-800 and hover:text-neutral-200.
    final fg = active
        ? AppColors.white
        : (_hovering ? AppColors.neutral200 : AppColors.neutral400);
    // MouseRegion + GestureDetector instead of InkWell: material_ui's ink
    // highlights render with their alpha ignored after a click (a translucent
    // hover color paints opaque), which turned the active pill solid white /
    // black on hover. Manual hover painting is deterministic and matches the
    // React CSS hover (no ripple).
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                gradient: active ? AppDecorations.accentGradient : null,
                color: !active && _hovering ? AppColors.navy800 : null,
                borderRadius: BorderRadius.circular(8),
                boxShadow: active ? AppDecorations.shadowMd : null,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Icon(widget.item.icon, size: 20, color: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.item.label,
                      maxLines: 1,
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
            if (active)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 4,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        // Rounded right end only; the left end stays flush
                        // with the left edge of the pill.
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
