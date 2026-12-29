import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/shop_details_provider.dart';
import '../utils/format.dart';

/// Shop details — the shop's own singleton record (name, owner name,
/// phones, email, address, GST number), edited in place and saved
/// through the engine's [ShopDetailsRepository] contract. Stock M3
/// widgets only, bare design matching the add forms; the shell's
/// AppBar carries the 'Shop' title.
class ShopDetailsPage extends ConsumerStatefulWidget {
  const ShopDetailsPage({super.key});

  @override
  ConsumerState<ShopDetailsPage> createState() => _ShopDetailsPageState();
}

class _ShopDetailsPageState extends ConsumerState<ShopDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _ownerName = TextEditingController();
  final _phone1 = TextEditingController();
  final _phone2 = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _gst = TextEditingController();
  var _filled = false;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _ownerName.dispose();
    _phone1.dispose();
    _phone2.dispose();
    _email.dispose();
    _address.dispose();
    _gst.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  /// Fills the controllers once the singleton loads. Runs post-frame:
  /// writing controller text mid-build marks the EditableTexts dirty
  /// during the build phase (the OrderIdFields lesson).
  void _fillFrom(ShopDetails shop) {
    _name.text = shop.name;
    _ownerName.text = shop.ownerName;
    _phone1.text = shop.phone1;
    _phone2.text = shop.phone2 ?? '';
    _email.text = shop.email ?? '';
    _address.text = shop.address ?? '';
    _gst.text = shop.gstNumber;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final draft = ShopDetailsDraft(
      name: _name.text.trim(),
      ownerName: _ownerName.text.trim(),
      phone1: _phone1.text.trim(),
      phone2: _phone2.text.trim().isEmpty ? null : _phone2.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      address:
          _address.text.trim().isEmpty ? null : _address.text.trim(),
      gstNumber: _gst.text.trim(),
    );
    try {
      await ref.read(shopDetailsProvider.notifier).save(draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Shop details saved')),
        );
      }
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
    final async = ref.watch(shopDetailsProvider);
    if (!_filled && async.hasValue) {
      _filled = true;
      final shop = async.asData?.value;
      if (shop != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _fillFrom(shop);
        });
      }
    }
    return Scaffold(
      body: async.when(
        data: (_) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _field(TextFormField(
                controller: _name,
                decoration:
                    const InputDecoration(labelText: 'Shop Name'),
                validator: _required,
                textCapitalization: TextCapitalization.words,
              )),
              _field(TextFormField(
                controller: _ownerName,
                decoration:
                    const InputDecoration(labelText: 'Owner Name'),
                validator: _required,
                textCapitalization: TextCapitalization.words,
              )),
              _field(TextFormField(
                controller: _phone1,
                decoration:
                    const InputDecoration(labelText: 'Phone 1'),
                validator: _required,
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInputFormatters,
              )),
              _field(TextFormField(
                controller: _phone2,
                decoration: const InputDecoration(
                  labelText: 'Phone 2 (optional)',
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: phoneInputFormatters,
              )),
              _field(TextFormField(
                controller: _email,
                decoration: const InputDecoration(
                  labelText: 'Email (optional)',
                ),
                keyboardType: TextInputType.emailAddress,
              )),
              _field(TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Address (optional)',
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              )),
              _field(TextFormField(
                controller: _gst,
                decoration:
                    const InputDecoration(labelText: 'GST Number'),
                validator: _required,
                textCapitalization: TextCapitalization.characters,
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
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, size: 18),
                          SizedBox(width: 8),
                          Text('Save Details'),
                        ],
                      ),
              ),
            ],
          ),
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(
          child: Text('Failed to load shop details'),
        ),
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
}
