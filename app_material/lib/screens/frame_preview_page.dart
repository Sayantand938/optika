import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';

/// Frame preview — stock M3 widgets plus the approved HeroCard /
/// RoundedAvatar, mirroring the customer/consultant previews.
/// Read-only for now; edit/delete arrive with the products form leg.
class FramePreviewPage extends StatelessWidget {
  const FramePreviewPage({super.key, required this.frame});

  final Frame frame;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = '${frame.brandName} ${frame.modelCode}';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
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
