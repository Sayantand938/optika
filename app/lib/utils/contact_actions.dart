import 'package:engine/engine.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/kebab_menu.dart';

/// Contact actions for the person preview screens (docs/features/
/// whatsapp_contact.md): "Send text on WhatsApp" for flagged numbers and
/// "Call on phone" for the primary number, injected into the preview
/// kebab menu.

/// The four phone fields every person model carries, as a record so the
/// helpers below take one argument.
typedef ContactPhones = ({
  String phone1,
  String? phone2,
  bool phone1HasWhatsapp,
  bool phone2HasWhatsapp,
});

extension CustomerContactX on Customer {
  ContactPhones get contactPhones => (
        phone1: phone1,
        phone2: phone2,
        phone1HasWhatsapp: phone1HasWhatsapp,
        phone2HasWhatsapp: phone2HasWhatsapp,
      );
}

extension ConsultantContactX on Consultant {
  ContactPhones get contactPhones => (
        phone1: phone1,
        phone2: phone2,
        phone1HasWhatsapp: phone1HasWhatsapp,
        phone2HasWhatsapp: phone2HasWhatsapp,
      );
}

/// The number a WhatsApp action targets: phone1 when flagged, otherwise
/// phone2 when flagged and present. Null when nothing is flagged.
String? whatsappTarget(ContactPhones c) {
  if (c.phone1HasWhatsapp) return c.phone1;
  final phone2 = c.phone2;
  if (c.phone2HasWhatsapp && phone2 != null && phone2.trim().isNotEmpty) {
    return phone2;
  }
  return null;
}

/// Digits-only number for wa.me links (strips +, spaces, dashes).
String whatsappDigits(String phone) => phone.replaceAll(RegExp(r'\D'), '');

/// wa.me link with the digits-only number — opens WhatsApp with an
/// optional prefilled text.
Uri whatsappUri(String phone, {String? text}) {
  final base = 'https://wa.me/${whatsappDigits(phone)}';
  if (text == null || text.isEmpty) return Uri.parse(base);
  return Uri.parse('$base?text=${Uri.encodeComponent(text)}');
}

/// tel: link for the system dialer — whitespace and dashes stripped so
/// the URI stays valid (keeps a leading + for the country code).
Uri callUri(String phone) =>
    Uri.parse('tel:${phone.replaceAll(RegExp(r'[\s-]'), '')}');

/// Kebab entries for a person preview: WhatsApp (only when a number is
/// flagged) and Call. Labels carry the target number so the action is
/// unambiguous when a person has two numbers.
List<PopupMenuEntry<String>> contactMenuItems(ContactPhones c) {
  final items = <PopupMenuEntry<String>>[];
  final target = whatsappTarget(c);
  if (target != null) {
    items.add(
      KebabMenu.menuItem(
        'whatsapp',
        FaIcon(FontAwesomeIcons.whatsapp, size: 16, color: AppColors.green400),
        'WhatsApp $target',
      ),
    );
  }
  items.add(
    KebabMenu.menuItem(
      'call',
      Icon(Icons.call_outlined, size: 16, color: AppColors.neutral200),
      'Call ${c.phone1}',
    ),
  );
  return items;
}

/// Handles a kebab selection produced by [contactMenuItems].
Future<void> handleContactSelection(String value, ContactPhones c) async {
  if (value == 'whatsapp') {
    final target = whatsappTarget(c);
    if (target != null) {
      await launchUrl(whatsappUri(target), webOnlyWindowName: '_blank');
    }
  } else if (value == 'call') {
    await launchUrl(callUri(c.phone1), webOnlyWindowName: '_blank');
  }
}
