import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/add_button.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/async_gate.dart';
import 'appointment_table.dart';

/// Appointments list page — same shape as [CustomersPage]: search bar
/// + Add button, then the table (cards on phones). Search matches the
/// resolved customer / consultant names, time slot, status, and date
/// text, case-insensitive. Names resolve through the person providers
/// because appointments reference people by id only.
class AppointmentsPage extends ConsumerStatefulWidget {
  final VoidCallback onAdd;
  final ValueChanged<String> onPreview;

  const AppointmentsPage({
    super.key,
    required this.onAdd,
    required this.onPreview,
  });

  @override
  ConsumerState<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends ConsumerState<AppointmentsPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appointmentsAsync = ref.watch(appointmentsProvider);
    return AsyncGate<List<Appointment>>(
      value: appointmentsAsync,
      errorLabel: 'Failed to load appointments',
      builder: _buildContent,
    );
  }

  Widget _buildContent(List<Appointment> appointments) {
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;

    String customerName(String id) {
      for (final c in customers) {
        if (c.id == id) return '${c.salutation} ${c.firstName} ${c.lastName}';
      }
      return '—';
    }

    String consultantName(String id) {
      for (final c in consultants) {
        if (c.id == id) return '${c.salutation} ${c.firstName} ${c.lastName}';
      }
      return '—';
    }

    final rows = [
      for (final a in appointments)
        (
          appointment: a,
          customerName: customerName(a.customerId),
          consultantName: consultantName(a.consultantId),
        ),
    ];

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? rows
        : rows.where((r) {
            final a = r.appointment;
            return r.customerName.toLowerCase().contains(q) ||
                r.consultantName.toLowerCase().contains(q) ||
                a.timeSlot.toLowerCase().contains(q) ||
                a.status.label.toLowerCase().contains(q) ||
                formatDate(a.date).toLowerCase().contains(q);
          }).toList();

    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Appointments', style: AppText.h2),
          const SizedBox(height: 4),
          Text(
            '${filtered.length} of ${rows.length} appointments',
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: _search,
                    hintText: 'Search by customer, consultant, slot...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: AddButton(
                    onTap: widget.onAdd,
                    tooltip: 'Add appointment',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AppointmentTable(
              rows: filtered,
              onRowClick: widget.onPreview,
            ),
          ),
        ],
      ),
    );
  }
}
