import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../providers/wizard_items_provider.dart';

/// Direct-entry frame section for wizard step 3.
///
/// Frames are no longer picked from a catalogue — the user types the
/// details here and each add stores a [FrameSnapshot] on the order
/// line (AGENTS.md Rule 14). Dropdown fields come from the managed
/// Settings lists in the owner's serial order: category, gender,
/// material, size, shape, color, warranty.
///
/// The **Description** field auto-fills with the typed/selected values
/// (brand model size … warranty, space-separated — owner request) as
/// the user fills the form. The box sits right after Warranty,
/// before the MRP / offer price fields (owner request).
/// It is free-form: once the user edits it manually, auto-fill stops
/// and their text wins — it can be edited or cleared freely (owner
/// decision). It is stored in the snapshot's `notes` column (no
/// schema change); the PDF renders the stored description, falling
/// back to the derived [FrameSnapshot.summary] when it is empty.
class FrameEntrySection extends ConsumerStatefulWidget {
  const FrameEntrySection({super.key, this.showAddButton = true});

  /// When false the section renders no Add button of its own — the
  /// parent drove [FrameEntrySectionState.addToOrder] from one
  /// combined button in the dropped Complete mode (owner request).
  /// Retained in case Complete mode returns; always true today.
  final bool showAddButton;

  @override
  ConsumerState<FrameEntrySection> createState() =>
      FrameEntrySectionState();
}

/// Public so the parent can drive the form from the combined
/// Complete-mode button via a [GlobalKey].
class FrameEntrySectionState extends ConsumerState<FrameEntrySection> {
  final _brandName = TextEditingController();
  final _modelCode = TextEditingController();
  final _mrp = TextEditingController();
  final _offerPrice = TextEditingController();
  final _description = TextEditingController();

  late String _size;
  late String _category;
  late String _gender;
  late String _material;
  late String _shape;
  late String _color;
  late String _warranty;

  /// Once the user edits the description manually, auto-fill stops.
  var _descriptionTouched = false;

  @override
  void initState() {
    super.initState();
    _resetDropdowns();
    _syncDescription();
  }

  /// First option of a managed list, falling back to the catalog
  /// defaults when the list is empty or still loading.
  String _firstOf(String key) {
    final labels = ref.read(dropdownLabelsProvider(key));
    return labels.isEmpty
        ? DropdownCatalog.defaultsFor(key).first
        : labels.first;
  }

  void _resetDropdowns() {
    _size = _firstOf('frame_size');
    _category = _firstOf('frame_category');
    _gender = _firstOf('gender');
    _material = _firstOf('frame_material');
    _shape = _firstOf('frame_shape');
    _color = _firstOf('frame_color');
    _warranty = _firstOf('warranty');
  }

  /// The values typed/selected so far, joined in the form's serial
  /// order like [FrameSnapshot.summary] (category, brand, model,
  /// gender, material, size, shape, color, warranty; empty text
  /// fields skipped).
  String _liveSummary() => [
        _category,
        _brandName.text.trim(),
        _modelCode.text.trim(),
        _gender,
        _material,
        _size,
        _shape,
        _color,
        _warranty,
      ].where((p) => p.isNotEmpty).join(' ');

  /// Refreshes the description from the current fields — unless the
  /// user has edited it manually (their text wins).
  void _syncDescription() {
    if (!_descriptionTouched) _description.text = _liveSummary();
  }

  @override
  void dispose() {
    _brandName.dispose();
    _modelCode.dispose();
    _mrp.dispose();
    _offerPrice.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<bool> addToOrder() async {
    final mrp = double.tryParse(_mrp.text.trim());
    final price = double.tryParse(_offerPrice.text.trim());
    if (mrp == null || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid MRP and offer price')),
      );
      return false;
    }
    final snapshot = FrameSnapshot(
      brandName: _brandName.text.trim(),
      modelCode: _modelCode.text.trim(),
      size: _size,
      frameCategory: _category,
      gender: _gender,
      frameMaterial: _material,
      frameShape: _shape,
      frameColor: _color,
      warranty: _warranty,
      mrp: mrp,
      offerPrice: price,
      notes: _description.text.trim(),
    );
    // Quantity starts at 1 — it is managed afterwards with the +/- 
    // steppers on the order line (owner request: no qty input here).
    await ref.read(wizardItemsProvider.notifier).addFrameItem(snapshot, 1);
    if (!mounted) return false;
    final error = ref.read(wizardItemsProvider).error;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return false; // keep the user's input on failure
    }
    setState(() {
      _brandName.clear();
      _modelCode.clear();
      _mrp.clear();
      _offerPrice.clear();
      _resetDropdowns();
      _description.clear();
      _descriptionTouched = false;
    });
    _syncDescription();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final submitting = ref.watch(wizardItemsProvider).submitting;
    final sizes = ref.watch(dropdownLabelsProvider('frame_size'));
    final categories = ref.watch(dropdownLabelsProvider('frame_category'));
    final genders = ref.watch(dropdownLabelsProvider('gender'));
    final materials = ref.watch(dropdownLabelsProvider('frame_material'));
    final shapes = ref.watch(dropdownLabelsProvider('frame_shape'));
    final colors = ref.watch(dropdownLabelsProvider('frame_color'));
    final warranties = ref.watch(dropdownLabelsProvider('warranty'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Frame', style: text.labelLarge),
        const SizedBox(height: 8),
        _dropdown('Category', categories, _category,
            (v) => setState(() => _category = v)),
        _field(TextFormField(
          controller: _brandName,
          decoration: const InputDecoration(labelText: 'Brand Name'),
          onChanged: (_) => _syncDescription(),
        )),
        _field(TextFormField(
          controller: _modelCode,
          decoration: const InputDecoration(labelText: 'Model Code'),
          onChanged: (_) => _syncDescription(),
        )),
        _dropdown('Gender', genders, _gender,
            (v) => setState(() => _gender = v)),
        _dropdown('Material', materials, _material,
            (v) => setState(() => _material = v)),
        _dropdown('Size', sizes, _size, (v) => setState(() => _size = v)),
        _dropdown('Shape', shapes, _shape, (v) => setState(() => _shape = v)),
        _dropdown('Color', colors, _color, (v) => setState(() => _color = v)),
        _dropdown('Warranty', warranties, _warranty,
            (v) => setState(() => _warranty = v)),
        _field(TextFormField(
          controller: _description,
          decoration: const InputDecoration(
            labelText: 'Description',
            helperText: 'Auto-fills as you fill the fields — edit freely',
          ),
          minLines: 2,
          maxLines: 4,
          onChanged: (_) => _descriptionTouched = true,
        )),
        _field(TextFormField(
          controller: _mrp,
          decoration: const InputDecoration(labelText: 'MRP (₹)'),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        )),
        _field(TextFormField(
          controller: _offerPrice,
          decoration: const InputDecoration(labelText: 'Offer Price (₹)'),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        )),
        if (widget.showAddButton) ...[
          const SizedBox(height: 8),
          FilledButton(
            onPressed: submitting ? null : addToOrder,
            child: const Text('Add to order'),
          ),
        ],
      ],
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  Widget _dropdown(String label, List<String> options, String value,
      ValueChanged<String> onChanged) {
    // Guarantee the current value is listed (managed options may not
    // include a legacy default).
    final items = options.contains(value) ? options : [value, ...options];
    return _field(DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      isExpanded: true,
      items: [
        for (final o in items)
          DropdownMenuItem(value: o, child: Text(o)),
      ],
      onChanged: (v) {
        onChanged(v!);
        _syncDescription();
      },
    ));
  }
}
