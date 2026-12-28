import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../providers/frames_provider.dart';

/// Frame form — stock M3 widgets only. Dual mode like the customer
/// form: no [existing] frame → add (list FAB); with one → edit
/// (preview kebab), prefilled, saving through `replace`. Dropdown
/// options come from the managed dropdown lists; validation runs
/// through the engine draft (Rule 6: engine throws, UI shows the
/// clean message).
class FrameFormPage extends ConsumerStatefulWidget {
  const FrameFormPage({super.key, this.existing});

  /// Null → add mode; non-null → edit mode for this frame.
  final Frame? existing;

  @override
  ConsumerState<FrameFormPage> createState() => _FrameFormPageState();
}

class _FrameFormPageState extends ConsumerState<FrameFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _brandName = TextEditingController();
  final _modelCode = TextEditingController();
  final _size = TextEditingController();
  final _mrp = TextEditingController();
  final _offerPrice = TextEditingController();
  late String _frameCategory;
  late String _gender;
  late String _frameMaterial;
  late String _frameShape;
  late String _frameColor;
  late String _warranty;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _brandName.text = e.brandName;
      _modelCode.text = e.modelCode;
      _size.text = e.size;
      _frameCategory = e.frameCategory;
      _gender = e.gender;
      _frameMaterial = e.frameMaterial;
      _frameShape = e.frameShape;
      _frameColor = e.frameColor;
      _warranty = e.warranty;
      _mrp.text = _numText(e.mrp);
      _offerPrice.text = _numText(e.offerPrice);
    } else {
      _frameCategory = DropdownCatalog.defaultsFor('frame_category').first;
      _gender = DropdownCatalog.defaultsFor('gender').first;
      _frameMaterial = DropdownCatalog.defaultsFor('frame_material').first;
      _frameShape = DropdownCatalog.defaultsFor('frame_shape').first;
      _frameColor = DropdownCatalog.defaultsFor('frame_color').first;
      _warranty = DropdownCatalog.defaultsFor('warranty').first;
    }
  }

  @override
  void dispose() {
    _brandName.dispose();
    _modelCode.dispose();
    _size.dispose();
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
    final draft = FrameDraft(
      brandName: _brandName.text.trim(),
      modelCode: _modelCode.text.trim(),
      size: _size.text.trim(),
      frameCategory: _frameCategory,
      gender: _gender,
      frameMaterial: _frameMaterial,
      frameShape: _frameShape,
      frameColor: _frameColor,
      warranty: _warranty,
      mrp: double.parse(_mrp.text.trim()),
      offerPrice: double.parse(_offerPrice.text.trim()),
    );
    try {
      final notifier = ref.read(framesProvider.notifier);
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
    final categories = ref.watch(dropdownLabelsProvider('frame_category'));
    final genders = ref.watch(dropdownLabelsProvider('gender'));
    final materials = ref.watch(dropdownLabelsProvider('frame_material'));
    final shapes = ref.watch(dropdownLabelsProvider('frame_shape'));
    final colors = ref.watch(dropdownLabelsProvider('frame_color'));
    final warranties = ref.watch(dropdownLabelsProvider('warranty'));
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Frame' : 'Add Frame'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              controller: _size,
              decoration: const InputDecoration(labelText: 'Size'),
              validator: _required,
            )),
            _dropdown('Category', categories, _frameCategory,
                (v) => setState(() => _frameCategory = v)),
            _dropdown('Gender', genders, _gender,
                (v) => setState(() => _gender = v)),
            _dropdown('Material', materials, _frameMaterial,
                (v) => setState(() => _frameMaterial = v)),
            _dropdown('Shape', shapes, _frameShape,
                (v) => setState(() => _frameShape = v)),
            _dropdown('Color', colors, _frameColor,
                (v) => setState(() => _frameColor = v)),
            _dropdown('Warranty', warranties, _warranty,
                (v) => setState(() => _warranty = v)),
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
                  : Text(_isEdit ? 'Save Changes' : 'Save Frame'),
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
    return _field(DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final o in options)
          DropdownMenuItem(value: o, child: Text(o)),
      ],
      onChanged: (v) => onChanged(v!),
      validator: _required,
    ));
  }
}
