import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/frames_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/order_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/order_format.dart';
import '../widgets/app_button.dart';
import '../widgets/product_picker.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';

/// Wizard step 3 (order lines) — port of
/// web/src/components/OrderStepProducts.tsx. Any mix of frames and
/// lenses with quantities; lines persist as they are added, so Next
/// only advances. Two panels side by side at >=1024px (React
/// lg:grid-cols-2), stacked below.
class OrderStepProducts extends ConsumerStatefulWidget {
  const OrderStepProducts({super.key});

  @override
  ConsumerState<OrderStepProducts> createState() => _OrderStepProductsState();
}

class _OrderStepProductsState extends ConsumerState<OrderStepProducts> {
  @override
  void initState() {
    super.initState();
    // Load the draft's existing lines once the first frame is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderItemsProvider.notifier).loadItems();
    });
  }

  String _productLabel(List<Frame> frames, List<Lens> lenses, String id) {
    for (final f in frames) {
      if (f.id == id) return '${f.brandName} ${f.modelCode}';
    }
    for (final l in lenses) {
      if (l.id == id) return '${l.brandName} ${l.modelCode}';
    }
    return 'Catalogue item';
  }

  @override
  Widget build(BuildContext context) {
    final itemsState = ref.watch(orderItemsProvider);
    final itemsNotifier = ref.read(orderItemsProvider.notifier);
    final framesAsync = ref.watch(framesProvider);
    final lensesAsync = ref.watch(lensesProvider);
    final frames = framesAsync.dataOrEmpty;
    final lenses = lensesAsync.dataOrEmpty;
    final loadingCatalogue = framesAsync.isLoading || lensesAsync.isLoading;
    final items = itemsState.items;
    final submitting = itemsState.submitting;

    final picker = _panel(
      title: 'Add a product',
      child: ProductPicker(
        frames: frames,
        lenses: lenses,
        loading: loadingCatalogue,
        submitting: submitting,
        onAdd: itemsNotifier.addItem,
      ),
    );
    final lines = _panel(
      title: 'Order lines (${items.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (items.isEmpty)
            Text(
              'No items yet — add a frame, a lens, or both. You can '
              'also continue without items.',
              style: TextStyle(fontSize: 14, color: AppColors.neutral500),
            )
          else
            for (final item in items)
              _lineRow(item, frames, lenses, itemsNotifier, submitting),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.navy800)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: TextStyle(fontSize: 14, color: AppColors.neutral400),
                ),
                Text(
                  formatINR(orderItemsTotal(items)),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutral100,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return WizardCard(
      title: 'Products',
      description:
          'Add frames and lenses — a full eyewear is one frame line '
          'plus one lens line; quantities allowed.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 1024) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: picker),
                    const SizedBox(width: 16),
                    Expanded(child: lines),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [picker, const SizedBox(height: 16), lines],
              );
            },
          ),
          WizardActions(
            error: itemsState.error,
            hint: 'Lines save as you add them — Next just moves on.',
            children: [
              AppButton(
                label: 'Next →',
                onTap: () => ref.read(orderWizardProvider.notifier).goToStep(4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _panel({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.navy800),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.neutral300,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _lineRow(
    OrderItem item,
    List<Frame> frames,
    List<Lens> lenses,
    OrderItemsNotifier notifier,
    bool submitting,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _productLabel(frames, lenses, item.productId),
                  style: TextStyle(fontSize: 14, color: AppColors.neutral200),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navy800,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.productType.label,
                    style: TextStyle(fontSize: 12, color: AppColors.neutral300),
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepButton(
                icon: Icons.remove,
                tooltip: 'Decrease quantity',
                onTap: submitting || item.quantity <= 1
                    ? null
                    : () => notifier.setQuantity(item.id, item.quantity - 1),
              ),
              SizedBox(
                width: 24,
                child: Text(
                  '${item.quantity}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.neutral100),
                ),
              ),
              _stepButton(
                icon: Icons.add,
                tooltip: 'Increase quantity',
                onTap: submitting
                    ? null
                    : () => notifier.setQuantity(item.id, item.quantity + 1),
              ),
            ],
          ),
          SizedBox(
            width: 80,
            child: Text(
              formatINR(item.lineTotal),
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, color: AppColors.neutral200),
            ),
          ),
          _stepButton(
            icon: Icons.close,
            tooltip: 'Remove line',
            color: AppColors.neutral500,
            onTap: submitting ? null : () => notifier.removeItem(item.id),
          ),
        ],
      ),
    );
  }

  /// Compact ~28px icon button (React's p-1.5 buttons) — IconButton's
  /// 48px minimum made the line row overflow on narrow screens.
  Widget _stepButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
    Color? color,
  }) {
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onTap == null ? 0.3 : 1.0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 16, color: color ?? AppColors.neutral400),
          ),
        ),
      ),
    );
  }
}
