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
  complete('Complete'),
  frame('Frame'),
  lens('Lens');

  final String label;
  const ProductMode(this.label);
}

/// Wizard step 3 'Products' — thin shell. A three-way ProductMode
/// selector (Complete / Frame / Lens) chooses the sections shown:
/// frames are typed directly into [FrameEntrySection] (no catalogue),
/// lenses are picked from the catalogue via [ProductPickerSection].
/// Complete stacks both under ONE combined 'Add Complete Eyewear'
/// button (owner request) — no per-section Add buttons there.
/// Order lines and Back/Next are shared below.
class OrderStepProductsPage extends ConsumerStatefulWidget {
  const OrderStepProductsPage({super.key});

  @override
  ConsumerState<OrderStepProductsPage> createState() =>
      _OrderStepProductsPageState();
}

class _OrderStepProductsPageState
    extends ConsumerState<OrderStepProductsPage> {
  ProductMode _mode = ProductMode.complete;
  final _frameKey = GlobalKey<FrameEntrySectionState>();
  final _lensKey = GlobalKey<ProductPickerSectionState>();

  /// Complete mode's single Add button (owner request): adds the
  /// frame line and the lens line together. Nothing is added when no
  /// lens is chosen yet, and an invalid frame form blocks the lens
  /// line too (Complete = both, never one half alone).
  Future<void> _addCompleteEyewear() async {
    final lens = _lensKey.currentState;
    if (lens == null || !lens.hasSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a lens product first')),
      );
      return;
    }
    final frame = _frameKey.currentState;
    if (frame == null) return;
    final frameAdded = await frame.addToOrder();
    if (!frameAdded || !mounted) return;
    await lens.addToOrder();
  }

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
        if (_mode == ProductMode.complete) ...[
          FrameEntrySection(key: _frameKey, showAddButton: false),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          ProductPickerSection(key: _lensKey, showAddButton: false),
          const SizedBox(height: 16),
          FilledButton(
            onPressed:
                itemsState.submitting ? null : _addCompleteEyewear,
            child: const Text('Add Complete Eyewear'),
          ),
        ] else if (_mode == ProductMode.frame)
          FrameEntrySection(key: _frameKey)
        else
          ProductPickerSection(key: _lensKey),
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
