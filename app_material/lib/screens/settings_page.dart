import 'package:material_ui/material_ui.dart';

import '../widgets/dropdown_manager.dart';

/// Settings — dropdown management. The app runs a single OLED theme,
/// so there is no appearance section. Renaming an option cascades to
/// every record that uses it; deleting is blocked while records
/// still reference it (enforced by the repository lane).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Dropdowns', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Manage the option lists used across the app\'s forms. '
          'Renaming an option updates every record that uses it; '
          'deleting is blocked while records still reference it.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        const DropdownManager(),
      ],
    );
  }
}
