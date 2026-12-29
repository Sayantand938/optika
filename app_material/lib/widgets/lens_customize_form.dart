import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

/// Editable lens form for wizard step 3 — prefilled from a selected
/// catalogue template. Dropdown-category fields (Type, Material,
/// Coating, Index) are hidden — they were used as filters to narrow
/// down the product and are carried into the draft silently as
/// managed labels. Only the typeable fields (Brand, Model,
/// Description, MRP, Offer Price) are shown and editable. Reports the
/// current [LensDraft] via [onDraftChanged] on every edit. Embedded
/// widget (no Scaffold) — the parent step page provides the scroll
/// context.
class LensCustomizeForm extends StatefulWidget {
  /// The template to prefill from; null clears the form.
  final Lens? template;

  /// Called with the current draft whenever any field changes.
  final ValueChanged<LensDraft> onDraftChanged;

  const LensCustomizeForm({
    super.key,
    required this.template,
    required this.onDraftChanged,
  });

  @override
  State<LensCustomizeForm> createState() => _LensCustomizeFormState();
}

class _LensCustomizeFormState extends State<LensCustomizeForm> {
  final _brandName = TextEditingController();
  final _modelCode = TextEditingController();
  final _description = TextEditingController();
  final _mrp = TextEditingController();
  final _offerPrice = TextEditingController();
  String _type = '';
  String _material = '';
  String _coating = '';
  String _index = '';

  @override
  void initState() {
    super.initState();
    _prefill(widget.template);
  }

  @override
  void didUpdateWidget(LensCustomizeForm old) {
    super.didUpdateWidget(old);
    if (widget.template != old.template) _prefill(widget.template);
  }

  void _prefill(Lens? l) {
    if (l == null) {
      _brandName.clear();
      _modelCode.clear();
      _description.clear();
      _mrp.clear();
      _offerPrice.clear();
      _type = '';
      _material = '';
      _coating = '';
      _index = '';
    } else {
      _brandName.text = l.brandName;
      _modelCode.text = l.modelCode;
      _description.text = l.description;
      _type = l.lensType;
      _material = l.lensMaterial;
      _coating = l.lensCoating;
      _index = l.lensIndex;
      _mrp.text = _numText(l.mrp);
      _offerPrice.text = _numText(l.offerPrice);
    }
    // Emit once so the parent holds a draft even when the user adds
    // the line without editing any field first (previously a silent
    // no-op). The parent callback is a plain field assignment.
    _emit();
  }

  @override
  void dispose() {
    _brandName.dispose();
    _modelCode.dispose();
    _description.dispose();
    _mrp.dispose();
    _offerPrice.dispose();
    super.dispose();
  }

  static String _numText(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

  void _emit() {
    final mrp = double.tryParse(_mrp.text.trim());
    final price = double.tryParse(_offerPrice.text.trim());
    if (mrp == null || price == null) return;
    if (_brandName.text.trim().isEmpty || _modelCode.text.trim().isEmpty) {
      return;
    }
    widget.onDraftChanged(LensDraft(
      brandName: _brandName.text.trim(),
      modelCode: _modelCode.text.trim(),
      lensType: _type,
      lensMaterial: _material,
      lensCoating: _coating,
      lensIndex: _index,
      mrp: mrp,
      offerPrice: price,
      description: _description.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _field(TextFormField(
          controller: _brandName,
          decoration: const InputDecoration(labelText: 'Brand Name'),
          onChanged: (_) => _emit(),
        )),
        _field(TextFormField(
          controller: _modelCode,
          decoration: const InputDecoration(labelText: 'Model Code'),
          onChanged: (_) => _emit(),
        )),
        _field(TextFormField(
          controller: _description,
          decoration: const InputDecoration(labelText: 'Lens Description'),
          onChanged: (_) => _emit(),
        )),
        _field(TextFormField(
          controller: _mrp,
          decoration: const InputDecoration(labelText: 'MRP (₹)'),
          keyboardType: TextInputType.number,
          onChanged: (_) => _emit(),
        )),
        _field(TextFormField(
          controller: _offerPrice,
          decoration: const InputDecoration(labelText: 'Offer Price (₹)'),
          keyboardType: TextInputType.number,
          onChanged: (_) => _emit(),
        )),
      ],
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
}
