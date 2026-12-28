import 'package:engine/engine.dart';

/// Faceted filtering for the wizard step-3 product pickers — pure Dart
/// port of web/src/utils/productFilters.ts (spec v6,
/// docs/features/order_wizard.md). Pure functions over the
/// already-loaded catalogue lists — no server round-trips. Each
/// dropdown field of the product forms is a filter; dropdown options
/// cascade (only values still possible given the other active filters
/// are suggested).

/// One filterable dropdown field of a product — port of `FilterField<T>`.
class FilterField<T> {
  final String key;
  final String label;
  final String Function(T product) get;

  const FilterField({
    required this.key,
    required this.label,
    required this.get,
  });
}

/// Active filter values by field key; '' (or absent) = unset.
typedef ActiveFilters = Map<String, String>;

/// Frame filter dropdowns — port of `FRAME_FILTER_FIELDS`.
final frameFilterFields = <FilterField<Frame>>[
  FilterField(
    key: 'frameCategory',
    label: 'Category',
    get: (f) => f.frameCategory,
  ),
  FilterField(key: 'gender', label: 'Gender', get: (f) => f.gender),
  FilterField(
    key: 'frameMaterial',
    label: 'Material',
    get: (f) => f.frameMaterial,
  ),
  FilterField(key: 'frameShape', label: 'Shape', get: (f) => f.frameShape),
  FilterField(key: 'frameColor', label: 'Color', get: (f) => f.frameColor),
  FilterField(key: 'warranty', label: 'Warranty', get: (f) => f.warranty),
];

/// Lens filter dropdowns — port of `LENS_FILTER_FIELDS`.
final lensFilterFields = <FilterField<Lens>>[
  FilterField(key: 'lensType', label: 'Type', get: (l) => l.lensType),
  FilterField(
    key: 'lensMaterial',
    label: 'Material',
    get: (l) => l.lensMaterial,
  ),
  FilterField(key: 'lensCoating', label: 'Coating', get: (l) => l.lensCoating),
  FilterField(
    key: 'lensIndex',
    label: 'Index',
    get: (l) => l.lensIndex.toString(),
  ),
];

bool _isSet(String? value) => value != null && value.isNotEmpty;

/// Products matching every active filter (unset filters ignored) —
/// port of `applyFilters`.
List<T> applyFilters<T>(
  List<T> products,
  List<FilterField<T>> fields,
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
/// never disappears from its own dropdown. Port of `availableOptions`.
List<String> availableOptions<T>(
  List<T> products,
  List<FilterField<T>> fields,
  ActiveFilters filters,
  String fieldKey,
) {
  FilterField<T>? field;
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

/// Filter values prefilled from a chosen product — used when the user
/// clicks a product in the narrowed list: its values agree with the
/// active filters, so this only fills the previously-unset fields.
/// Port of `filtersFromProduct`.
ActiveFilters filtersFromProduct<T>(List<FilterField<T>> fields, T product) {
  return {for (final f in fields) f.key: f.get(product)};
}

/// Numeric-aware sort: lens indices (1.5, 1.56, 1.67) order
/// numerically, everything else alphabetically. Port of
/// `compareOptions`.
int compareOptions(String a, String b) {
  final na = double.tryParse(a);
  final nb = double.tryParse(b);
  if (na != null && nb != null && a.trim().isNotEmpty && b.trim().isNotEmpty) {
    return na.compareTo(nb);
  }
  return a.compareTo(b);
}
