import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/lenses_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../utils/format.dart';
import '../utils/product_filters.dart';
import 'lens_customize_form.dart';
import 'product_filter_bar.dart';

/// Catalogue lens picker for wizard step 3 — self-contained (own
/// filters, selection, customize form, quantity). Lenses are the only
/// catalogue products left: frames are typed directly into
/// FrameEntrySection instead.
///
/// No text search — just filter dropdowns. Products are hidden
/// inside a "Product" dropdown menu; picking filter values narrows
/// the dropdown items (cascading options). Picking a product leaves
/// the filters untouched so the list keeps all narrowed products
/// (owner request after a reported bug). Items show only the brand
/// name, the MRP (struck through) and the offer price — type, index
/// and other spec details are dropped (owner request).
class ProductPickerSection extends ConsumerStatefulWidget {
  const ProductPickerSection({super.key, this.showAddButton = true});

  /// When false the section renders no Add button of its own — the
  /// parent drove [ProductPickerSectionState.addToOrder] from one
  /// combined button in the dropped Complete mode (owner request).
  /// Retained in case Complete mode returns; always true today.
  final bool showAddButton;

  @override
  ConsumerState<ProductPickerSection> createState() =>
      ProductPickerSectionState();
}

/// Public so the parent can drive the picker from the combined
/// Complete-mode button via a [GlobalKey].
class ProductPickerSectionState extends ConsumerState<ProductPickerSection> {
  ActiveFilters _filters = {};
  String _selectedId = '';
  LensDraft? _lensDraft;

  @override
  void dispose() {
    super.dispose();
  }

  /// Whether a catalogue lens is chosen and its customize draft is
  /// ready — the dropped Complete mode's combined button checked
  /// this first. Retained in case Complete mode returns.
  bool get hasSelection => _selectedId.isNotEmpty && _lensDraft != null;

  Future<bool> addToOrder() async {
    final d = _lensDraft;
    final productId = _selectedId;
    if (d == null || productId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a lens product first')),
      );
      return false;
    }
    final notifier = ref.read(wizardItemsProvider.notifier);
    await notifier.addLensItem(
      productId,
      LensSnapshot(
        brandName: d.brandName,
        modelCode: d.modelCode,
        lensType: d.lensType,
        lensMaterial: d.lensMaterial,
        lensCoating: d.lensCoating,
        lensIndex: d.lensIndex,
        mrp: d.mrp,
        offerPrice: d.offerPrice,
        description: d.description,
      ),
      1, // quantity managed afterwards via the line's +/- steppers
    );
    if (mounted) {
      setState(() {
        _selectedId = '';
        _lensDraft = null;
        _filters = {};
      });
      final error = ref.read(wizardItemsProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final itemsState = ref.watch(wizardItemsProvider);
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final narrowed = applyFilters(lenses, lensFilterFields, _filters);
    final selectedLens = _findById(lenses, _selectedId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Lens', style: text.labelLarge),
        const SizedBox(height: 8),
        ProductFilterBar(
          products: lenses,
          fields: lensFilterFields,
          filters: _filters,
          onChanged: (k, v) => setState(() {
            _filters[k] = v;
            _selectedId = '';
          }),
          onClear: () => setState(() {
            _filters = {};
            _selectedId = '';
          }),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: ValueKey('product-dd-$_selectedId'),
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Product',
            isDense: true,
          ),
          hint: Text(
            narrowed.isEmpty ? 'No products match' : 'Choose a product',
            style: text.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
          initialValue: _selectedId.isEmpty ? null : _selectedId,
          items: [
            for (final l in narrowed)
              DropdownMenuItem(
                value: l.id,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.brandName,
                        style: text.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatInr(l.mrp),
                      style: text.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(formatInr(l.offerPrice), style: text.bodyMedium),
                  ],
                ),
              ),
          ],
          onChanged: narrowed.isEmpty
              ? null
              : (id) => setState(() {
                    if (id == null) return;
                    // Picking must NOT rewrite the filters (owner-
                    // reported bug): setting them to the picked
                    // product's values collapsed the Product list to
                    // that one product, and 'Clear all filters' then
                    // wiped the selection too. The filters stay
                    // exactly as the user set them.
                    _selectedId = id;
                  }),
        ),
        if (_selectedId.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Customize', style: text.labelLarge),
          const SizedBox(height: 8),
          LensCustomizeForm(
            key: ValueKey('lens-$_selectedId'),
            template: selectedLens,
            onDraftChanged: (d) => _lensDraft = d,
          ),
          if (widget.showAddButton) ...[
            const SizedBox(height: 8),
            FilledButton(
              onPressed: itemsState.submitting ? null : addToOrder,
              child: const Text('Add to order'),
            ),
          ],
        ],
      ],
    );
  }

  static Lens? _findById(List<Lens> items, String id) {
    for (final l in items) {
      if (l.id == id) return l;
    }
    return null;
  }
}
