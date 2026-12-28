import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import 'pill.dart';

/// Consultant role pill — ports the React RoleBadge.tsx:
/// Ophthalmologist on the strong pill tone, Optometrist on the subtle
/// tone. Used by the consultant table and the consultant preview header.
class RoleBadge extends StatelessWidget {
  final ConsultantRole role;

  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Pill(
      label: role.label,
      variant: role == ConsultantRole.ophthalmologist
          ? PillVariant.strong
          : PillVariant.subtle,
    );
  }
}
