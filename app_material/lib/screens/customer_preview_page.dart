import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/customers_provider.dart';
import '../utils/preview_actions.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';
import '../widgets/star_rating.dart';
import 'customer_form_page.dart';

/// Customer preview — stock M3 widgets only. Watches the shared
/// customers provider by id, so edits saved from the form reflect
/// here immediately. Order history arrives with the orders leg.
class CustomerPreviewPage extends ConsumerWidget {
  const CustomerPreviewPage({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(customerId));
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer')),
        body: const Center(child: Text('Customer not found')),
      );
    }
    final name =
        '${customer.salutation} ${customer.firstName} ${customer.lastName}';
    final initials =
        '${customer.firstName.isNotEmpty ? customer.firstName[0] : ''}'
        '${customer.lastName.isNotEmpty ? customer.lastName[0] : ''}';
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          buildPreviewKebabMenu(
            whatsAppEnabled: customer.phone1HasWhatsapp ||
                customer.phone2HasWhatsapp,
            onSelected: (action) => handlePreviewMenuAction(
              context,
              action,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CustomerFormPage(existing: customer),
                ),
              ),
              onDelete: () => deleteWithConfirmation(
                context,
                displayName: name,
                entityLabel: 'customer',
                remove: () => ref
                    .read(customersProvider.notifier)
                    .remove(customer.id),
              ),
              whatsappPhone: customer.phone1HasWhatsapp
                  ? customer.phone1
                  : customer.phone2,
              callPhone: customer.phone1,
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
                        customer.phone1,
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
                _row(
                  context,
                  'Phone 1',
                  customer.phone1,
                  trailing: customer.phone1HasWhatsapp
                      ? whatsAppActiveIcon
                      : null,
                ),
                if (customer.phone2 != null)
                  _row(
                    context,
                    'Phone 2',
                    customer.phone2!,
                    trailing: customer.phone2HasWhatsapp
                        ? whatsAppActiveIcon
                        : null,
                  ),
                _row(context, 'Gender', customer.gender),
                _row(context, 'Age Group', customer.ageGroup),
                _ratingRow(context, customer.rating),
                if (customer.email != null)
                  _row(context, 'Email', customer.email!),
                if (customer.address != null)
                  _row(context, 'Address', customer.address!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Rating row — read-only stars, or 'Unrated' when 0.
  Widget _ratingRow(BuildContext context, int rating) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        'Rating',
        style: text.labelMedium
            ?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: rating == 0
          ? Text('Unrated', style: text.bodyLarge)
          : StarRating(value: rating, size: 18),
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
