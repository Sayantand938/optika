import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../widgets/dropdown_manager.dart';

/// Settings — dropdown management plus the signed-in account section
/// (email, role, sign out) when Supabase is configured. The app runs
/// a single OLED theme, so there is no appearance section. Renaming
/// an option cascades to every record that uses it; deleting is
/// blocked while records still reference it (enforced by the
/// repository lane).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final authRequired = ref.watch(authRequiredProvider);
    final session = ref.watch(authStateProvider).asData?.value;
    final profile = ref.watch(currentProfileProvider).asData?.value;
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
        if (authRequired && session != null) ...[
          const SizedBox(height: 32),
          Text('Account', style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${session.email} · ${profile?.role.label ?? '…'}',
            style:
                text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
        ],
      ],
    );
  }
}
