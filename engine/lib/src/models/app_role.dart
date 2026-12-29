import '../errors.dart';

/// The two app roles (owner decision): the [owner] sees every
/// destination including the Dashboard; [staff] are blocked from the
/// Dashboard destination but share the same shop data. Roles live on
/// the profile row (public.profiles) and are assigned by the owner —
/// never self-service.
enum AppRole {
  owner('owner'),
  staff('staff');

  final String label;

  const AppRole(this.label);

  static AppRole fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid app role: $label'),
      );
}
