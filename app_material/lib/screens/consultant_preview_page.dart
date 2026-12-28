import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../utils/format.dart';
import '../widgets/rounded_avatar.dart';
import 'consultant_form_page.dart';

/// Consultant preview — stock M3 widgets only. Watches the shared
/// consultants provider by id, so edits reflect immediately. Order
/// history arrives with the orders leg.
class ConsultantPreviewPage extends ConsumerWidget {
  const ConsultantPreviewPage({super.key, required this.consultantId});

  final String consultantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consultant = ref.watch(consultantByIdProvider(consultantId));
    if (consultant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Consultant')),
        body: const Center(child: Text('Consultant not found')),
      );
    }
    final name = '${consultant.salutation} '
        '${consultant.firstName} ${consultant.lastName}';
    final initials =
        '${consultant.firstName.isNotEmpty ? consultant.firstName[0] : ''}'
        '${consultant.lastName.isNotEmpty ? consultant.lastName[0] : ''}';
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          IconButton(
            tooltip: 'Edit consultant',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ConsultantFormPage(existing: consultant),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: RoundedAvatar(text: initials),
              title: Text(name),
              subtitle: Text(consultant.role),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _row(context, 'Role', consultant.role),
                _row(context, 'Fees', '₹${formatEnIn(consultant.fees)}'),
                _row(
                  context,
                  'Phone 1',
                  consultant.phone1,
                  trailing: consultant.phone1HasWhatsapp
                      ? const Chip(label: Text('WhatsApp'))
                      : null,
                ),
                if (consultant.phone2 != null)
                  _row(
                    context,
                    'Phone 2',
                    consultant.phone2!,
                    trailing: consultant.phone2HasWhatsapp
                        ? const Chip(label: Text('WhatsApp'))
                        : null,
                  ),
                _row(context, 'Gender', consultant.gender),
                if (consultant.email != null)
                  _row(context, 'Email', consultant.email!),
                if (consultant.address != null)
                  _row(context, 'Address', consultant.address!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value,
      {Widget? trailing}) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        label,
        style: text.labelMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: Text(value, style: text.bodyLarge),
      trailing: trailing,
    );
  }
}
