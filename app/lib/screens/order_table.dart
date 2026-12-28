import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../repositories/order_mappers.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/hover_row.dart';
import '../widgets/kebab_menu.dart';
import '../widgets/order_priority_pill.dart';
import '../widgets/order_status_pill.dart';

/// Orders table — port of web/src/components/OrderTable.tsx.
/// Navy gradient card with a translucent header band, odd-index row
/// stripes, and hover feedback. Every row exposes the kebab: Export PDF
/// on all orders, Delete only on drafts (confirmed/cancelled orders are
/// permanent records — KebabMenu omits Delete when onDelete is null).
/// Rows are NOT clickable. Below the expanded breakpoint (phones /
/// small tablets) renders as a card list instead — a five-column table
/// is unreadable on narrow screens.
class OrderTable extends StatelessWidget {
  final List<Order> orders;
  final String Function(String customerId) customerName;
  final void Function(String orderId) onDelete;
  final void Function(String orderId)? onExportPdf;

  const OrderTable({
    super.key,
    required this.orders,
    required this.customerName,
    required this.onDelete,
    this.onExportPdf,
  });

  static const _headers = ['Order ID', 'Customer', 'Order Date', 'Status', ''];
  static const _flexes = [2, 3, 2, 4, 1];

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Text(
            'No orders yet — create one with "New order"',
            style: AppText.bodySmall,
          ),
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
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final o = orders[index];
                // React `even:` stripes the 2nd, 4th, ... rows (1-based),
                // i.e. odd zero-based indices.
                final stripe = index.isOdd
                    ? AppDecorations.rowStripe
                    : Colors.transparent;
                return HoverRow(
                  stripe: stripe,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(flex: _flexes[0], child: _orderNumber(o)),
                        _cell(customerName(o.customerId), flex: _flexes[1]),
                        _cell(dateOnly(o.orderDate), flex: _flexes[2]),
                        Expanded(flex: _flexes[3], child: _statusCells(o)),
                        Expanded(flex: _flexes[4], child: _actions(o)),
                      ],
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

  /// Compact layout: one card per order instead of the table — ports
  /// the React `md:hidden` card list (order number + pills on row 1,
  /// customer on row 2, date + draft kebab on row 3). Cards are not
  /// clickable either.
  Widget _buildCards() {
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final o = orders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              // Borderless + elevated, same recipe as the desktop cards.
              gradient: AppDecorations.cardGradient,
              boxShadow: AppDecorations.cardShadow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _orderNumber(o)),
                      OrderStatusPill(status: o.status),
                      const SizedBox(width: 8),
                      OrderPriorityPill(priority: o.priority),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    customerName(o.customerId),
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.neutral300,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dateOnly(o.orderDate),
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.neutral500,
                          ),
                        ),
                      ),
                      _kebab(o),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Order number, white w500 with tabular figures (React
  /// `text-white font-medium font-mono`).
  static Widget _orderNumber(Order o) {
    return Text(
      o.orderNumber,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.white,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  static Widget _cell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 16, color: AppColors.neutral300),
      ),
    );
  }

  /// Status pill + priority pill side by side (React renders the
  /// status chip; the priority chip travels with it). Scrolls
  /// horizontally if both pills exceed the column width.
  static Widget _statusCells(Order o) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OrderStatusPill(status: o.status),
          const SizedBox(width: 8),
          OrderPriorityPill(priority: o.priority),
        ],
      ),
    );
  }

  /// Every row gets the kebab: Export PDF on all orders, Delete only
  /// on drafts (confirmed/cancelled are permanent records, so their
  /// onDelete is null and KebabMenu omits the item).
  Widget _kebab(Order o) {
    final isDraft = o.status == OrderStatus.draft;
    if (!isDraft && onExportPdf == null) {
      // No actions available for this row — render nothing rather
      // than an empty kebab button.
      return const SizedBox.shrink();
    }
    return KebabMenu(
      onDelete: isDraft ? () => onDelete(o.id) : null,
      extraItems: onExportPdf == null
          ? const []
          : [
              KebabMenu.menuItem(
                'export_pdf',
                Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 16,
                  color: AppColors.neutral200,
                ),
                'Export PDF',
              ),
            ],
      onExtraSelected: (value) {
        if (value == 'export_pdf') onExportPdf?.call(o.id);
      },
    );
  }

  Widget _actions(Order o) {
    return Align(
      alignment: Alignment.centerRight,
      child: _kebab(o),
    );
  }
}
