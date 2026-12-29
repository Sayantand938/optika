import '../errors.dart';

/// A single managed dropdown option — one row of the dropdown_options
/// table (docs/features/dropdown_management.md).
class DropdownOption {
  /// The dropdown key, e.g. 'salutation' (see [DropdownCatalog]).
  final String key;

  /// The option label shown in forms and stored on records.
  final String label;

  /// Display order within the dropdown (ascending).
  final int sortOrder;

  const DropdownOption({
    required this.key,
    required this.label,
    this.sortOrder = 0,
  });
}

/// The 17 manageable dropdowns: keys, display names, and the default
/// option lists (today's hardcoded values). The defaults are the
/// fallback when the managed lists are unavailable (migration not yet
/// applied, table unreachable) and the seed data for the
/// dropdown_options table. Membership validation against the EFFECTIVE
/// list happens at the repository/server layer where the list is
/// loaded — the engine only requires non-empty labels.
abstract final class DropdownCatalog {
  static const Map<String, String> displayNames = {
    'salutation': 'Salutation',
    'gender': 'Gender',
    'age_group': 'Age Group',
    'role': 'Role',
    'frame_size': 'Frame Size',
    'frame_category': 'Frame Category',
    'frame_material': 'Frame Material',
    'frame_shape': 'Frame Shape',
    'frame_color': 'Frame Color',
    'warranty': 'Warranty',
    'lens_type': 'Lens Type',
    'lens_material': 'Lens Material',
    'lens_coating': 'Lens Coating',
    'lens_index': 'Lens Index',
    'order_priority': 'Order Priority',
    'payment_method': 'Payment Method',
    'appointment_time_slot': 'Appointment Time Slot',
  };

  static const Map<String, List<String>> defaultLabels = {
    'salutation': ['Mr.', 'Ms.', 'Mrs.', 'Dr.'],
    'gender': ['Male', 'Female', 'Other'],
    'age_group': ['Child', 'Teen', 'Adult', 'Senior'],
    'role': ['Optometrist', 'Ophthalmologist'],
    'frame_size': ['Small', 'Medium', 'Large', 'Oversized'],
    'frame_category': ['Frame', 'Sunglass'],
    'frame_material': ['Plastic', 'TR90', 'SHELL'],
    'frame_shape': ['Square', 'Round', 'Hexa', 'Cat Eye'],
    'frame_color': ['Red', 'Green', 'Blue'],
    'warranty': ['3M', '6M', '1Y', '1.5Y'],
    'lens_type': ['Single Vision', 'Bifocal', 'Progressive'],
    'lens_material': ['Blue Cut', 'Blue Cut PG', 'Hard Coat', 'Photochromatic'],
    'lens_coating': ['Blue', 'Green'],
    'lens_index': ['1.56', '1.61', '1.67', '1.74'],
    'order_priority': ['normal', 'urgent'],
    'payment_method': ['cash', 'upi', 'card'],
    'appointment_time_slot': [
      '09:00 AM',
      '10:00 AM',
      '11:00 AM',
      '12:00 PM',
      '01:00 PM',
      '02:00 PM',
      '03:00 PM',
      '04:00 PM',
      '05:00 PM',
      '06:00 PM',
    ],
  };

  /// Settings display grouping: heading -> dropdown keys, in display
/// order. Every catalog key appears in exactly one group (enforced by
/// test); the Settings dropdown manager renders one section per
/// heading.
static const Map<String, List<String>> groups = {
  'Customers': ['salutation', 'gender', 'age_group'],
  'Consultants': ['role'],
  'Frames': [
    'frame_category',
    'frame_size',
    'frame_material',
    'frame_shape',
    'frame_color',
    'warranty',
  ],
  'Lenses': ['lens_type', 'lens_material', 'lens_coating', 'lens_index'],
  'Orders': ['order_priority', 'payment_method'],
  'Appointments': ['appointment_time_slot'],
};

static List<String> get keys => displayNames.keys.toList();

  static bool isValidKey(String key) => displayNames.containsKey(key);

  static String displayName(String key) => displayNames[key] ?? key;

  /// The default labels for [key] (empty list for an unknown key).
  static List<String> defaultsFor(String key) =>
      List.unmodifiable(defaultLabels[key] ?? const []);

  /// Throws [ValidationException] unless [label] is a non-empty,
  /// trimmed option label.
  static void requireValidLabel(String label) {
    if (label.trim().isEmpty) {
      throw ValidationException('option label must not be empty');
    }
    if (label != label.trim()) {
      throw ValidationException('option label must not have outer spaces');
    }
  }
}

/// Throws [ValidationException] if any chosen label in [fields]
/// (dropdown key -> label) is not part of the effective option list
/// [effectiveLabels] (key -> labels).
///
/// This replaces the database CHECK constraints dropped by the
/// dropdown-options migration: the engine cannot know the managed
/// lists, so the repository layer loads them and calls this on every
/// write (docs/features/dropdown_management.md).
void requireDropdownMembership(
  Map<String, List<String>> effectiveLabels,
  Map<String, String> fields,
) {
  final invalid = [
    for (final entry in fields.entries)
      if (!(effectiveLabels[entry.key] ?? const []).contains(entry.value))
        '${entry.key}="${entry.value}"',
  ];
  if (invalid.isNotEmpty) {
    throw ValidationException(
      'Invalid option${invalid.length > 1 ? 's' : ''}: '
      '${invalid.join(', ')}. Manage dropdown options in Settings.',
    );
  }
}
