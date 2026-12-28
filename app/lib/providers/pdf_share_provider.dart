import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

/// The platform share step for exported PDFs, behind a provider so
/// tests can override it — Printing.sharePdf hangs under flutter test
/// (no platform channel), which would stall any test that taps
/// through the export flow.
typedef PdfShareFn = Future<void> Function(Uint8List bytes, String filename);

final pdfShareProvider = Provider<PdfShareFn>(
  (ref) => (bytes, filename) =>
      Printing.sharePdf(bytes: bytes, filename: filename),
);
