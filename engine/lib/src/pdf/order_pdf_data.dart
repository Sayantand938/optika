import '../models/prescription.dart';

/// One resolved item line on the order document.
class OrderPdfLine {
  final String description;
  final int quantity;
  final double unitPrice;
  const OrderPdfLine({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });
  double get lineTotal => unitPrice * quantity;
}

/// Everything the order document needs. The engine is
/// persistence-agnostic, so the caller resolves customer, consultant
/// and product names and passes them in.
class OrderPdfData {
  final String shopName;
  final String orderNumber;
  final DateTime orderDate;
  final String statusLabel;
  final String priorityLabel;
  final String customerName;
  final String? customerPhone;
  final String? consultantName;
  final DateTime? consultationDate;
  final Prescription? prescription;
  final List<OrderPdfLine> lines;
  final double discount;
  final double advance;
  final String? paymentMethod;
  final String? notes;
  const OrderPdfData({
    required this.shopName,
    required this.orderNumber,
    required this.orderDate,
    required this.statusLabel,
    required this.priorityLabel,
    required this.customerName,
    required this.lines,
    required this.discount,
    required this.advance,
    this.customerPhone,
    this.consultantName,
    this.consultationDate,
    this.prescription,
    this.paymentMethod,
    this.notes,
  });
}
