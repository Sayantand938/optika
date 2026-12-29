import 'package:app_material/providers/auth_provider.dart';
import 'package:app_material/repositories/in_memory_auth_repository.dart';
import 'package:app_material/repositories/in_memory_profile_repository.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/auth_gate.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Auth gate tests — the login page, clean credential errors,
/// owner vs staff destination filtering (staff lose the Dashboard),
/// and sign-out from Settings. The gate is enabled via
/// [authRequiredProvider] with in-memory auth/profile fakes, so the
/// data repositories stay in-memory.
void main() {
  setUpAll(loadInterFont);
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        authRequiredProvider.overrideWithValue(true),
        authRepositoryProvider.overrideWithValue(
          InMemoryAuthRepository(
            users: {
              'owner@optika.example':
                  (password: 'pw123456', userId: 'u-owner'),
              'staff@optika.example':
                  (password: 'pw123456', userId: 'u-staff'),
            },
          ),
        ),
        profileRepositoryProvider.overrideWithValue(
          InMemoryProfileRepository(
            seed: const [
              UserProfile(
                id: 'u-owner',
                email: 'owner@optika.example',
                role: AppRole.owner,
              ),
              UserProfile(
                id: 'u-staff',
                email: 'staff@optika.example',
                role: AppRole.staff,
              ),
            ],
          ),
        ),
      ],
    );
  });
  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          title: 'Optika',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(oledLightScheme()),
          darkTheme: buildAppTheme(oledDarkScheme()),
          home: const AuthGate(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      email,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      password,
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
  }

  Finder appBarTitle(String title) => find.descendant(
        of: find.byType(AppBar),
        matching: find.text(title),
      );

  testWidgets('signed out shows the login page; wrong password errors',
      (tester) async {
    await pump(tester);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await signIn(tester, 'owner@optika.example', 'wrong-password');
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('owner sign-in opens the shell with the Dashboard',
      (tester) async {
    await pump(tester);
    await signIn(tester, 'owner@optika.example', 'pw123456');

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });

  testWidgets('staff sign-in hides the Dashboard destination',
      (tester) async {
    await pump(tester);
    await signIn(tester, 'staff@optika.example', 'pw123456');

    expect(find.byType(AppShell), findsOneWidget);
    // The default destination (dashboard) is filtered out, so the
    // shell falls back to the first visible destination (orders).
    expect(appBarTitle('Orders'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);

    // The More sheet lists no Dashboard either.
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('sign out from Settings returns to the login page',
      (tester) async {
    await pump(tester);
    await signIn(tester, 'owner@optika.example', 'pw123456');
    expect(find.byType(AppShell), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // The Account section sits below the long dropdown manager —
    // scroll the lazy ListView to build it.
    await tester.scrollUntilVisible(find.text('Sign Out'), 200);
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);
    expect(
      find.text('owner@optika.example · owner'),
      findsOneWidget,
    );

    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });
}
