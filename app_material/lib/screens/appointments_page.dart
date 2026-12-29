import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/status_pill.dart';
import 'appointment_form_page.dart';
import 'appointment_preview_page.dart';

/// Appointments list — search bar + count line + cards, FAB opens
/// the add form, item tap opens the preview. Soonest date first.
/// Search matches customer name, consultant name, date text and
/// status. Cards follow the owner-requested reference design: a date
/// badge (day over month) on the left, customer name over a
/// stethoscope + consultant line, and a semantic StatusPill on the
/// right.
class AppointmentsPage extends ConsumerStatefulWidget {
  const AppointmentsPage({super.key});

  @override
  ConsumerState<AppointmentsPage> createState() =>
      _AppointmentsPageState();
}

class _AppointmentsPageState extends ConsumerState<AppointmentsPage> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _customerName(Customer? c) => c == null
      ? 'Unknown customer'
      : '${c.salutation} ${c.firstName} ${c.lastName}';

  static String _consultantName(Consultant? c) => c == null
      ? 'Unknown consultant'
      : '${c.salutation} ${c.firstName} ${c.lastName}';

  @override
  Widget build(BuildContext context) {
    final appointmentsAsync = ref.watch(appointmentsProvider);
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;

    String customerName(String id) {
      for (final c in customers) {
        if (c.id == id) return _customerName(c);
      }
      return 'Unknown customer';
    }

    String consultantName(String id) {
      for (final c in consultants) {
        if (c.id == id) return _consultantName(c);
      }
      return 'Unknown consultant';
    }

    return Scaffold(
      body: appointmentsAsync.when(
        data: (appointments) =>
            _buildList(appointments, customerName, consultantName),
        error: (e, st) => Center(
          child: Text(
            'Failed to load appointments',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add appointment',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AppointmentFormPage(),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(fabCornerRadius),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(
    List<Appointment> appointments,
    String Function(String) customerName,
    String Function(String) consultantName,
  ) {
    final q = _query.trim().toLowerCase();
    final filtered = [
      for (final a in appointments)
        if (q.isEmpty ||
            customerName(a.customerId).toLowerCase().contains(q) ||
            consultantName(a.consultantId).toLowerCase().contains(q) ||
            formatDate(a.date).toLowerCase().contains(q) ||
            a.status.label.toLowerCase().contains(q))
          a,
    ]..sort((a, b) => a.date.compareTo(b.date));

    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                controller: _search,
                hintText: 'Search appointments',
                leading: const Icon(Icons.search),
                shape: const WidgetStatePropertyAll<OutlinedBorder?>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(surfaceCornerRadius),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filtered.length} of ${appointments.length} appointments',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No appointments found',
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) =>
                          _appointmentCard(
                            filtered[i],
                            customerName,
                            consultantName,
                          ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(
    Appointment a,
    String Function(String) customerName,
    String Function(String) consultantName,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AppointmentPreviewPage(appointmentId: a.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _dateBadge(a.date),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName(a.customerId),
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        FaIcon(
                          FontAwesomeIcons.stethoscope,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            consultantName(a.consultantId),
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(label: formatCapitalized(a.status.label)),
            ],
          ),
        ),
      ),
    );
  }

  /// Date badge — rounded square with the day number over the month
  /// abbreviation (owner-requested reference design).
  Widget _dateBadge(DateTime d) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${d.day}',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            months[d.month - 1],
            style: text.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
