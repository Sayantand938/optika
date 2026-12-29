import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/lenses_provider.dart';
import '../utils/format.dart';
import '../utils/preview_actions.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';
import 'lens_form_page.dart';

/// Lens preview — watches the shared lenses provider by id, so edits
/// saved from the form reflect here immediately. Kebab menu: edit and
/// delete (products have no contact actions).
class LensPreviewPage extends ConsumerWidget {
  const LensPreviewPage({super.key, required this.lensId});

  final String lensId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lens = ref.watch(lensByIdProvider(lensId));
    if (lens == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lens')),
        body: const Center(child: Text('Lens not found')),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = '${lens.brandName} ${lens.modelCode}';
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          buildPreviewKebabMenu(
            showContactActions: false,
            onSelected: (action) => handlePreviewMenuAction(
              context,
              action,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LensFormPage(existing: lens),
                ),
              ),
              onDelete: () => deleteWithConfirmation(
                context,
                displayName: name,
                entityLabel: 'lens',
                remove: () =>
                    ref.read(lensesProvider.notifier).remove(lens.id),
              ),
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
                RoundedAvatar(text: lens.brandName[0], size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${lens.lensType} · ${lens.lensMaterial}',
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
                _row(context, 'Brand', lens.brandName),
                _row(context, 'Model', lens.modelCode),
                if (lens.description.isNotEmpty)
                  _row(context, 'Description', lens.description),
                _row(context, 'Type', lens.lensType),
                _row(context, 'Material', lens.lensMaterial),
                _row(context, 'Coating', lens.lensCoating),
                _row(
                  context,
                  'Index',
                  lens.lensIndex.toStringAsFixed(2),
                ),
                _row(
                  context,
                  'Price',
                  formatInr(lens.offerPrice),
                  trailing: lens.offerPrice < lens.mrp
                      ? Text(
                          formatInr(lens.mrp),
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    Widget? trailing,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      title: Text(
        label,
        style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: Text(value, style: text.bodyLarge),
      trailing: trailing,
    );
  }
}
