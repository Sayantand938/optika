import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

/// WhatsApp-active indicator for the preview phone rows — icon only
/// (user request: no text label), brand green, with a tooltip.
const whatsAppActiveIcon = Tooltip(
  message: 'WhatsApp',
  child: FaIcon(FontAwesomeIcons.whatsapp, size: 20, color: whatsappGreen),
);

/// Shared kebab-menu actions for the preview screens (customer and
/// consultant): the stock PopupMenuButton builder, action dispatch,
/// delete confirmation, and WhatsApp / phone-call launches. Plain
/// functions plus one private label widget keep both preview pages
/// small and behaviorally identical.

/// Builds the preview AppBar kebab menu (stock PopupMenuButton).
/// [showContactActions] false hides the WhatsApp/Call items (products
/// have no phone numbers); [whatsAppEnabled] greys out the WhatsApp
/// item when neither phone is marked WhatsApp-active. Delete sits
/// last so the destructive action is visually separated.
PopupMenuButton<String> buildPreviewKebabMenu({
  required void Function(String action) onSelected,
  bool showContactActions = true,
  bool whatsAppEnabled = false,
}) {
  return PopupMenuButton<String>(
    tooltip: 'More actions',
    icon: const Icon(Icons.more_vert),
    onSelected: onSelected,
    itemBuilder: (context) => [
      const PopupMenuItem(
        value: 'edit',
        child: _MenuLabel(
          icon: Icon(Icons.edit_outlined, size: 20),
          label: 'Edit',
        ),
      ),
      if (showContactActions) ...[
        PopupMenuItem(
          value: 'whatsapp',
          enabled: whatsAppEnabled,
          child: Opacity(
            opacity: whatsAppEnabled ? 1.0 : 0.38,
            child: const _MenuLabel(
              icon: FaIcon(FontAwesomeIcons.whatsapp, size: 20),
              label: 'WhatsApp',
            ),
          ),
        ),
        const PopupMenuItem(
          value: 'call',
          child: _MenuLabel(
            icon: Icon(Icons.call_outlined, size: 20),
            label: 'Call',
          ),
        ),
      ],
      const PopupMenuItem(
        value: 'delete',
        child: _MenuLabel(
          icon: Icon(Icons.delete_outline, size: 20),
          label: 'Delete',
        ),
      ),
    ],
  );
}

/// Dispatches a kebab-menu selection. [onEdit] opens the edit form,
/// [onDelete] runs the confirm-and-delete flow; WhatsApp and Call
/// launch externally.
Future<void> handlePreviewMenuAction(
  BuildContext context,
  String action, {
  required Future<void> Function() onEdit,
  required Future<void> Function() onDelete,
  String? whatsappPhone,
  String? callPhone,
}) async {
  switch (action) {
    case 'edit':
      await onEdit();
    case 'whatsapp':
      final phone = whatsappPhone;
      if (phone != null) {
        await launchWhatsApp(context, phone);
      }
    case 'call':
      final phone = callPhone;
      if (phone != null) {
        await launchCall(context, phone);
      }
    case 'delete':
      await onDelete();
  }
}

/// Confirm dialog + delete + pop + snack, shared by both previews.
/// Captures the messenger and navigator up front so the snack
/// survives popping the preview route. [remove] performs the delete.
Future<void> deleteWithConfirmation(
  BuildContext context, {
  required String displayName,
  required String entityLabel,
  required Future<void> Function() remove,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete?'),
      content: Text('Delete $displayName? This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await remove();
  } catch (_) {
    messenger.showSnackBar(
      SnackBar(content: Text('Could not delete $entityLabel')),
    );
    return;
  }
  navigator.pop();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('${_capitalize(entityLabel)} deleted')),
    );
}

/// Opens a WhatsApp chat with [phone] (digits only) via wa.me.
/// Entries are 10-digit Indian mobiles, so prepend the 91 country
/// code when the number is exactly 10 digits — wa.me requires it.
Future<void> launchWhatsApp(BuildContext context, String phone) async {
  var digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 10) digits = '91$digits';
  await _launchExternal(
    context,
    Uri.parse('https://wa.me/$digits'),
    'WhatsApp',
  );
}

/// Places a phone call to [phone] via the tel: scheme.
Future<void> launchCall(BuildContext context, String phone) async {
  await _launchExternal(
    context,
    Uri(scheme: 'tel', path: phone),
    'Phone',
  );
}

/// Injectable external launcher. Widget tests stub this to avoid the
/// real platform channel, which is slow (multi-second) and unavailable
/// under flutter test — lingering real-time futures also make the test
/// process look hung. Production uses url_launcher with a timeout so a
/// stuck platform call cannot block the UI flow.
Future<bool> Function(Uri uri) externalLauncher = (uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication).timeout(
      const Duration(seconds: 5),
      onTimeout: () => false,
    );

Future<void> _launchExternal(
  BuildContext context,
  Uri uri,
  String target,
) async {
  var launched = false;
  try {
    launched = await externalLauncher(uri);
  } catch (_) {
    // MissingPluginException on unsupported targets.
  }
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Could not open $target')));
  }
}

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Icon + label row used inside the kebab menu items.
class _MenuLabel extends StatelessWidget {
  const _MenuLabel({required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 12),
        Text(label),
      ],
    );
  }
}
