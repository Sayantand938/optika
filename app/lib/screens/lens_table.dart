import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/pill.dart';
import 'lens_card_list.dart';

/// Lenses table — port of web/src/components/LensTable.tsx (desktop
/// `hidden md:block` block). Navy gradient card with the translucent
/// header band, striped rows (React `even:` = odd zero-based indices),
/// hover feedback, hairline dividers, and a [Pill] for the lens type.
/// Columns flex to fill the card width and scroll horizontally only
/// when the window is narrower than the minimum widths. Below the
/// expanded breakpoint it renders [LensCardList] instead.
class LensTable extends StatelessWidget {
  final List<Lens> lenses;
  final ValueChanged<String> onRowClick;

  const LensTable({
    super.key,
    required this.lenses,
    required this.onRowClick,
  });

  static const _headers = [
    'Brand',
    'Model Code',
    'Type',
    'Material',
    'Coating',
    'Index',
    'MRP',
    'Offer Price',
  ];

  /// Minimum column widths (include the 16px horizontal cell padding).
  /// Also used as flex weights, so extra width distributes proportionally.
  static const _widths = <int>[140, 135, 130, 165, 110, 90, 110, 120];

  @override
  Widget build(BuildContext context) {
    if (lenses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Text('No lenses found', style: AppText.bodySmall),
        ),
      );
    }
    if (!context.isExpanded) {
      return LensCardList(lenses: lenses, onRowClick: onRowClick);
    }
    return _buildTable();
  }

  Widget _buildTable() {
    final minWidth = _widths.fold(0.0, (a, b) => a + b);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fill the card when there is room; scroll only when narrow.
        final width = constraints.maxWidth < minWidth
            ? minWidth
            : constraints.maxWidth;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: AppDecorations.cardGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppDecorations.cardShadow,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppDecorations.headerBand,
                      border: Border(
                        bottom: BorderSide(color: AppDecorations.hairline),
                      ),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < _headers.length; i++)
                          _cell(
                            i,
                            Text(
                              _headers[i],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.neutral400,
                              ),
                            ),
                            right: i >= 5,
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: lenses.length,
                      itemBuilder: (context, index) {
                        final l = lenses[index];
                        // React `even:` stripes the 2nd, 4th, ... rows
                        // (1-based), i.e. odd zero-based indices.
                        final stripe = index.isOdd
                            ? AppDecorations.rowStripe
                            : Colors.transparent;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              color: stripe,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => onRowClick(l.id),
                                  hoverColor: AppDecorations.rowHover,
                                  splashColor: AppDecorations.rowHover,
                                  highlightColor: AppDecorations.rowHover,
                                  child: Row(children: _rowCells(l)),
                                ),
                              ),
                            ),
                            if (index < lenses.length - 1)
                              const Divider(
                                height: 1,
                                color: AppDecorations.hairline,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _rowCells(Lens l) => [
        _cell(
          0,
          _text(l.brandName, color: AppColors.white, weight: FontWeight.w500),
        ),
        _cell(1, _text(l.modelCode)),
        _cell(
          2,
          Pill(
            label: l.lensType.label,
            variant: l.lensType == LensType.progressive
                ? PillVariant.strong
                : PillVariant.subtle,
          ),
        ),
        _cell(3, _text(l.lensMaterial.label)),
        _cell(4, _text(l.lensCoating.label)),
        _cell(
          5,
          _text(l.lensIndex.toStringAsFixed(2), weight: FontWeight.w500),
          right: true,
        ),
        _cell(
          6,
          _text(formatInr(l.mrp), color: AppColors.neutral500, strike: true),
          right: true,
        ),
        _cell(
          7,
          _text(
            formatInr(l.offerPrice),
            color: AppColors.white,
            weight: FontWeight.w500,
          ),
          right: true,
        ),
      ];

  static Widget _cell(int index, Widget child, {bool right = false}) {
    return Expanded(
      flex: _widths[index],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Align(
          alignment: right ? Alignment.centerRight : Alignment.centerLeft,
          child: child,
        ),
      ),
    );
  }

  static Widget _text(
    String text, {
    Color color = AppColors.neutral300,
    FontWeight weight = FontWeight.w400,
    bool strike = false,
  }) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        color: color,
        fontWeight: weight,
        decoration: strike ? TextDecoration.lineThrough : null,
      ),
    );
  }
}
