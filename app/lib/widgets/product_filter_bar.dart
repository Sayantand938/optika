import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/product_filters.dart';
import 'app_form_field.dart';

/// Faceted filter dropdown bar for the order wizard's step-3 product
/// picker — Flutter port of web/src/components/ProductFilterBar.tsx
/// (spec v6). Renders a 2-column grid below 600px and 3 columns at
/// >=600px (React: grid-cols-2 sm:grid-cols-3, gap 8px). The cascading
/// behavior comes free from [availableOptions]: each dropdown only
/// suggests values still possible given the OTHER active filters.
class ProductFilterBar<T> extends StatelessWidget {
  /// Catalogue products the filters narrow down.
  final List<T> products;

  /// Filterable dropdown fields to render, in display order.
  final List<FilterField<T>> fields;

  /// Active filter values by field key; '' (or absent) = unset.
  final ActiveFilters filters;

  /// Called with (field key, new value) when a dropdown selection changes.
  final void Function(String key, String value) onChanged;

  /// Called when the user clears every active filter.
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
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 2;
        final optionStyle = TextStyle(
          fontSize: 14,
          color: AppColors.neutral100,
        );
        final gridChildren = <Widget>[];
        for (var i = 0; i < fields.length; i += columns) {
          final cells = <Widget>[];
          for (var j = 0; j < columns; j++) {
            if (j > 0) cells.add(const SizedBox(width: 8));
            final idx = i + j;
            cells.add(
              Expanded(
                child: idx < fields.length
                    ? _buildField(fields[idx], optionStyle)
                    : const SizedBox(),
              ),
            );
          }
          gridChildren.add(
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
          );
          if (i + columns < fields.length) {
            gridChildren.add(const SizedBox(height: 8));
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ...gridChildren,
            if (filters.values.any((v) => v.isNotEmpty)) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onClear,
                  child: Text(
                    'Clear all filters',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.neutral500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// One labeled dropdown cell — port of the React <label><select>.
  Widget _buildField(FilterField<T> field, TextStyle optionStyle) {
    final current = filters[field.key] ?? '';
    final options = availableOptions(products, fields, filters, field.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          field.label,
          style: TextStyle(fontSize: 12, color: AppColors.neutral500),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          // Key includes the current value so the field rebuilds with the
          // new initialValue whenever the filter changes.
          key: ValueKey('${field.key}-$current'),
          initialValue: current,
          isExpanded: true,
          dropdownColor: AppColors.navy900,
          icon: Icon(Icons.arrow_drop_down, color: AppColors.neutral400),
          style: optionStyle,
          decoration: darkInputDecoration(),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(
                'All',
                style: optionStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            for (final o in options)
              DropdownMenuItem(
                value: o,
                child: Text(
                  o,
                  style: optionStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => onChanged(field.key, v ?? ''),
        ),
      ],
    );
  }
}
