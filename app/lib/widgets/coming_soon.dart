import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'ring_decor.dart';

/// "Coming Soon" placeholder — port of web/src/components/ComingSoon.tsx.
/// A gradient card with the RingDecor lens pattern behind a navy800
/// rounded icon tile, the page title, and a subtitle. Used for
/// pages/screens not yet ported to Flutter.
class ComingSoon extends StatelessWidget {
  final String title;

  const ComingSoon({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navy950,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppDecorations.cardGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppDecorations.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Rings paint first; the content column below sits above them.
            const Positioned.fill(child: RingDecor()),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 40,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.navy800,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.construction,
                      size: 40,
                      color: AppColors.neutral400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Coming Soon',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
