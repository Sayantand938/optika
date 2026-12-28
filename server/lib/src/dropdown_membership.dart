import 'package:engine/engine.dart';

/// Enforces dropdown membership for [fields] (dropdown key -> chosen
/// label) against the effective option lists loaded from [options].
///
/// Called by the Supabase repositories on every write — this replaces
/// the CHECK constraints dropped by the dropdown-options migration
/// (docs/features/dropdown_management.md). The engine only requires
/// non-empty labels; membership in the managed list is enforced here,
/// at the persistence layer, in both lanes.
Future<void> requireMembers(
  DropdownOptionRepository options,
  Map<String, String> fields,
) async {
  requireDropdownMembership(await options.listLabels(), fields);
}
