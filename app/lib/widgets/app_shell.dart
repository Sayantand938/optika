import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../navigation/app_nav.dart';
import '../providers/draft_order_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/order_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/appointment_form_page.dart';
import '../screens/appointment_preview_page.dart';
import '../screens/appointments_page.dart';
import '../screens/consultant_form_page.dart';
import '../screens/consultant_preview_page.dart';
import '../screens/consultants_page.dart';
import '../screens/customer_form_page.dart';
import '../screens/customer_preview_page.dart';
import '../screens/customers_page.dart';
import '../screens/frame_form_page.dart';
import '../screens/frame_preview_page.dart';
import '../screens/lens_form_page.dart';
import '../screens/lens_preview_page.dart';
import '../screens/order_wizard_page.dart';
import '../screens/orders_page.dart';
import '../screens/products_page.dart';
import '../screens/settings_page.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'back_swipe.dart';
import 'bottom_nav.dart';
import 'coming_soon.dart';
import 'sidebar.dart';

/// App shell — port of web/src/App.tsx. On expanded (desktop) widths the
/// sidebar is always visible; below that, navigation lives in the bottom
/// nav (BottomNav). The content area switches between the active page, a
/// form screen, a preview screen, or the new-order wizard overlay,
/// exactly like the React renderPage() function. Screens not yet ported
/// (dashboard) show ComingSoon.
/// On small screens, screens with a back action (forms, previews) also
/// go back on a leftward swipe (BackSwipe).
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AppColors is a global mutable read at build time — widgets that
    // do not watch themeProvider never rebuild on a palette switch.
    // Watching here repaints the whole shell (sidebar, bottom nav,
    // content) the moment the theme changes instead of on the next
    // navigation (the rail used to stay on the old palette until a
    // menu switch marked this build dirty via appNavProvider).
    ref.watch(themeProvider);
    final nav = ref.watch(appNavProvider);
    final notifier = ref.read(appNavProvider.notifier);
    var content = _content(context, ref, notifier, nav);

    // Swipe left goes back on small screens when the screen has a back
    // action — same as its back/cancel button (React BackSwipe).
    if (!context.isExpanded) {
      if (nav.formScreen != null) {
        content = BackSwipe(onBack: notifier.closeForm, child: content);
      } else if (nav.preview != null) {
        content = BackSwipe(onBack: notifier.closePreview, child: content);
      } else if (nav.wizardOpen) {
        content = BackSwipe(onBack: notifier.closeWizard, child: content);
      }
    }

    if (context.isExpanded) {
      return Scaffold(
        backgroundColor: AppColors.navy950,
        body: Row(
          // stretch (not the default center): page roots like
          // Container -> SingleChildScrollView shrink-wrap their height
          // when content is short; with center they would float in the
          // middle of the window, leaving a large gap at the top.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Sidebar(activePage: nav.activePage, onNavigate: notifier.navigate),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.navy950,
      // No top app bar on small screens — the page heading and the
      // bottom nav's active tab already name the page (the title was
      // repeated). SafeArea keeps content clear of the status bar.
      body: SafeArea(top: true, bottom: false, child: content),
      bottomNavigationBar: BottomNav(
        activePage: nav.activePage,
        onNavigate: notifier.navigate,
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    AppNavNotifier notifier,
    AppNavState nav,
  ) {
    final form = nav.formScreen;
    if (form != null) {
      switch (form.kind) {
        case EntityKind.customer:
          return CustomerFormPage(
            editId: form.editId,
            onDone: notifier.closeForm,
          );
        case EntityKind.consultant:
          return ConsultantFormPage(
            editId: form.editId,
            onDone: notifier.closeForm,
          );
        case EntityKind.frame:
          return FrameFormPage(editId: form.editId, onDone: notifier.closeForm);
        case EntityKind.lens:
          return LensFormPage(editId: form.editId, onDone: notifier.closeForm);
        case EntityKind.appointment:
          return AppointmentFormPage(
            editId: form.editId,
            onDone: notifier.closeForm,
          );
      }
    }
    final preview = nav.preview;
    if (preview != null) {
      switch (preview.kind) {
        case EntityKind.customer:
          return CustomerPreviewPage(
            id: preview.id,
            onBack: notifier.closePreview,
            onEdit: () =>
                notifier.openForm(EntityKind.customer, editId: preview.id),
          );
        case EntityKind.consultant:
          return ConsultantPreviewPage(
            id: preview.id,
            onBack: notifier.closePreview,
            onEdit: () =>
                notifier.openForm(EntityKind.consultant, editId: preview.id),
          );
        case EntityKind.frame:
          return FramePreviewPage(
            id: preview.id,
            onBack: notifier.closePreview,
            onEdit: () =>
                notifier.openForm(EntityKind.frame, editId: preview.id),
          );
        case EntityKind.lens:
          return LensPreviewPage(
            id: preview.id,
            onBack: notifier.closePreview,
            onEdit: () =>
                notifier.openForm(EntityKind.lens, editId: preview.id),
          );
        case EntityKind.appointment:
          return AppointmentPreviewPage(
            id: preview.id,
            onBack: notifier.closePreview,
            onEdit: () =>
                notifier.openForm(EntityKind.appointment, editId: preview.id),
          );
      }
    }
    if (nav.wizardOpen) {
      return OrderWizardPage(onExit: notifier.closeWizard);
    }
    switch (nav.activePage) {
      case PageId.customers:
        return CustomersPage(
          onAdd: () => notifier.openForm(EntityKind.customer),
          onPreview: (id) => notifier.openPreview(EntityKind.customer, id),
        );
      case PageId.consultants:
        return ConsultantsPage(
          onAdd: () => notifier.openForm(EntityKind.consultant),
          onPreview: (id) => notifier.openPreview(EntityKind.consultant, id),
        );
      case PageId.appointments:
        return AppointmentsPage(
          onAdd: () => notifier.openForm(EntityKind.appointment),
          onPreview: (id) => notifier.openPreview(EntityKind.appointment, id),
        );
      case PageId.products:
        final kind = nav.productCategory == ProductCategory.frame
            ? EntityKind.frame
            : EntityKind.lens;
        return ProductsPage(
          category: nav.productCategory,
          onCategoryChanged: notifier.selectProductCategory,
          onAdd: () => notifier.openForm(kind),
          onPreview: (id) => notifier.openPreview(kind, id),
        );
      case PageId.orders:
        return OrdersPage(
          onNewOrder: () {
            // Fresh wizard state on every New order (the web app's
            // stale-state bug is fixed here in the port), then fetch the
            // next seq for the default prefix like React's mount effect.
            final wizard = ref.read(orderWizardProvider.notifier);
            wizard.reset();
            wizard.loadNextSeq();
            ref.read(orderConsultationProvider.notifier).reset();
            ref.read(orderItemsProvider.notifier).reset();
            ref.read(orderBillingProvider.notifier).reset();
            ref.read(draftOrderProvider.notifier).reset();
            notifier.openWizard();
          },
        );
      case PageId.settings:
        return const SettingsPage();
      default:
        return ComingSoon(title: nav.activePage.label);
    }
  }
}
