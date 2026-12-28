import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/appointment_status_pill.dart';

/// One display row: the appointment plus the resolved person names
/// (appointments reference customer / consultant by id only).
typedef AppointmentRow = ({
  Appointment appointment,
  String customerName,
  String consultantName,
});

/// Appointments table — same recipe as [CustomerTable]: navy gradient
/// card, translucent header band, even-row stripes, hover feedback.
/// Below the expanded breakpoint renders as a card list instead — a
/// five-column table is unreadable on narrow screens.
class AppointmentTable extends StatelessWidget {
  final List<AppointmentRow> rows;
  final ValueChanged<String> onRowClick;

  const AppointmentTable({
    super.key,
    required this.rows,
    required this.onRowClick,
  });

  static const _headers = ['Date', 'Time Slot', 'Customer', 'Consultant', 'Status'];
  static const _flexes = [2, 2, 3, 3, 2];

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Text('No appointments found', style: AppText.bodySmall),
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
                      style: TextStyle(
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
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final r = rows[index];
                final a = r.appointment;
                // Even rows striped (odd zero-based indices), same as
                // the React `even:` rows in CustomerTable.
                final stripe = index.isOdd
                    ? AppDecorations.rowStripe
                    : Colors.transparent;
                return Container(
                  color: stripe,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onRowClick(a.id),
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
                            _cell(formatDate(a.date), flex: _flexes[0]),
                            _cell(a.timeSlot, flex: _flexes[1], tabular: true),
                            _cell(r.customerName, flex: _flexes[2]),
                            _cell(r.consultantName, flex: _flexes[3]),
                            Expanded(
                              flex: _flexes[4],
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppointmentStatusPill(
                                  status: a.status,
                                ),
                              ),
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

  /// Compact layout: one tappable card per appointment — borderless +
  /// elevated, same recipe as the desktop cards (CustomerTable cards).
  Widget _buildCards() {
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final r = rows[index];
        final a = r.appointment;
        final borderRadius = BorderRadius.circular(12);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: AppDecorations.cardGradient,
              boxShadow: AppDecorations.cardShadow,
              borderRadius: borderRadius,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onRowClick(a.id),
                borderRadius: borderRadius,
                hoverColor: AppDecorations.mobileCardPressed,
                splashColor: AppDecorations.mobileCardPressed,
                highlightColor: AppDecorations.mobileCardPressed,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${formatDate(a.date)} · ${a.timeSlot}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              r.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.neutral300,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'with ${r.consultantName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.neutral400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      AppointmentStatusPill(status: a.status),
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
          color: AppColors.neutral300,
          fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        ),
      ),
    );
  }
}
