import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../screens/login_page.dart';
import 'app_shell.dart';

/// The auth gate — the root home widget. Config-free runs (tests,
/// design-time) go straight to the shell; configured runs show the
/// login page until a session exists. Signing out anywhere flips
/// back here automatically through the session stream.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(authRequiredProvider)) return const AppShell();
    final auth = ref.watch(authStateProvider);
    return auth.when(
      data: (session) =>
          session == null ? const LoginPage() : const AppShell(),
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (e, st) => const LoginPage(),
    );
  }
}
