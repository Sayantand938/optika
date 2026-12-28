import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../widgets/hero_card.dart';
import '../widgets/rounded_avatar.dart';

/// Lens preview — stock M3 widgets plus the approved HeroCard /
/// RoundedAvatar, mirroring the customer/consultant previews.
/// Read-only for now; edit/delete arrive with the products form leg.
class LensPreviewPage extends StatelessWidget {
  const LensPreviewPage({super.key, required this.lens});

  final Lens lens;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final name = '${lens.brandName} ${lens.modelCode}';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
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
