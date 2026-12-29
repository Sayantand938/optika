import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/product_filters.dart';

/// Faceted filter dropdown bar for wizard step 3 — stock M3 widgets.
/// Each dropdown only suggests values still possible given the OTHER
/// active filters (cascading, via [availableOptions]). Renders a
/// 2-column grid on narrow screens, 3 columns at >=600dp.
class ProductFilterBar extends ConsumerWidget {
  final List<dynamic> products;
  final List<FilterField> fields;
  final ActiveFilters filters;
  final void Function(String key, String value) onChanged;
  final VoidCallback onClear;

  const ProductFilterBar({
    super.key,
    required this.products,
    required this.fields,
    required this.filters,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasActive = filters.values.any((v) => v.isNotEmpty);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 2;
        final rows = <Widget>[];
        for (var i = 0; i < fields.length; i += columns) {
          final cells = <Widget>[];
          for (var j = 0; j < columns; j++) {
            if (j > 0) cells.add(const SizedBox(width: 8));
            final idx = i + j;
            cells.add(Expanded(
              child: idx < fields.length
                  ? _buildField(fields[idx])
                  : const SizedBox(),
            ));
          }
          rows.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: cells,
          ));
          if (i + columns < fields.length) {
            rows.add(const SizedBox(height: 8));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ...rows,
            if (hasActive) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onClear,
                  child: const Text('Clear all filters'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildField(FilterField field) {
    final current = filters[field.key] ?? '';
    final options = availableOptions(products, fields, filters, field.key);
    return DropdownButtonFormField<String>(
      key: ValueKey('${field.key}-$current'),
      initialValue: current,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: field.label,
        isDense: true,
      ),
      items: [
        const DropdownMenuItem(value: '', child: Text('All')),
        for (final o in options)
          DropdownMenuItem(
            value: o,
            child: Text(o, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => onChanged(field.key, v ?? ''),
    );
  }
}
