import 'package:engine/engine.dart';

/// Faceted filtering for the wizard step-3 product picker — pure
/// functions over the already-loaded catalogue lists (spec v6,
/// docs/features/order_wizard.md section 11). Each dropdown field of
/// the product forms is a filter; dropdown options cascade (only
/// values still possible given the other active filters are
/// suggested).
///
/// [FilterField] is intentionally non-generic: Dart's generic
/// variance makes a parameterized FilterField awkward across the
/// dynamic product lists. The get accessor casts internally.

/// One filterable dropdown field of a product.
class FilterField {
  final String key;
  final String label;
  final String Function(dynamic product) get;

  const FilterField({
    required this.key,
    required this.label,
    required this.get,
  });
}

/// Active filter values by field key; '' (or absent) = unset.
typedef ActiveFilters = Map<String, String>;

/// Lens filter dropdowns.
final lensFilterFields = <FilterField>[
  FilterField(key: 'lensType', label: 'Type', get: (p) => (p as Lens).lensType),
  FilterField(
    key: 'lensMaterial',
    label: 'Material',
    get: (p) => (p as Lens).lensMaterial,
  ),
  FilterField(
    key: 'lensCoating',
    label: 'Coating',
    get: (p) => (p as Lens).lensCoating,
  ),
  FilterField(
    key: 'lensIndex',
    label: 'Index',
    get: (p) => (p as Lens).lensIndex.toString(),
  ),
];

bool _isSet(String? value) => value != null && value.isNotEmpty;

/// Products matching every active filter (unset filters ignored).
List<T> applyFilters<T>(
  List<T> products,
  List<FilterField> fields,
  ActiveFilters filters,
) {
  final active = fields.where((f) => _isSet(filters[f.key])).toList();
  if (active.isEmpty) return products;
  return products
      .where((p) => active.every((f) => f.get(p) == filters[f.key]))
      .toList();
}

/// Distinct values for one field among the products matching all OTHER
/// active filters — the cascading suggestion list for that dropdown.
/// The field's own current value is always included so a selection
/// never disappears from its own dropdown.
List<String> availableOptions<T>(
  List<T> products,
  List<FilterField> fields,
  ActiveFilters filters,
  String fieldKey,
) {
  FilterField? field;
  for (final f in fields) {
    if (f.key == fieldKey) {
      field = f;
      break;
    }
  }
  if (field == null) return [];
  final others = fields.where((f) => f.key != fieldKey).toList();
  final pool = applyFilters(products, others, filters);
  final values = <String>{for (final p in pool) field.get(p)};
  final own = filters[fieldKey];
  if (_isSet(own)) values.add(own!);
  return values.toList()..sort(compareOptions);
}

/// Filter values prefilled from a chosen product — clicking a product
/// in the narrowed list fills the previously-unset filter dropdowns
/// with its attribute values.
ActiveFilters filtersFromProduct(List<FilterField> fields, dynamic product) {
  return {for (final f in fields) f.key: f.get(product)};
}

/// Numeric-aware sort: lens indices (1.5, 1.56, 1.67) order
/// numerically, everything else alphabetically.
int compareOptions(String a, String b) {
  final na = double.tryParse(a);
  final nb = double.tryParse(b);
  if (na != null && nb != null && a.trim().isNotEmpty && b.trim().isNotEmpty) {
    return na.compareTo(nb);
  }
  return a.compareTo(b);
}
