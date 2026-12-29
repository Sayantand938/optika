import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// ASCII code units of the '%PDF' magic header.
const _pdfHeader = [0x25, 0x50, 0x44, 0x46];

bool _startsWithPdf(List<int> bytes) {
  if (bytes.length < _pdfHeader.length) return false;
  for (var i = 0; i < _pdfHeader.length; i++) {
    if (bytes[i] != _pdfHeader[i]) return false;
  }
  return true;
}

OrderPdfData _fullData() => OrderPdfData(
      shopName: 'Optika Opticals',
      orderNumber: 'ORD-1042',
      orderDate: DateTime(2026, 12, 30),
      statusLabel: 'Confirmed',
      priorityLabel: 'Normal',
      customerName: 'Asha Rao',
      customerPhone: '+91 98450 12345',
      consultantName: 'Dr. Mehta',
      consultationDate: DateTime(2026, 12, 28),
      prescription: const Prescription(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 90,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.5,
      ),
      lines: const [
        OrderPdfLine(
            description: 'Frame - Aerolite', quantity: 1, unitPrice: 1500),
        OrderPdfLine(
            description: 'Lens - Progressive', quantity: 2, unitPrice: 2500.5),
      ],
      discount: 500,
      advance: 1000,
      paymentMethod: 'UPI',
      notes: 'Ready for delivery in 3 days.',
    );

void main() {
  group('buildOrderPdf', () {
    test('full data produces a non-empty PDF', () async {
      final bytes = await buildOrderPdf(_fullData());
      expect(bytes, isNotEmpty);
      expect(_startsWithPdf(bytes), isTrue);
      expect(bytes.length, greaterThan(2000));
    });

    test('minimal data does not throw', () async {
      final data = OrderPdfData(
        shopName: 'Optika Opticals',
        orderNumber: 'ORD-1',
        orderDate: DateTime(2026, 1, 1),
        statusLabel: 'New',
        priorityLabel: 'Normal',
        customerName: 'Walk-in Customer',
        lines: const [],
        discount: 0,
        advance: 0,
      );
      final bytes = await buildOrderPdf(data);
      expect(_startsWithPdf(bytes), isTrue);
    });
  });

  group('OrderPdfLine.lineTotal', () {
    test('multiplies unit price by quantity', () {
      const line = OrderPdfLine(
          description: 'Lens', quantity: 3, unitPrice: 499.5);
      expect(line.lineTotal, 1498.5);
    });
  });
}
