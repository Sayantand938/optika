import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/lenses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/detail_grid.dart';
import '../widgets/detail_row.dart';
import '../widgets/kebab_menu.dart';
import '../widgets/ring_decor.dart';

/// Lens detail preview — port of web/src/components/LensPreviewPage.tsx.
/// Gradient card with the [RingDecor] lens pattern painted behind the
/// detail grid (Brand Name … Description), as in React. Kebab menu:
/// edit opens the form, delete removes and goes back.
class LensPreviewPage extends ConsumerWidget {
  final String id;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const LensPreviewPage({
    super.key,
    required this.id,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(lensesProvider);
    final lens = ref.watch(lensByIdProvider(id));
    if (listAsync.isLoading && !listAsync.hasValue) {
      return Container(
        color: AppColors.navy950,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (lens == null) {
      return Container(
        color: AppColors.navy950,
        padding: context.pagePadding,
        alignment: Alignment.topLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lens not found.',
              style: TextStyle(fontSize: 16, color: AppColors.neutral400),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Back to Products',
              variant: AppButtonVariant.secondary,
              dense: true,
              onTap: onBack,
            ),
          ],
        ),
      );
    }
    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IconButtonTheme(
              data: IconButtonThemeData(
                style: IconButton.styleFrom(
                  foregroundColor: AppColors.neutral200,
                  hoverColor: AppColors.navy800,
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back to Products',
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  KebabMenu(
                    onEdit: onEdit,
                    onDelete: () async {
                      final notifier = ref.read(lensesProvider.notifier);
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await notifier.remove(lens.id);
                        onBack();
                      } on NotFoundException catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildCard(context, lens),
          ],
        ),
      ),
    );
  }

  /// Gradient card (radius 12 + shadow) with the RingDecor painted
  /// behind the content; the detail grid lists the lens properties.
  /// Padding is p-4 on phones, md:p-6 on wider screens (as in React).
  Widget _buildCard(BuildContext context, Lens lens) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppDecorations.cardGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Stack(
        children: [
          // Rings paint first; the content below sits above them.
          const Positioned.fill(child: RingDecor()),
          Padding(
            padding: EdgeInsets.all(context.isExpanded ? 24 : 16),
            child: DetailGrid(
              rows: [
                DetailRow(label: 'Brand Name', value: lens.brandName),
                DetailRow(label: 'Model Code', value: lens.modelCode),
                DetailRow(label: 'Lens Type', value: lens.lensType.label),
                DetailRow(
                  label: 'Lens Material',
                  value: lens.lensMaterial.label,
                ),
                DetailRow(
                  label: 'Lens Coating',
                  value: lens.lensCoating.label,
                ),
                DetailRow(
                  label: 'Lens Index',
                  value: lens.lensIndex.toStringAsFixed(2),
                ),
                DetailRow(label: 'MRP', value: formatInr(lens.mrp)),
                DetailRow(
                  label: 'Offer Price',
                  value: formatInr(lens.offerPrice),
                ),
                DetailRow(
                  label: 'Description',
                  value: lens.description,
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
