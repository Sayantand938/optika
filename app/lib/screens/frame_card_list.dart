import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/pill.dart';

/// Mobile card list for frames (below the expanded breakpoint) — port of
/// the React FrameTable `md:hidden` block: one tappable card per frame
/// with the "brandName modelCode" title, a category [Pill] next to the
/// "gender, material, shape" line, and the offer price over the
/// struck-through MRP on the right. Cards are borderless + elevated
/// (cardGradient + cardShadow), radius 12, padding 16, with navy-800 press
/// feedback; a tap opens the same preview as a desktop row tap.
class FrameCardList extends StatelessWidget {
  final List<Frame> frames;
  final ValueChanged<String> onRowClick;

  const FrameCardList({
    super.key,
    required this.frames,
    required this.onRowClick,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: frames.length,
      itemBuilder: (context, index) => _card(frames[index]),
    );
  }

  Widget _card(Frame f) {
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
            onTap: () => onRowClick(f.id),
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
                          '${f.brandName} ${f.modelCode}',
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
                              label: f.frameCategory.label,
                              variant: f.frameCategory == FrameCategory.sunglass
                                  ? PillVariant.strong
                                  : PillVariant.subtle,
                            ),
                            Text(
                              '${f.gender.label}, ${f.frameMaterial.label}, '
                              '${f.frameShape.label}',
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
                        formatInr(f.offerPrice),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatInr(f.mrp),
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
