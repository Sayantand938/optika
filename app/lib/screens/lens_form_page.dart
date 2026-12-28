import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/person_form_fields.dart';
import '../forms/product_form_controller.dart';
import '../providers/async_value_x.dart';
import '../providers/lenses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_form_field.dart';
import '../widgets/derived_description_field.dart';
import '../widgets/form_actions.dart';
import '../widgets/form_grid.dart';
import '../widgets/not_found_view.dart';
import '../widgets/required_hint.dart';

/// Lens add/edit form — port of web/src/components/LensFormPage.tsx.
/// The Description field is derived live from the chosen properties
/// (lens index padded to 2 decimals, matching the engine's derived
/// format); save goes through the engine's LensRepository contract,
/// which validates the draft (Rule 6) and surfaces ValidationException
/// as a SnackBar.
class LensFormPage extends ConsumerStatefulWidget {
  final String? editId;
  final VoidCallback onDone;

  const LensFormPage({super.key, this.editId, required this.onDone});

  @override
  ConsumerState<LensFormPage> createState() => _LensFormPageState();
}

class _LensFormPageState extends ConsumerState<LensFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _c = ProductFormController();
  var _lensType = LensType.singleVision;
  var _lensMaterial = LensMaterial.blueCut;
  var _lensCoating = LensCoating.blue;

  Lens? get _existing {
    final id = widget.editId;
    if (id == null) return null;
    for (final l in ref.read(lensesProvider).dataOrEmpty) {
      if (l.id == id) return l;
    }
    return null;
  }

  String? _loadedForId;

  /// Loads the edit target into the form controllers once per record.
  /// Called from build (not initState) so an edit form opened while the
  /// list is still loading fills correctly once the data arrives.
  void _loadExisting(Lens existing) {
    _c.brandName.text = existing.brandName;
    _c.modelCode.text = existing.modelCode;
    _c.lensIndex.text = ProductFormController.formatNumber(
      existing.lensIndex,
    );
    _c.mrp.text = ProductFormController.formatNumber(existing.mrp);
    _c.offerPrice.text = ProductFormController.formatNumber(
      existing.offerPrice,
    );
    _lensType = existing.lensType;
    _lensMaterial = existing.lensMaterial;
    _lensCoating = existing.lensCoating;
    _loadedForId = existing.id;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Derived description — auto-fills live as properties are chosen,
  /// joined with middots, empty parts filtered out (as in React).
  /// The lens index is padded to 2 decimals when parseable.
  String get _description {
    final raw = _c.lensIndex.text.trim();
    final parsed = double.tryParse(raw);
    final index = raw.isEmpty
        ? ''
        : (parsed == null ? raw : parsed.toStringAsFixed(2));
    return [
      _c.brandName.text.trim(),
      _c.modelCode.text.trim(),
      _lensType.label,
      _lensMaterial.label,
      _lensCoating.label,
      index,
    ].where((s) => s.isNotEmpty).join(' · ');
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = LensDraft(
      brandName: _c.brandName.text.trim(),
      modelCode: _c.modelCode.text.trim(),
      lensType: _lensType,
      lensMaterial: _lensMaterial,
      lensCoating: _lensCoating,
      lensIndex: double.parse(_c.lensIndex.text.trim()),
      mrp: double.parse(_c.mrp.text.trim()),
      offerPrice: double.parse(_c.offerPrice.text.trim()),
    );
    final notifier = ref.read(lensesProvider.notifier);
    final existing = _existing;
    // Not-found guard: an edit id that resolves to nothing must never
    // fall through to add() (React shows "Lens not found." instead).
    if (widget.editId != null && existing == null) return;
    try {
      if (existing != null) {
        await notifier.replace(existing.id, draft);
      } else {
        await notifier.add(draft);
      }
    } on ValidationException catch (e) {
      _showError(e.message);
      return;
    } on NotFoundException catch (e) {
      _showError(e.message);
      return;
    }
    if (!context.mounted) return;
    widget.onDone();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.editId != null) {
      final listAsync = ref.watch(lensesProvider);
      if (listAsync.isLoading && !listAsync.hasValue) {
        return Container(
          color: AppColors.navy950,
          child: const Center(child: CircularProgressIndicator()),
        );
      }
      final existing = _existing;
      if (existing == null) {
        return NotFoundView(
          message: 'Lens not found.',
          onBack: widget.onDone,
        );
      }
      if (_loadedForId != existing.id) _loadExisting(existing);
    }
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final existing = _existing;
    const numberKeyboard = TextInputType.numberWithOptions(decimal: true);
    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing != null ? 'Edit Lens' : 'Add Lens',
                  style: AppText.h2,
                ),
                const SizedBox(height: 4),
                const RequiredHint(),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormGrid(
                        fields: [
                          inputField(
                            'Brand Name',
                            _c.brandName,
                            hint: 'Essilor',
                            required: true,
                            validator: requiredValidator,
                          ),
                          inputField(
                            'Model Code',
                            _c.modelCode,
                            hint: 'ES-2000',
                            required: true,
                            validator: requiredValidator,
                          ),
                          selectField(
                            'Lens Type',
                            _lensType.label,
                            [for (final v in LensType.values) v.label],
                            (v) => setState(
                              () => _lensType = LensType.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Lens Material',
                            _lensMaterial.label,
                            [for (final v in LensMaterial.values) v.label],
                            (v) => setState(
                              () => _lensMaterial = LensMaterial.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Lens Coating',
                            _lensCoating.label,
                            [for (final v in LensCoating.values) v.label],
                            (v) => setState(
                              () => _lensCoating = LensCoating.fromLabel(v),
                            ),
                          ),
                          inputField(
                            'Lens Index',
                            _c.lensIndex,
                            hint: '1.67',
                            required: true,
                            keyboardType: numberKeyboard,
                            validator: ProductFormController.numberValidator,
                          ),
                          inputField(
                            'MRP',
                            _c.mrp,
                            hint: '4500',
                            required: true,
                            keyboardType: numberKeyboard,
                            validator: ProductFormController.numberValidator,
                          ),
                          inputField(
                            'Offer Price',
                            _c.offerPrice,
                            hint: '3600',
                            required: true,
                            keyboardType: numberKeyboard,
                            validator: ProductFormController.numberValidator,
                          ),
                          (
                            child: DerivedDescriptionField(text: _description),
                            fullWidth: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormActions(
                        saveLabel: existing != null
                            ? 'Save Changes'
                            : 'Save Lens',
                        onSave: _save,
                        onCancel: widget.onDone,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
