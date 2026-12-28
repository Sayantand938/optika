import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One row of the step-3 product picker result list — extracted from
/// product_picker.dart (Rule 3 headroom; the picker sat at the 300-line
/// hard limit). Presentational: the parent resolves title/spec/price and
/// owns the selection + filter-prefill behavior (React handleSelect).
class ProductPickerRow extends StatelessWidget {
  final String title;
  final String spec;
  final String priceText;
  final bool selected;
  final VoidCallback onTap;

  const ProductPickerRow({
    super.key,
    required this.title,
    required this.spec,
    required this.priceText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.neutral100 : AppColors.neutral300;
    const ellipsis = TextOverflow.ellipsis;
    final titleStyle = TextStyle(fontSize: 14, color: fg);
    return Container(
      color: selected ? AppColors.navy700 : null,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppDecorations.overlay(0x0F),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, overflow: ellipsis, style: titleStyle),
                    Text(
                      spec,
                      overflow: ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.neutral500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                priceText,
                style: titleStyle.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
