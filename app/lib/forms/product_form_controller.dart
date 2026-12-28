import 'package:material_ui/material_ui.dart';

import '../widgets/app_form_field.dart';

/// Shared state for the product forms (frame + lens): the text
/// controllers both FrameFormPage.tsx and LensFormPage.tsx have in
/// common, plus the size / lensIndex controllers each form uses.
///
/// A ChangeNotifier so the form rebuilds — and the derived read-only
/// Description re-renders live — when any field changes. Entity-specific
/// enum state (category, material, ...) stays in the form page itself,
/// exactly like PersonFormController leaves age group / role to the
/// person forms.
class ProductFormController extends ChangeNotifier {
  final brandName = TextEditingController();
  final modelCode = TextEditingController();
  final size = TextEditingController(); // frame form only
  final lensIndex = TextEditingController(); // lens form only
  final mrp = TextEditingController();
  final offerPrice = TextEditingController();

  ProductFormController() {
    for (final c in _all) {
      c.addListener(notifyListeners);
    }
  }

  List<TextEditingController> get _all => [
    brandName,
    modelCode,
    size,
    lensIndex,
    mrp,
    offerPrice,
  ];

  @override
  void dispose() {
    for (final c in _all) {
      c.removeListener(notifyListeners);
      c.dispose();
    }
    super.dispose();
  }

  /// Required + numeric validator for the price / index fields.
  static String? numberValidator(String? value) {
    final required = requiredValidator(value);
    if (required != null) return required;
    if (double.tryParse(value!.trim()) == null) return 'Must be a number';
    return null;
  }

  /// Formats a stored double the way React's String(value) does:
  /// 2500.0 -> '2500', 1.5 -> '1.5'.
  static String formatNumber(double value) =>
      value == value.truncateToDouble()
          ? value.toStringAsFixed(0)
          : value.toString();
}
