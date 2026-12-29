import 'dart:typed_data';

import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;

import '../models/prescription.dart';
import 'order_pdf_data.dart';
import 'order_pdf_format.dart';

const _small = pw.TextStyle(fontSize: 10);
const _smallBold = pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold);

/// Builds the A4 order document and returns the PDF bytes.
///
/// Note: every null-safe release of package:pdf (3.x, required by
/// Dart 3) made [pw.Document.save] asynchronous, so this returns a
/// [Future] of the bytes rather than the bytes synchronously.
///
/// [fontBytes] / [boldFontBytes] optionally embed a Unicode font
/// (e.g. Noto Sans, supplied by the Flutter app from its assets):
/// the built-in Helvetica has no ₹ glyph (U+20B9), so rupee amounts
/// would otherwise render without the sign. When null, the
/// package:pdf default theme (Helvetica) is used.
Future<List<int>> buildOrderPdf(
  OrderPdfData data, {
  List<int>? fontBytes,
  List<int>? boldFontBytes,
}) async {
  final doc = pw.Document(theme: _buildTheme(fontBytes, boldFontBytes));
  doc.addPage(
    pw.Page(
      pageFormat: pdf.PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _buildHeader(data),
          pw.SizedBox(height: 12),
          pw.Divider(),
          pw.SizedBox(height: 12),
          _buildParties(data),
          pw.SizedBox(height: 16),
          _buildItems(data),
          pw.SizedBox(height: 12),
          _buildTotals(data),
          if (data.prescription != null) ...[
            pw.SizedBox(height: 16),
            _buildPrescription(data.prescription!),
          ],
          if (data.notes != null && data.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(data.notes!, style: _small),
          ],
        ],
      ),
    ),
  );
  return doc.save();
}

/// Theme embedding the caller-supplied Unicode font, or null (package:pdf
/// default) when [fontBytes] is null. [boldFontBytes] falls back to the
/// regular face when omitted.
pw.ThemeData? _buildTheme(List<int>? fontBytes, List<int>? boldFontBytes) {
  if (fontBytes == null) return null;
  final base = pw.TtfFont(ByteData.sublistView(Uint8List.fromList(fontBytes)));
  final bold = boldFontBytes == null
      ? base
      : pw.TtfFont(ByteData.sublistView(Uint8List.fromList(boldFontBytes)));
  return pw.ThemeData.withFont(base: base, bold: bold);
}

pw.Widget _buildHeader(OrderPdfData data) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            data.shopName,
            style: const pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            'Order Invoice',
            style: pw.TextStyle(fontSize: 12, color: pdf.PdfColors.grey700),
          ),
        ],
      ),
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text('Order #${data.orderNumber}', style: _small),
          pw.Text(formatPdfDate(data.orderDate), style: _small),
          pw.Text(data.statusLabel, style: _small),
          pw.Text(data.priorityLabel, style: _small),
        ],
      ),
    ],
  );
}

pw.Widget _buildParties(OrderPdfData data) {
  final columns = <pw.Widget>[
    _partyColumn('Bill To', [
      data.customerName,
      if (data.customerPhone != null) data.customerPhone!,
    ]),
  ];
  final consultant = data.consultantName;
  if (consultant != null) {
    columns.add(
      _partyColumn('Consultant', [
        consultant,
        if (data.consultationDate != null)
          formatPdfDate(data.consultationDate!),
      ]),
    );
  }
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [for (final column in columns) pw.Expanded(child: column)],
  );
}

pw.Widget _partyColumn(String title, List<String> lines) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(title, style: _smallBold),
      pw.SizedBox(height: 4),
      for (final line in lines) pw.Text(line, style: _small),
    ],
  );
}

pw.Widget _buildItems(OrderPdfData data) {
  return pw.Table(
    columnWidths: {
      0: pw.FractionColumnWidth(0.5),
      1: pw.FractionColumnWidth(0.1),
      2: pw.FractionColumnWidth(0.2),
      3: pw.FractionColumnWidth(0.2),
    },
    children: [
      pw.TableRow(
        children: [
          _cell('Description', bold: true),
          _cell('Qty', bold: true),
          _cell('Unit Price', bold: true),
          _cell('Amount', bold: true),
        ],
      ),
      for (final line in data.lines)
        pw.TableRow(
          children: [
            _cell(line.description),
            _cell('${line.quantity}'),
            _cell(formatPdfMoney(line.unitPrice)),
            _cell(formatPdfMoney(line.lineTotal)),
          ],
        ),
    ],
  );
}

pw.Widget _buildTotals(OrderPdfData data) {
  final subtotal = data.lines.fold(0.0, (sum, line) => sum + line.lineTotal);
  final total = subtotal - data.discount;
  final balance = total - data.advance;
  final rows = <(String, String, bool)>[
    ('Subtotal', formatPdfMoney(subtotal), false),
    ('Discount', formatPdfMoney(-data.discount), false),
    ('Total', formatPdfMoney(total), false),
    ('Advance', formatPdfMoney(-data.advance), false),
    ('Balance Due', formatPdfMoney(balance), true),
  ];
  return pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.SizedBox(
          width: 220,
          child: pw.Column(
            children: [
              for (final row in rows)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(row.$1,
                        style: row.$3 ? _smallBold : _small),
                    pw.Text(row.$2,
                        style: row.$3 ? _smallBold : _small),
                  ],
                ),
            ],
          ),
        ),
        if (data.paymentMethod != null) ...[
          pw.SizedBox(height: 4),
          pw.Text('Payment Method: ${data.paymentMethod}', style: _small),
        ],
      ],
    ),
  );
}

pw.Widget _buildPrescription(Prescription rx) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text('Prescription', style: _smallBold),
      pw.SizedBox(height: 4),
      pw.Table(
        children: [
          pw.TableRow(
            children: [
              _cell(''),
              _cell('SPH', bold: true),
              _cell('CYL', bold: true),
              _cell('AXIS', bold: true),
            ],
          ),
          pw.TableRow(
            children: [
              _cell('OD — Distance'),
              _cell(rx.odSph.toStringAsFixed(2)),
              _cell(rx.odCyl.toStringAsFixed(2)),
              _cell('${rx.odAxis}'),
            ],
          ),
          pw.TableRow(
            children: [
              _cell('OD — Near (auto)'),
              _cell(rx.odNearSph.toStringAsFixed(2)),
              _cell('—'),
              _cell('—'),
            ],
          ),
          pw.TableRow(
            children: [
              _cell('OS — Distance'),
              _cell(rx.osSph.toStringAsFixed(2)),
              _cell(rx.osCyl.toStringAsFixed(2)),
              _cell('${rx.osAxis}'),
            ],
          ),
          pw.TableRow(
            children: [
              _cell('OS — Near (auto)'),
              _cell(rx.osNearSph.toStringAsFixed(2)),
              _cell('—'),
              _cell('—'),
            ],
          ),
        ],
      ),
      pw.SizedBox(height: 4),
      pw.Text('Add: ${rx.add.toStringAsFixed(2)}', style: _small),
    ],
  );
}

pw.Widget _cell(String text, {bool bold = false}) {
  return pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: 4),
    child: pw.Text(text, style: bold ? _smallBold : _small),
  );
}
