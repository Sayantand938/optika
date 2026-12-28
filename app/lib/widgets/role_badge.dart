import 'package:material_ui/material_ui.dart';

import 'pill.dart';

/// Consultant role pill — ports the React RoleBadge.tsx:
/// Ophthalmologist on the strong pill tone, Optometrist on the subtle
/// tone. Used by the consultant table and the consultant preview header.
/// The role is a managed dropdown label (Settings → Dropdowns), so any
/// label other than Ophthalmologist gets the subtle tone.
class RoleBadge extends StatelessWidget {
  final String role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Pill(
      label: role,
      variant: role == 'Ophthalmologist'
          ? PillVariant.strong
          : PillVariant.subtle,
    );
  }
}
