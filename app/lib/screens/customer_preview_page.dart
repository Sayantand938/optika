import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/customers_provider.dart';
import '../theme/app_theme.dart';
import '../utils/contact_actions.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/avatar.dart';
import '../widgets/detail_grid.dart';
import '../widgets/detail_row.dart';
import '../widgets/kebab_menu.dart';
import '../widgets/pill.dart';
import '../widgets/ring_decor.dart';

/// Customer detail preview — port of web/src/components/CustomerPreviewPage.tsx.
/// Gradient card with the [RingDecor] lens pattern behind an Avatar lg +
/// name + age-group pill header, then the detail grid (Gender, Phone 1/2,
/// Email, Address). Kebab menu: edit opens the form, delete removes and
/// goes back.
class CustomerPreviewPage extends ConsumerWidget {
  final String id;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const CustomerPreviewPage({
    super.key,
    required this.id,
    required this.onBack,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(customersProvider);
    final customer = ref.watch(customerByIdProvider(id));
    if (listAsync.isLoading && !listAsync.hasValue) {
      return Container(
        color: AppColors.navy950,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (customer == null) {
      return Container(
        color: AppColors.navy950,
        padding: context.pagePadding,
        alignment: Alignment.topLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer not found.',
              style: TextStyle(fontSize: 16, color: AppColors.neutral400),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Back to Customers',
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
            Row(
              children: [
                IconButtonTheme(
                  data: IconButtonThemeData(
                    style: IconButton.styleFrom(
                      foregroundColor: AppColors.neutral200,
                      hoverColor: AppColors.navy800,
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back to Customers',
                    onPressed: onBack,
                  ),
                ),
                const Spacer(),
                KebabMenu(
                  onEdit: onEdit,
                  extraItems: contactMenuItems(customer.contactPhones),
                  onExtraSelected: (value) =>
                      handleContactSelection(value, customer.contactPhones),
                  onDelete: () async {
                    final notifier = ref.read(customersProvider.notifier);
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await notifier.remove(customer.id);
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
            const SizedBox(height: 24),
            Container(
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
                              firstName: customer.firstName,
                              lastName: customer.lastName,
                              size: AvatarSize.lg,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${customer.salutation} '
                                    '${customer.firstName} '
                                    '${customer.lastName}',
                                    style: AppText.h2,
                                  ),
                                  const SizedBox(height: 6),
                                  Pill(label: customer.ageGroup),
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
                              value: customer.gender,
                            ),
                            DetailRow(
                              label: 'Phone 1',
                              value: customer.phone1,
                            ),
                            DetailRow(
                              label: 'Phone 2',
                              value: customer.phone2,
                            ),
                            DetailRow(
                              label: 'Email',
                              value: customer.email,
                            ),
                            DetailRow(
                              label: 'Address',
                              value: customer.address,
                              fullWidth: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
