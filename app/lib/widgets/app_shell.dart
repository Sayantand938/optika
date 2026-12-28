import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../navigation/app_nav.dart';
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
import '../screens/products_page.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'coming_soon.dart';
import 'sidebar.dart';

/// App shell — port of web/src/App.tsx. On expanded (desktop) widths the
/// sidebar is always visible; below that, navigation moves into a
/// Material drawer behind a hamburger app bar. The content area switches
/// between the active page, a form screen, or a preview screen, exactly
/// like the React renderPage() function. Screens not yet ported (orders,
/// settings) show ComingSoon.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(appNavProvider);
    final notifier = ref.read(appNavProvider.notifier);
    final content = _content(ref, notifier, nav);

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
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.neutral100,
        // Hairline under the mobile top bar (React: border-b border-navy-800).
        shape: const Border(
          bottom: BorderSide(color: AppColors.navy800),
        ),
        title: Row(
          children: [
            // React mobile top bar: hamburger + 28px logo + page title.
            Image.asset(
              'assets/images/logo.png',
              width: 28,
              height: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                nav.activePage.label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Open navigation menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(
        width: 256,
        backgroundColor: AppColors.navy950,
        // Drawer does not inset its child for system bars; without this the
        // Sidebar's Optika logo renders underneath the status bar on phones.
        child: SafeArea(
          child: Sidebar(
            activePage: nav.activePage,
            onNavigate: (page) {
              notifier.navigate(page);
              Navigator.of(context).maybePop(); // closes the drawer
            },
            onClose: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
      body: content,
    );
  }

  Widget _content(WidgetRef ref, AppNavNotifier notifier, AppNavState nav) {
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
          return FrameFormPage(
            editId: form.editId,
            onDone: notifier.closeForm,
          );
        case EntityKind.lens:
          return LensFormPage(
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
      }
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
      default:
        return ComingSoon(title: nav.activePage.label);
    }
  }
}
