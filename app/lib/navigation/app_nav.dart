import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Top-level pages of the app shell — mirrors web/src/types.ts MENU_ITEMS.
enum PageId {
  dashboard,
  orders,
  appointments,
  products,
  consultants,
  customers,
  settings,
}

/// Entity kinds that have form/preview screens — mirrors App.tsx EntityKind.
enum EntityKind { customer, consultant, frame, lens, appointment }

/// Products page segmented toggle — mirrors App.tsx productCategory state.
/// Lives in nav state (not inside the page) so it survives navigation,
/// exactly like the separate useState in React.
enum ProductCategory { frame, lens }

/// A form screen overlay: create (editId == null) or edit an entity.
class FormScreen {
  final EntityKind kind;
  final String? editId;
  const FormScreen(this.kind, {this.editId});
}

/// A preview screen overlay for a single entity.
class PreviewTarget {
  final EntityKind kind;
  final String id;
  const PreviewTarget(this.kind, this.id);
}

/// Navigation state — a faithful port of the useState triple in web App.tsx:
/// activePage + formScreen + preview, plus the productCategory useState
/// and the wizardOpen flag for the new-order wizard overlay.
/// Not a router, by design.
class AppNavState {
  final PageId activePage;
  final FormScreen? formScreen;
  final PreviewTarget? preview;
  final ProductCategory productCategory;
  final bool wizardOpen;

  const AppNavState({
    this.activePage = PageId.dashboard,
    this.formScreen,
    this.preview,
    this.productCategory = ProductCategory.frame,
    this.wizardOpen = false,
  });
}

class AppNavNotifier extends Notifier<AppNavState> {
  @override
  AppNavState build() => const AppNavState();

  void navigate(PageId page) {
    state = AppNavState(
      activePage: page,
      productCategory: state.productCategory,
    );
  }

  void openForm(EntityKind kind, {String? editId}) {
    state = AppNavState(
      activePage: state.activePage,
      formScreen: FormScreen(kind, editId: editId),
      productCategory: state.productCategory,
    );
  }

  void closeForm() {
    state = AppNavState(
      activePage: state.activePage,
      preview: state.preview,
      productCategory: state.productCategory,
    );
  }

  void openPreview(EntityKind kind, String id) {
    state = AppNavState(
      activePage: state.activePage,
      preview: PreviewTarget(kind, id),
      productCategory: state.productCategory,
    );
  }

  void closePreview() {
    state = AppNavState(
      activePage: state.activePage,
      formScreen: state.formScreen,
      productCategory: state.productCategory,
    );
  }

  /// Opens the new-order wizard overlay (replaces any form/preview
  /// overlay). Any other transition reconstructs the state without
  /// wizardOpen, which closes the wizard.
  void openWizard() {
    state = AppNavState(
      activePage: state.activePage,
      wizardOpen: true,
      productCategory: state.productCategory,
    );
  }

  /// Closes the wizard overlay, returning to the active page.
  void closeWizard() {
    state = AppNavState(
      activePage: state.activePage,
      productCategory: state.productCategory,
    );
  }

  /// Frames/Lenses segmented toggle on the Products page.
  void selectProductCategory(ProductCategory category) {
    state = AppNavState(
      activePage: state.activePage,
      formScreen: state.formScreen,
      preview: state.preview,
      productCategory: category,
    );
  }
}

final appNavProvider = NotifierProvider<AppNavNotifier, AppNavState>(
  AppNavNotifier.new,
);

/// Sidebar menu entries: id, label, icon (Lucide icons mapped to Material).
final menuItems = <({PageId id, String label, IconData icon})>[
  (id: PageId.dashboard, label: 'Dashboard', icon: Icons.grid_view_rounded),
  (id: PageId.orders, label: 'Orders', icon: Icons.inventory_2_outlined),
  (id: PageId.appointments, label: 'Appointments', icon: Icons.event_available_outlined),
  (id: PageId.products, label: 'Products', icon: Icons.visibility_outlined),
  (id: PageId.consultants, label: 'Consultants', icon: Icons.groups_outlined),
  (id: PageId.customers, label: 'Customers', icon: Icons.contact_page_outlined),
  (id: PageId.settings, label: 'Settings', icon: Icons.settings_outlined),
];

extension PageIdLabel on PageId {
  String get label => menuItems.firstWhere((m) => m.id == this).label;
}
