import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../navigation/app_destination.dart';
import '../navigation/current_destination_provider.dart';
import '../providers/auth_provider.dart';
import '../screens/appointments_page.dart';
import '../screens/consultants_page.dart';
import '../screens/customers_page.dart';
import '../screens/orders_page.dart';
import '../screens/lens_page.dart';
import '../screens/settings_page.dart';
import '../screens/shop_details_page.dart';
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
    // Staff lose the Dashboard destination (owner decision); a null
    // role (profile still loading) keeps full access so a slow fetch
    // never locks the UI.
    final role = ref.watch(currentRoleProvider);
    final destinations = [
      for (final d in AppDestination.values)
        if (role != AppRole.staff || d != AppDestination.dashboard) d,
    ];
    final effective =
        destinations.contains(destination) ? destination : destinations.first;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < _compactMax;
    final expanded = width >= _expandedMin;
    final notifier = ref.read(currentDestinationProvider.notifier);
    final primary = [
      for (final d in destinations) if (d.isPrimary) d,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(effective.label)),
      body: Row(
        children: [
          if (!compact)
            NavigationRail(
              extended: expanded,
              labelType: expanded
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: destinations.indexOf(effective),
              onDestinationSelected: (i) =>
                  notifier.select(destinations[i]),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
          // Page content — AnimatedSwitcher gives destination
          // switches a smooth pure crossfade (300ms, M3 timing);
          // a slide component looked janky, so fade only.
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: KeyedSubtree(
                key: ValueKey(effective),
                child: _pageFor(context, effective),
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
              selectedIndex: _bottomBarIndex(effective, primary),
              onDestinationSelected: (i) =>
                  _onBottomBarTap(context, ref, i, primary, destinations),
            )
          : null,
    );
  }

  /// Page content per destination — real screens replace the
  /// placeholder one leg at a time.
  static Widget _pageFor(BuildContext context, AppDestination d) {
    return switch (d) {
      AppDestination.customers => const CustomersPage(),
      AppDestination.orders => const OrdersPage(),
      AppDestination.consultants => const ConsultantsPage(),
      AppDestination.appointments => const AppointmentsPage(),
      AppDestination.lens => const LensPage(),
      AppDestination.shop => const ShopDetailsPage(),
      AppDestination.settings => const SettingsPage(),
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
    List<AppDestination> destinations,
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
            for (final d in destinations)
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
