import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../utils/format.dart';
import '../utils/preview_actions.dart';
import '../widgets/hero_card.dart';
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          buildPreviewKebabMenu(
            whatsAppEnabled: consultant.phone1HasWhatsapp ||
                consultant.phone2HasWhatsapp,
            onSelected: (action) => handlePreviewMenuAction(
              context,
              action,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ConsultantFormPage(existing: consultant),
                ),
              ),
              onDelete: () => deleteWithConfirmation(
                context,
                displayName: name,
                entityLabel: 'consultant',
                remove: () => ref
                    .read(consultantsProvider.notifier)
                    .remove(consultant.id),
              ),
              whatsappPhone: consultant.phone1HasWhatsapp
                  ? consultant.phone1
                  : consultant.phone2,
              callPhone: consultant.phone1,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroCard(
            child: Row(
              children: [
                RoundedAvatar(text: initials, size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        consultant.role,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
                      ? whatsAppActiveIcon
                      : null,
                ),
                if (consultant.phone2 != null)
                  _row(
                    context,
                    'Phone 2',
                    consultant.phone2!,
                    trailing: consultant.phone2HasWhatsapp
                        ? whatsAppActiveIcon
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
    // The trailing indicator (the WhatsApp icon) rides inside the
    // subtitle row so it centers on the value text — as
    // ListTile.trailing it centered on the whole two-line tile,
    // floating between the label and the number (owner-reported
    // misalignment, verified live via Marionette).
    final subtitle = trailing == null
        ? Text(value, style: text.bodyLarge)
        : Row(
            children: [
              Expanded(child: Text(value, style: text.bodyLarge)),
              trailing,
            ],
          );
    return ListTile(
      title: Text(
        label,
        style: text.labelMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: subtitle,
    );
  }
}
