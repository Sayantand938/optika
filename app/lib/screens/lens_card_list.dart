import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/pill.dart';

/// Mobile card list for lenses (below the expanded breakpoint) — port of
/// the React LensTable `md:hidden` block: one tappable card per lens
/// with the "brandName modelCode" title, a lens-type [Pill] next to the
/// "material, coating, index" line, and the offer price over the
/// struck-through MRP on the right. Cards are borderless + elevated
/// (cardGradient + cardShadow), radius 12, padding 16, with navy-800 press
/// feedback; a tap opens the same preview as a desktop row tap.
class LensCardList extends StatelessWidget {
  final List<Lens> lenses;
  final ValueChanged<String> onRowClick;

  const LensCardList({
    super.key,
    required this.lenses,
    required this.onRowClick,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: lenses.length,
      itemBuilder: (context, index) => _card(lenses[index]),
    );
  }

  Widget _card(Lens l) {
    final borderRadius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          // Borderless + elevated, same recipe as the desktop cards.
          gradient: AppDecorations.cardGradient,
          boxShadow: AppDecorations.cardShadow,
          borderRadius: borderRadius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onRowClick(l.id),
            borderRadius: borderRadius,
            hoverColor: AppDecorations.mobileCardPressed,
            splashColor: AppDecorations.mobileCardPressed,
            highlightColor: AppDecorations.mobileCardPressed,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l.brandName} ${l.modelCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Pill(
                              label: l.lensType.label,
                              variant: l.lensType == LensType.progressive
                                  ? PillVariant.strong
                                  : PillVariant.subtle,
                            ),
                            Text(
                              '${l.lensMaterial.label}, ${l.lensCoating.label}, '
                              '${l.lensIndex.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.neutral400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatInr(l.offerPrice),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatInr(l.mrp),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.neutral500,
                          decoration: TextDecoration.lineThrough,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
