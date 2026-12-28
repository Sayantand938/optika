import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../navigation/app_destination.dart';
import '../navigation/current_destination_provider.dart';
import '../providers/palette_provider.dart';
import '../screens/consultants_page.dart';
import '../screens/customers_page.dart';
import '../screens/products_page.dart';
import 'premium_bottom_nav.dart';

/// Adaptive M3 app shell — stock Material widgets only.
///
/// Window size classes (M3 canonical):
/// - compact (<600dp): floating [PremiumBottomNav] with the primary
///   destinations plus a More sheet for the rest;
/// - medium (600–839dp): [NavigationRail] with all destinations;
/// - expanded (>=840dp): extended [NavigationRail].
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _compactMax = 600;
  static const _expandedMin = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destination = ref.watch(currentDestinationProvider);
    final palette = ref.watch(paletteProvider);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < _compactMax;
    final expanded = width >= _expandedMin;
    final notifier = ref.read(currentDestinationProvider.notifier);
    final primary = [
      for (final d in AppDestination.values) if (d.isPrimary) d,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(destination.label),
        actions: [
          IconButton(
            tooltip: palette == AppPalette.monochrome
                ? 'Use system palette'
                : 'Use monochrome palette',
            icon: Icon(
              palette == AppPalette.monochrome
                  ? Icons.palette
                  : Icons.contrast,
            ),
            onPressed: () => ref.read(paletteProvider.notifier).select(
              palette == AppPalette.monochrome
                  ? AppPalette.system
                  : AppPalette.monochrome,
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (!compact)
            NavigationRail(
              extended: expanded,
              labelType: expanded
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: destination.index,
              onDestinationSelected: (i) =>
                  notifier.select(AppDestination.values[i]),
              destinations: [
                for (final d in AppDestination.values)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
          // Page content — AnimatedSwitcher gives destination
          // switches a smooth fade + subtle rise (M3 timing).
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(destination),
                child: _pageFor(context, destination),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: compact
          ? PremiumBottomNav(
              items: [
                for (final d in primary)
                  BottomNavItem(
                    icon: d.icon,
                    selectedIcon: d.selectedIcon,
                    label: d.label,
                  ),
                const BottomNavItem(
                  icon: Icons.more_horiz,
                  selectedIcon: Icons.more_horiz,
                  label: 'More',
                ),
              ],
              selectedIndex: _bottomBarIndex(destination, primary),
              onDestinationSelected: (i) =>
                  _onBottomBarTap(context, ref, i, primary),
            )
          : null,
    );
  }

  /// Page content per destination — real screens replace the
  /// placeholder one leg at a time.
  static Widget _pageFor(BuildContext context, AppDestination d) {
    return switch (d) {
      AppDestination.customers => const CustomersPage(),
      AppDestination.consultants => const ConsultantsPage(),
      AppDestination.products => const ProductsPage(),
      _ => Center(
          child: Text(
            '${d.label} — coming soon',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
    };
  }

  /// Index within the bottom bar: the destination itself when primary,
  /// otherwise the More entry (last).
  static int _bottomBarIndex(
    AppDestination destination,
    List<AppDestination> primary,
  ) {
    final index = primary.indexOf(destination);
    return index == -1 ? primary.length : index;
  }

  static void _onBottomBarTap(
    BuildContext context,
    WidgetRef ref,
    int index,
    List<AppDestination> primary,
  ) {
    if (index < primary.length) {
      ref.read(currentDestinationProvider.notifier).select(primary[index]);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in AppDestination.values)
              if (!d.isPrimary)
                ListTile(
                  leading: Icon(d.icon),
                  title: Text(d.label),
                  onTap: () {
                    ref.read(currentDestinationProvider.notifier).select(d);
                    Navigator.of(sheetContext).pop();
                  },
                ),
          ],
        ),
      ),
    );
  }
}
