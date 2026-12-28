import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/order_format.dart';
import '../utils/product_filters.dart';
import 'app_button.dart';
import 'app_form_field.dart';
import 'product_filter_bar.dart';
import 'product_picker_row.dart';

const _emptyMessage =
    'No products match — loosen the filters or add products from the Products page first.';

/// Accessors for one product type (Frame or Lens); picker stays generic.
class _ProductSource<T> {
  final List<T> products;
  final List<FilterField<T>> fields;
  final String Function(T) id;
  final String Function(T) title; // '${brandName} ${modelCode}'
  final String Function(T) spec;
  final double Function(T) price;

  const _ProductSource(
    this.products,
    this.fields,
    this.id,
    this.title,
    this.spec,
    this.price,
  );
}

/// Product picker for wizard step 3 — Flutter port of
/// web/src/components/ProductPicker.tsx (toggle, filters, search, Add).
class ProductPicker extends StatefulWidget {
  final List<Frame> frames;
  final List<Lens> lenses;
  final bool loading;
  final bool submitting;
  final void Function(OrderItemType, String, int, double) onAdd;

  const ProductPicker({
    super.key,
    required this.frames,
    required this.lenses,
    this.loading = false,
    this.submitting = false,
    required this.onAdd,
  });

  @override
  State<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<ProductPicker> {
  OrderItemType _type = OrderItemType.frame;
  late final TextEditingController _searchController;
  late final TextEditingController _qtyController;
  ActiveFilters _filters = {};
  String _selectedId = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _qtyController = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  /// Filters (AND) + brand/model/spec text search — the React `narrowed`.
  List<T> _narrowed<T>(_ProductSource<T> src) {
    final filtered = applyFilters(src.products, src.fields, _filters);
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return filtered;
    bool matches(T p) =>
        '${src.title(p)} ${src.spec(p)}'.toLowerCase().contains(q);
    return filtered.where(matches).toList();
  }

  /// React handleAdd: resets selection, quantity and filters, keeps search.
  void _handleAdd() {
    if (_selectedId.isEmpty || widget.submitting) return;
    double? price;
    for (final f in widget.frames) {
      if (f.id == _selectedId) price = f.offerPrice;
    }
    for (final l in widget.lenses) {
      if (l.id == _selectedId) price = l.offerPrice;
    }
    if (price == null) return;
    final v = double.tryParse(_qtyController.text) ?? 1;
    widget.onAdd(_type, _selectedId, v.floor() < 1 ? 1 : v.floor(), price);
    setState(() {
      _selectedId = '';
      _qtyController.text = '1';
      _filters = {};
    });
  }

  _ProductSource<Frame> get _frameSource => _ProductSource(
    widget.frames,
    frameFilterFields,
    (f) => f.id,
    (f) => '${f.brandName} ${f.modelCode}',
    (f) => '${f.size} · ${f.frameShape} · ${f.frameColor}',
    (f) => f.offerPrice,
  );
  _ProductSource<Lens> get _lensSource => _ProductSource(
    widget.lenses,
    lensFilterFields,
    (l) => l.id,
    (l) => '${l.brandName} ${l.modelCode}',
    (l) => '${l.lensType} · index ${l.lensIndex}',
    (l) => l.offerPrice,
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _buildToggle(OrderItemType.frame, 'Frame')),
              const SizedBox(width: 8),
              Expanded(child: _buildToggle(OrderItemType.lens, 'Lens')),
            ],
          ),
          const SizedBox(height: 12),
          _type == OrderItemType.frame
              ? _buildBody(_frameSource)
              : _buildBody(_lensSource),
        ],
      ),
    );
  }

  /// One Frame/Lens toggle button (selected: navy-700 fill + shadow).
  Widget _buildToggle(OrderItemType type, String label) {
    final selected = _type == type;
    final radius = BorderRadius.circular(8);
    final style = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: selected ? AppColors.neutral100 : AppColors.neutral400,
    );
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.navy700 : null,
        border: selected ? null : Border.all(color: AppColors.navy800),
        borderRadius: radius,
        boxShadow: selected ? AppDecorations.shadowMd : null,
      ),
      child: InkWell(
        onTap: () {
          // The React body is remounted via key={type} on toggle, which
          // resets all body state (search, filters, selection, quantity).
          if (type == _type) return;
          setState(() {
            _type = type;
            _searchController.text = '';
            _filters = {};
            _selectedId = '';
            _qtyController.text = '1';
          });
        },
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Center(child: Text(label, style: style)),
        ),
      ),
    );
  }

  Widget _buildBody<T>(_ProductSource<T> src) {
    // The selected product may have left the catalogue (reload between
    // selection and Add) — disable Add instead of silently no-oping.
    final selectedExists =
        _selectedId.isNotEmpty &&
        src.products.any((p) => src.id(p) == _selectedId);
    final enabled = selectedExists && !widget.submitting;
    final labelStyle = TextStyle(fontSize: 14, color: AppColors.neutral400);
    final inputStyle = TextStyle(fontSize: 14, color: AppColors.neutral100);
    final messageStyle = TextStyle(fontSize: 14, color: AppColors.neutral500);
    final narrowed = _narrowed(src);
    final message = widget.loading ? 'Loading catalogue…' : _emptyMessage;
    final listContent = widget.loading || narrowed.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(12),
            child: Text(message, style: messageStyle),
          )
        : ListView(
            shrinkWrap: true,
            children: [
              for (final p in narrowed)
                ProductPickerRow(
                  title: src.title(p),
                  spec: src.spec(p),
                  priceText: formatINR(src.price(p)),
                  selected: _selectedId == src.id(p),
                  onTap: () => setState(() {
                    // React handleSelect: also prefills the filters.
                    _selectedId = src.id(p);
                    _filters = filtersFromProduct(src.fields, p);
                  }),
                ),
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductFilterBar<T>(
          products: src.products,
          fields: src.fields,
          filters: _filters,
          onChanged: (key, value) => setState(() {
            _filters[key] = value;
            _selectedId = ''; // selection may no longer be narrowed in
          }),
          onClear: () => setState(() {
            _filters = {};
            _selectedId = '';
          }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          decoration: darkInputDecoration(hintText: 'Search brand or model…'),
          style: inputStyle,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(maxHeight: 256),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.navy800),
            borderRadius: BorderRadius.circular(8),
          ),
          child: listContent,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('Qty', style: labelStyle),
            const SizedBox(width: 8),
            SizedBox(
              width: 80,
              child: TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: darkInputDecoration(),
                style: inputStyle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Opacity(
                opacity: enabled ? 1.0 : 0.5,
                child: AppButton(
                  label: widget.submitting ? 'Adding…' : 'Add to order',
                  onTap: enabled ? _handleAdd : () {},
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
