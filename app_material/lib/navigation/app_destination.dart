import 'package:material_ui/material_ui.dart';

/// Top-level destinations of the app shell.
///
/// The [isPrimary] destinations appear in the compact bottom
/// NavigationBar; the rest are reached through the More sheet on
/// compact widths and directly from the NavigationRail on medium+.
enum AppDestination {
  dashboard('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
  orders('Orders', Icons.receipt_long_outlined, Icons.receipt_long),
  customers('Customers', Icons.contacts_outlined, Icons.contacts),
  lens('Lens', Icons.inventory_2_outlined, Icons.inventory_2),
  consultants('Consultants', Icons.people_outline, Icons.people),
  appointments('Appointments', Icons.event_outlined, Icons.event),
  shop('Shop', Icons.store_outlined, Icons.store),
  settings('Settings', Icons.settings_outlined, Icons.settings);

  const AppDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Whether this destination sits in the compact bottom bar directly.
  bool get isPrimary =>
      this == AppDestination.dashboard ||
      this == AppDestination.orders ||
      this == AppDestination.customers;
}
