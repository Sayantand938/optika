import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/lenses_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../widgets/frame_entry_section.dart';
import '../widgets/order_lines_list.dart';
import '../widgets/product_picker_section.dart';

/// Product type selection for wizard step 3.
enum ProductMode {
  frame('Frame'),
  lens('Lens');

  final String label;
  const ProductMode(this.label);
}

/// Wizard step 3 'Products' — thin shell. A two-way ProductMode
/// selector (Frame / Lens) chooses the section shown: frames are
/// typed directly into [FrameEntrySection] (no catalogue), lenses are
/// picked from the catalogue via [ProductPickerSection]. Each section
/// keeps its own Add button; both line kinds can land on the same
/// order by switching modes.
///
/// The former Complete mode (one combined 'Add Complete Eyewear'
/// button adding frame + lens together) is dropped for now (owner
/// request) — the sections retain their showAddButton/addToOrder
/// hooks in case it returns.
/// Order lines and Back/Next are shared below.
class OrderStepProductsPage extends ConsumerStatefulWidget {
  const OrderStepProductsPage({super.key});

  @override
  ConsumerState<OrderStepProductsPage> createState() =>
      _OrderStepProductsPageState();
}

class _OrderStepProductsPageState
    extends ConsumerState<OrderStepProductsPage> {
  ProductMode _mode = ProductMode.frame;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(wizardItemsProvider.notifier).loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemsState = ref.watch(wizardItemsProvider);
    final itemsNotifier = ref.read(wizardItemsProvider.notifier);
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<ProductMode>(
          segments: [
            for (final m in ProductMode.values)
              ButtonSegment(value: m, label: Text(m.label)),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 16),
        if (_mode == ProductMode.frame)
          const FrameEntrySection()
        else
          const ProductPickerSection(),
        const SizedBox(height: 24),
        Text('Order lines (${itemsState.items.length})',
            style: text.labelLarge),
        const SizedBox(height: 8),
        OrderLinesList(
          items: itemsState.items,
          lenses: lenses,
          submitting: itemsState.submitting,
          onSetQuantity: itemsNotifier.setQuantity,
          onRemove: itemsNotifier.removeItem,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    ref.read(orderWizardProvider.notifier).previousStep(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    ref.read(orderWizardProvider.notifier).goToStep(4),
                child: const Text('Next'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
