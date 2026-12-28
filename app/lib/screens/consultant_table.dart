import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/avatar.dart';
import '../widgets/role_badge.dart';

/// Consultants table — port of web/src/components/ConsultantTable.tsx.
/// Desktop (expanded): navy gradient card with the translucent header
/// band, striped rows, hover/press feedback, Avatar + name in the first
/// column, RoleBadge for the role, ₹ fees right-aligned.
/// Below the expanded breakpoint (phones / small tablets) renders as a
/// card list instead — a six-column table is unreadable on narrow
/// screens (the React `md:hidden` block).
class ConsultantTable extends StatelessWidget {
  final List<Consultant> consultants;
  final ValueChanged<String> onRowClick;

  const ConsultantTable({
    super.key,
    required this.consultants,
    required this.onRowClick,
  });

  static const _headers = [
    'Name',
    'Gender',
    'Role',
    'Phone 1',
    'Phone 2',
    'Fees',
  ];
  static const _flexes = [3, 2, 2, 2, 2, 2];

  @override
  Widget build(BuildContext context) {
    if (consultants.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Text('No consultants found', style: AppText.bodySmall),
        ),
      );
    }
    if (!context.isExpanded) return _buildCards();
    return _buildTable();
  }

  Widget _buildTable() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppDecorations.cardGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            color: AppDecorations.headerBand,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                for (var i = 0; i < _headers.length; i++)
                  Expanded(
                    flex: _flexes[i],
                    child: Text(
                      _headers[i],
                      textAlign: i == _headers.length - 1
                          ? TextAlign.right
                          : TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutral400,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: consultants.length,
              itemBuilder: (context, index) {
                final c = consultants[index];
                // React's `even:` variant is :nth-child(even) — 1-based —
                // so the stripe lands on 0-based odd indices.
                final stripe = index.isOdd
                    ? AppDecorations.rowStripe
                    : Colors.transparent;
                return Container(
                  color: stripe,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onRowClick(c.id),
                      hoverColor: AppDecorations.rowHover,
                      splashColor: AppDecorations.rowHover,
                      highlightColor: AppDecorations.rowHover,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: _flexes[0],
                              child: Row(
                                children: [
                                  Avatar(
                                    firstName: c.firstName,
                                    lastName: c.lastName,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '${c.salutation.label} ${c.firstName} ${c.lastName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _cell(c.gender.label, flex: _flexes[1]),
                            Expanded(
                              flex: _flexes[2],
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: RoleBadge(role: c.role),
                              ),
                            ),
                            _cell(c.phone1, flex: _flexes[3], tabular: true),
                            _cell(
                              c.phone2 ?? '—',
                              flex: _flexes[4],
                              color: AppColors.neutral500,
                              tabular: true,
                            ),
                            _cell(
                              formatInr(c.fees),
                              flex: _flexes[5],
                              align: TextAlign.right,
                              weight: FontWeight.w500,
                              tabular: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Mobile card list (below expanded): one tappable card per consultant
  /// — Avatar, name with the RoleBadge below it, fees on the right.
  /// Card: borderless + elevated (cardGradient + cardShadow), radius 12,
  /// padding 16, navy-800 press feedback.
  Widget _buildCards() {
    return ListView.builder(
      itemCount: consultants.length,
      itemBuilder: (context, index) {
        final c = consultants[index];
        final borderRadius = BorderRadius.circular(12);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              // Borderless + elevated, same recipe as the desktop cards.
              gradient: AppDecorations.cardGradient,
              boxShadow: AppDecorations.cardShadow,
              borderRadius: borderRadius,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: borderRadius,
              child: InkWell(
                onTap: () => onRowClick(c.id),
                borderRadius: borderRadius,
                hoverColor: AppDecorations.mobileCardPressed,
                splashColor: AppDecorations.mobileCardPressed,
                highlightColor: AppDecorations.mobileCardPressed,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Avatar(
                        firstName: c.firstName,
                        lastName: c.lastName,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.salutation.label} ${c.firstName} ${c.lastName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RoleBadge(role: c.role),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatInr(c.fees),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _cell(
    String text, {
    required int flex,
    Color color = AppColors.neutral300,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.left,
    bool tabular = false,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: TextStyle(
          fontSize: 16,
          color: color,
          fontWeight: weight,
          fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        ),
      ),
    );
  }
}
