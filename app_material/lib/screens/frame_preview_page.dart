import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/frames_provider.dart';
import '../utils/format.dart';
import '../utils/preview_actions.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';
import 'frame_form_page.dart';

/// Frame preview — watches the shared frames provider by id, so edits
/// saved from the form reflect here immediately. Kebab menu: edit and
/// delete (products have no contact actions).
class FramePreviewPage extends ConsumerWidget {
  const FramePreviewPage({super.key, required this.frameId});

  final String frameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = ref.watch(frameByIdProvider(frameId));
    if (frame == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Frame')),
        body: const Center(child: Text('Frame not found')),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = '${frame.brandName} ${frame.modelCode}';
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
                  builder: (_) => FrameFormPage(existing: frame),
                ),
              ),
              onDelete: () => deleteWithConfirmation(
                context,
                displayName: name,
                entityLabel: 'frame',
                remove: () =>
                    ref.read(framesProvider.notifier).remove(frame.id),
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
                RoundedAvatar(text: frame.brandName[0], size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${frame.frameCategory} · ${frame.frameShape}',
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
                _row(context, 'Brand', frame.brandName),
                _row(context, 'Model', frame.modelCode),
                _row(context, 'Category', frame.frameCategory),
                _row(context, 'Shape', frame.frameShape),
                _row(context, 'Material', frame.frameMaterial),
                _row(context, 'Color', frame.frameColor),
                _row(context, 'Size', frame.size),
                _row(context, 'Gender', frame.gender),
                _row(context, 'Warranty', frame.warranty),
                _row(
                  context,
                  'Price',
                  formatInr(frame.offerPrice),
                  trailing: frame.offerPrice < frame.mrp
                      ? Text(
                          formatInr(frame.mrp),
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
