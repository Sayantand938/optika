import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/avatar.dart';

/// Customers table — port of web/src/components/CustomerTable.tsx.
/// Navy gradient card with a translucent header band, even-row stripes
/// (React `even:` = 2nd, 4th, ... rows), and hover feedback. The Name
/// cell leads with an [Avatar]. Below the expanded
/// breakpoint (phones / small tablets) renders as a card list instead —
/// a five-column table is unreadable on narrow screens.
class CustomerTable extends StatelessWidget {
  final List<Customer> customers;
  final ValueChanged<String> onRowClick;

  const CustomerTable({
    super.key,
    required this.customers,
    required this.onRowClick,
  });

  static const _headers = ['Name', 'Gender', 'Age Group', 'Phone 1', 'Phone 2'];
  static const _flexes = [3, 2, 2, 2, 2];

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Text('No customers found', style: AppText.bodySmall),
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
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final c = customers[index];
                // React `even:` stripes the 2nd, 4th, ... rows (1-based),
                // i.e. odd zero-based indices.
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
                                      Expanded(child: _name(c)),
                                    ],
                                  ),
                                ),
                                _cell(c.gender.label, flex: _flexes[1]),
                                _cell(c.ageGroup.label, flex: _flexes[2]),
                                _cell(c.phone1, flex: _flexes[3], tabular: true),
                                _cell(
                                  c.phone2 ?? '—',
                                  flex: _flexes[4],
                                  color: AppColors.neutral500,
                                  tabular: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Compact layout: one tappable card per customer instead of the table —
  /// ports the React `md:hidden` card list (Avatar sm + name +
  /// "gender, ageGroup" + phone 1 on the right).
  Widget _buildCards() {
    return ListView.builder(
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final c = customers[index];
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
                            _name(c),
                            const SizedBox(height: 2),
                            Text(
                              '${c.gender.label}, ${c.ageGroup.label}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.neutral400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        c.phone1,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.neutral300,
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

  /// Salutation + first + last name, white w500, single line (React
  /// `text-white font-medium` / mobile `truncate`).
  static Widget _name(Customer c) {
    return Text(
      '${c.salutation.label} ${c.firstName} ${c.lastName}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.white,
      ),
    );
  }

  static Widget _cell(
    String text, {
    required int flex,
    Color color = AppColors.neutral300,
    FontWeight weight = FontWeight.w400,
    bool tabular = false,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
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
