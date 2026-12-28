import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/person_form_fields.dart';
import '../forms/product_form_controller.dart';
import '../providers/async_value_x.dart';
import '../providers/frames_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_form_field.dart';
import '../widgets/derived_description_field.dart';
import '../widgets/form_actions.dart';
import '../widgets/form_grid.dart';
import '../widgets/not_found_view.dart';
import '../widgets/required_hint.dart';

/// Frame add/edit form — port of web/src/components/FrameFormPage.tsx.
/// The Description field is derived live from the chosen properties
/// (never stored); save goes through the engine's FrameRepository
/// contract, which validates the draft (Rule 6) and surfaces
/// ValidationException as a SnackBar.
class FrameFormPage extends ConsumerStatefulWidget {
  final String? editId;
  final VoidCallback onDone;

  const FrameFormPage({super.key, this.editId, required this.onDone});

  @override
  ConsumerState<FrameFormPage> createState() => _FrameFormPageState();
}

class _FrameFormPageState extends ConsumerState<FrameFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _c = ProductFormController();
  var _frameCategory = FrameCategory.frame;
  var _gender = Gender.male;
  var _frameMaterial = FrameMaterial.plastic;
  var _frameShape = FrameShape.square;
  var _frameColor = FrameColor.red;
  var _warranty = WarrantyPeriod.threeMonths;

  Frame? get _existing {
    final id = widget.editId;
    if (id == null) return null;
    for (final f in ref.read(framesProvider).dataOrEmpty) {
      if (f.id == id) return f;
    }
    return null;
  }

  String? _loadedForId;

  /// Loads the edit target into the form controllers once per record.
  /// Called from build (not initState) so an edit form opened while the
  /// list is still loading fills correctly once the data arrives.
  void _loadExisting(Frame existing) {
    _c.brandName.text = existing.brandName;
    _c.modelCode.text = existing.modelCode;
    _c.size.text = existing.size;
    _c.mrp.text = ProductFormController.formatNumber(existing.mrp);
    _c.offerPrice.text = ProductFormController.formatNumber(
      existing.offerPrice,
    );
    _frameCategory = existing.frameCategory;
    _gender = existing.gender;
    _frameMaterial = existing.frameMaterial;
    _frameShape = existing.frameShape;
    _frameColor = existing.frameColor;
    _warranty = existing.warranty;
    _loadedForId = existing.id;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Derived description — auto-fills live as properties are chosen,
  /// joined with middots, empty parts filtered out (as in React).
  String get _description => [
    _c.brandName.text.trim(),
    _c.modelCode.text.trim(),
    _c.size.text.trim(),
    _frameCategory.label,
    _gender.label,
    _frameMaterial.label,
    _frameShape.label,
    _frameColor.label,
    _warranty.label,
  ].where((s) => s.isNotEmpty).join(' · ');

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = FrameDraft(
      brandName: _c.brandName.text.trim(),
      modelCode: _c.modelCode.text.trim(),
      size: _c.size.text.trim(),
      frameCategory: _frameCategory,
      gender: _gender,
      frameMaterial: _frameMaterial,
      frameShape: _frameShape,
      frameColor: _frameColor,
      warranty: _warranty,
      mrp: double.parse(_c.mrp.text.trim()),
      offerPrice: double.parse(_c.offerPrice.text.trim()),
    );
    final notifier = ref.read(framesProvider.notifier);
    final existing = _existing;
    // Not-found guard: an edit id that resolves to nothing must never
    // fall through to add() (React shows "Frame not found." instead).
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
      final listAsync = ref.watch(framesProvider);
      if (listAsync.isLoading && !listAsync.hasValue) {
        return Container(
          color: AppColors.navy950,
          child: const Center(child: CircularProgressIndicator()),
        );
      }
      final existing = _existing;
      if (existing == null) {
        return NotFoundView(
          message: 'Frame not found.',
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
                  existing != null ? 'Edit Frame' : 'Add Frame',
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
                            hint: 'Titan',
                            required: true,
                            validator: requiredValidator,
                          ),
                          inputField(
                            'Model Code',
                            _c.modelCode,
                            hint: 'TT-1024',
                            required: true,
                            validator: requiredValidator,
                          ),
                          inputField(
                            'Size',
                            _c.size,
                            hint: '52-18-145',
                            required: true,
                            validator: requiredValidator,
                          ),
                          selectField(
                            'Frame Category',
                            _frameCategory.label,
                            [for (final v in FrameCategory.values) v.label],
                            (v) => setState(
                              () => _frameCategory = FrameCategory.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Gender',
                            _gender.label,
                            [for (final v in Gender.values) v.label],
                            (v) => setState(
                              () => _gender = Gender.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Frame Material',
                            _frameMaterial.label,
                            [for (final v in FrameMaterial.values) v.label],
                            (v) => setState(
                              () => _frameMaterial = FrameMaterial.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Frame Shape',
                            _frameShape.label,
                            [for (final v in FrameShape.values) v.label],
                            (v) => setState(
                              () => _frameShape = FrameShape.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Frame Color',
                            _frameColor.label,
                            [for (final v in FrameColor.values) v.label],
                            (v) => setState(
                              () => _frameColor = FrameColor.fromLabel(v),
                            ),
                          ),
                          selectField(
                            'Warranty',
                            _warranty.label,
                            [for (final v in WarrantyPeriod.values) v.label],
                            (v) => setState(
                              () => _warranty = WarrantyPeriod.fromLabel(v),
                            ),
                          ),
                          inputField(
                            'MRP',
                            _c.mrp,
                            hint: '2500',
                            required: true,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: ProductFormController.numberValidator,
                          ),
                          inputField(
                            'Offer Price',
                            _c.offerPrice,
                            hint: '1999',
                            required: true,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: ProductFormController.numberValidator,
                          ),
                          (child: DerivedDescriptionField(text: _description), fullWidth: true),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormActions(
                        saveLabel: existing != null
                            ? 'Save Changes'
                            : 'Save Frame',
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
