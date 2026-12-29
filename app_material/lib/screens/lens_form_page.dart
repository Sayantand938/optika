import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../providers/lenses_provider.dart';

/// Lens form — stock M3 widgets only. Dual mode: no [existing] lens
/// → add (list FAB); with one → edit (preview
/// kebab), prefilled, saving through `replace`. Dropdown options
/// come from the managed dropdown lists; validation runs through the
/// engine draft (Rule 6).
class LensFormPage extends ConsumerStatefulWidget {
  const LensFormPage({super.key, this.existing});

  /// Null → add mode; non-null → edit mode for this lens.
  final Lens? existing;

  @override
  ConsumerState<LensFormPage> createState() => _LensFormPageState();
}

class _LensFormPageState extends ConsumerState<LensFormPage> {
  /// Hardcoded refractive index options for now — may move to the
  /// managed dropdown lists later.
  static const _indexOptions = ['1.56', '1.61', '1.67', '1.74'];

  final _formKey = GlobalKey<FormState>();
  final _brandName = TextEditingController();
  final _modelCode = TextEditingController();
  final _description = TextEditingController();
  final _mrp = TextEditingController();
  final _offerPrice = TextEditingController();
  late String _lensType;
  late String _lensMaterial;
  late String _lensCoating;
  late String _lensIndex;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _brandName.text = e.brandName;
      _modelCode.text = e.modelCode;
      _description.text = e.description;
      _lensType = e.lensType;
      _lensMaterial = e.lensMaterial;
      _lensCoating = e.lensCoating;
      _lensIndex = _numText(e.lensIndex);
      _mrp.text = _numText(e.mrp);
      _offerPrice.text = _numText(e.offerPrice);
    } else {
      _lensType = DropdownCatalog.defaultsFor('lens_type').first;
      _lensMaterial = DropdownCatalog.defaultsFor('lens_material').first;
      _lensCoating = DropdownCatalog.defaultsFor('lens_coating').first;
      _lensIndex = _indexOptions.first;
    }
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

  /// Editable number text: no trailing .0 for whole values.
  static String _numText(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _number(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (double.tryParse(v.trim()) == null) return 'Enter a number';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final draft = LensDraft(
      brandName: _brandName.text.trim(),
      modelCode: _modelCode.text.trim(),
      lensType: _lensType,
      lensMaterial: _lensMaterial,
      lensCoating: _lensCoating,
      lensIndex: double.parse(_lensIndex),
      mrp: double.parse(_mrp.text.trim()),
      offerPrice: double.parse(_offerPrice.text.trim()),
      description: _description.text.trim(),
    );
    try {
      final notifier = ref.read(lensesProvider.notifier);
      if (_isEdit) {
        await notifier.replace(widget.existing!.id, draft);
      } else {
        await notifier.add(draft);
      }
      if (mounted) Navigator.of(context).pop();
    } on ValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final types = ref.watch(dropdownLabelsProvider('lens_type'));
    final materials = ref.watch(dropdownLabelsProvider('lens_material'));
    final coatings = ref.watch(dropdownLabelsProvider('lens_coating'));
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Lens' : 'Add Lens'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _dropdown('Type', types, _lensType,
                (v) => setState(() => _lensType = v)),
            _dropdown('Material', materials, _lensMaterial,
                (v) => setState(() => _lensMaterial = v)),
            _dropdown('Coating', coatings, _lensCoating,
                (v) => setState(() => _lensCoating = v)),
            _dropdown('Refractive Index', _indexOptions, _lensIndex,
                (v) => setState(() => _lensIndex = v)),
            _field(TextFormField(
              controller: _brandName,
              decoration: const InputDecoration(labelText: 'Brand Name'),
              validator: _required,
              textCapitalization: TextCapitalization.words,
            )),
            _field(TextFormField(
              controller: _modelCode,
              decoration: const InputDecoration(labelText: 'Model Code'),
              validator: _required,
            )),
            _field(TextFormField(
              controller: _description,
              decoration:
                  const InputDecoration(labelText: 'Lens Description'),
            )),
            _field(TextFormField(
              controller: _mrp,
              decoration: const InputDecoration(labelText: 'MRP (₹)'),
              validator: _number,
              keyboardType: TextInputType.number,
            )),
            _field(TextFormField(
              controller: _offerPrice,
              decoration:
                  const InputDecoration(labelText: 'Offer Price (₹)'),
              validator: _number,
              keyboardType: TextInputType.number,
            )),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Save Changes' : 'Save Lens'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  Widget _dropdown(String label, List<String> options, String value,
      ValueChanged<String> onChanged) {
    // Guarantee the current value is in the list (edit mode may carry
    // a legacy value not in the current options, e.g. index 1.5).
    final items = options.contains(value) ? options : [value, ...options];
    return _field(DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final o in items)
          DropdownMenuItem(value: o, child: Text(o)),
      ],
      onChanged: (v) => onChanged(v!),
      validator: _required,
    ));
  }
}
