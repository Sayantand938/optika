import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../theme/app_theme.dart';
import '../utils/contact_actions.dart';
import '../utils/format.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/avatar.dart';
import '../widgets/consultant_order_timeline.dart';
import '../widgets/detail_grid.dart';
import '../widgets/detail_row.dart';
import '../widgets/kebab_menu.dart';
import '../widgets/ring_decor.dart';
import '../widgets/role_badge.dart';

/// Consultant detail preview — port of
/// web/src/components/ConsultantPreviewPage.tsx. Gradient card with the
/// RingDecor lens pattern behind the content; the header carries the
/// Avatar (lg), the name and the RoleBadge, and the detail grid lists
/// gender, ₹-formatted fees, phones, email and address. Edit/delete
/// actions live in the kebab menu, as in React.
class ConsultantPreviewPage extends ConsumerWidget {
  final String id;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const ConsultantPreviewPage({
    super.key,
    required this.id,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(consultantsProvider);
    final consultant = ref.watch(consultantByIdProvider(id));
    if (listAsync.isLoading && !listAsync.hasValue) {
      return Container(
        color: AppColors.navy950,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (consultant == null) {
      return Container(
        color: AppColors.navy950,
        padding: context.pagePadding,
        alignment: Alignment.topLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Consultant not found.',
              style: TextStyle(fontSize: 16, color: AppColors.neutral400),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Back to Consultants',
              variant: AppButtonVariant.secondary,
              dense: true,
              onTap: onBack,
            ),
          ],
        ),
      );
    }
    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IconButtonTheme(
              data: IconButtonThemeData(
                style: IconButton.styleFrom(
                  foregroundColor: AppColors.neutral200,
                  hoverColor: AppColors.navy800,
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back to Consultants',
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  KebabMenu(
                    onEdit: onEdit,
                    extraItems: contactMenuItems(consultant.contactPhones),
                    onExtraSelected: (value) =>
                        handleContactSelection(value, consultant.contactPhones),
                    onDelete: () async {
                      final notifier = ref.read(consultantsProvider.notifier);
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await notifier.remove(consultant.id);
                        onBack();
                      } on NotFoundException catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildCard(context, consultant),
            const SizedBox(height: 24),
            Text('Order history', style: AppText.h3),
            const SizedBox(height: 12),
            ConsultantOrderTimeline(consultantId: consultant.id),
          ],
        ),
      ),
    );
  }

  /// Gradient card (radius 12 + shadow) with the RingDecor painted
  /// behind the content: Avatar lg + name + RoleBadge header, then the
  /// detail grid. Padding is p-4 on phones, md:p-6 on wider screens.
  Widget _buildCard(BuildContext context, Consultant consultant) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppDecorations.cardGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Stack(
        children: [
          // Rings paint first; the content below sits above them.
          const Positioned.fill(child: RingDecor()),
          Padding(
            padding: EdgeInsets.all(context.isExpanded ? 24 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Avatar(
                      firstName: consultant.firstName,
                      lastName: consultant.lastName,
                      size: AvatarSize.lg,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${consultant.salutation} ${consultant.firstName} ${consultant.lastName}',
                            style: AppText.h2.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          RoleBadge(role: consultant.role),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                DetailGrid(
                  rows: [
                    DetailRow(
                      label: 'Gender',
                      value: consultant.gender,
                    ),
                    DetailRow(
                      label: 'Fees',
                      value: formatInr(consultant.fees),
                    ),
                    DetailRow(label: 'Phone 1', value: consultant.phone1),
                    DetailRow(label: 'Phone 2', value: consultant.phone2),
                    DetailRow(label: 'Email', value: consultant.email),
                    DetailRow(
                      label: 'Address',
                      value: consultant.address,
                      fullWidth: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
