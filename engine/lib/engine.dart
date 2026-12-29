/// Optika engine — pure Dart business logic and domain contracts.
///
/// Flutter-free per AGENTS.md Rule 1: no Flutter imports, no UI types.
/// Persistence-agnostic: repositories are abstract interfaces implemented
/// outside this package (Supabase in the server, in-memory in tests).
library;

export 'src/errors.dart';
export 'src/models/app_role.dart';
export 'src/models/appointment.dart';
export 'src/models/auth_session.dart';
export 'src/models/common.dart';
export 'src/models/dropdown.dart';
export 'src/models/customer.dart';
export 'src/models/consultant.dart';
export 'src/models/frame_snapshot.dart';
export 'src/models/lens.dart';
export 'src/models/lens_snapshot.dart';
export 'src/models/order.dart';
export 'src/models/order_billing.dart';
export 'src/models/order_item.dart';
export 'src/models/prescription.dart';
export 'src/models/shop_details.dart';
export 'src/models/user_profile.dart';
export 'src/pdf/order_pdf.dart';
export 'src/pdf/order_pdf_data.dart';
export 'src/pdf/order_pdf_format.dart';
export 'src/repositories/appointment_repository.dart';
export 'src/repositories/auth_repository.dart';
export 'src/repositories/customer_repository.dart';
export 'src/repositories/consultant_repository.dart';
export 'src/repositories/dropdown_option_repository.dart';
export 'src/repositories/lens_repository.dart';
export 'src/repositories/order_repository.dart';
export 'src/repositories/profile_repository.dart';
export 'src/repositories/shop_details_repository.dart';
