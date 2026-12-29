import 'dart:developer';

import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/pdf_share_provider.dart';

/// Assembles the PDF document data for one order. The engine builder
/// is persistence-agnostic, so this resolves the customer, consultant
/// and lens names through the loaded providers and passes plain
/// labels in. Frame lines carry their own snapshot — the PDF line is
/// generated from the snapshot's summary plus any notes. Lens names
/// fall back to the raw id when the catalogue list has not loaded or
/// the product was removed.
Future<OrderPdfData> buildOrderPdfData(WidgetRef ref, String orderId) async {
  final repo = ref.read(orderRepositoryProvider);
  final order = await repo.getById(orderId);
  if (order == null) {
    throw NotFoundException('Order not found');
  }
  final items = await repo.listItems(orderId);

  // Ensure the catalogue lists are loaded so names resolve even when
  // the user exports before opening those screens (the byId providers
  // read synchronous state).
  await ref.read(customersProvider.future);
  await ref.read(lensesProvider.future);
  if (order.consultantId != null) {
    await ref.read(consultantsProvider.future);
  }

  final customer = ref.read(customerByIdProvider(order.customerId));
  final consultant = order.consultantId == null
      ? null
      : ref.read(consultantByIdProvider(order.consultantId!));

  String lineDescription(OrderItem item) {
    if (item.productType == OrderItemType.frame) {
      final f = item.frame;
      if (f == null) return 'frame';
      // The wizard's Description field auto-fills with the summary and
      // is free-form (user edits win), so the stored text is rendered
      // as-is; the derived summary is only the fallback for lines
      // stored without a description.
      final description = f.notes.trim();
      return description.isEmpty
          ? 'frame — ${f.summary}'
          : 'frame — $description';
    }
    final snapshot = item.lens;
    if (snapshot != null) {
      return 'lens — ${snapshot.brandName} ${snapshot.modelCode}';
    }
    final l = ref.read(lensByIdProvider(item.productId ?? ''));
    final name =
        l == null ? (item.productId ?? 'lens') : '${l.brandName} ${l.modelCode}';
    return 'lens — $name';
  }

  String personName(String salutation, String first, String last) =>
      '$salutation $first $last';

  return OrderPdfData(
    shopName: 'Optika',
    orderNumber: order.orderNumber,
    orderDate: order.orderDate,
    statusLabel: order.status.label,
    priorityLabel: order.priority,
    customerName: customer == null
        ? '—'
        : personName(
            customer.salutation,
            customer.firstName,
            customer.lastName,
          ),
    customerPhone: customer?.phone1,
    consultantName: consultant == null
        ? null
        : personName(
            consultant.salutation,
            consultant.firstName,
            consultant.lastName,
          ),
    consultationDate: order.consultationDate,
    prescription: order.prescription,
    lines: [
      for (final item in items)
        OrderPdfLine(
          description: lineDescription(item),
          quantity: item.quantity,
          unitPrice: item.unitPrice,
        ),
    ],
    discount: order.discount,
    advance: order.advance,
    paymentMethod: order.paymentMethod,
    notes: order.notes,
  );
}

/// Builds the order PDF and opens the platform share sheet (save to
/// Files, send via WhatsApp, print) via [pdfShareProvider]. Errors
/// surface as a SnackBar with a clean message (Rule 6); the full
/// error is logged internally.
Future<void> exportOrderPdf(
  WidgetRef ref,
  BuildContext context,
  String orderId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final data = await buildOrderPdfData(ref, orderId);
    final fonts = await _loadPdfFonts();
    final bytes = await buildOrderPdf(
      data,
      fontBytes: fonts.regular,
      boldFontBytes: fonts.bold,
    );
    await ref.read(pdfShareProvider)(
      Uint8List.fromList(bytes),
      'order-${data.orderNumber}.pdf',
    );
  } on ValidationException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } on NotFoundException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e, st) {
    log('Order PDF export failed', error: e, stackTrace: st);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Could not export the PDF on this device'),
      ),
    );
  }
}

/// Noto Sans embeds the ₹ glyph (Helvetica has no U+20B9). Under
/// flutter test the asset bundle carries no fonts, so fall back to
/// the built-in font — the bytes stay valid and tests stub the share
/// step via pdfShareProvider.
Future<({List<int>? regular, List<int>? bold})> _loadPdfFonts() async {
  try {
    final regular =
        await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final bold = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    return (
      regular: regular.buffer
          .asUint8List(regular.offsetInBytes, regular.lengthInBytes),
      bold: bold.buffer
          .asUint8List(bold.offsetInBytes, bold.lengthInBytes),
    );
  } catch (_) {
    return (regular: null, bold: null);
  }
}
