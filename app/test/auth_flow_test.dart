import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/router/app_router.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeTokenStorage storage,
  required FakeAuthRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(repository),
        fakeServerInfoOverride,
        fakeServerConfigOverride(),
        fakeCampaignsOverride,
      ],
      child: const OpenTrpgApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fillAndSubmit(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-email')), 'user@example.com');
  await tester.enterText(find.byKey(const Key('login-password')), 'change-me-123');
  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sin sesión guardada muestra el login', (tester) async {
    final storage = FakeTokenStorage();
    await _pumpApp(
      tester,
      storage: storage,
      repository: FakeAuthRepository(storage: storage),
    );

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);
  });

  testWidgets('login correcto pasa a signedIn y muestra el inicio', (tester) async {
    final storage = FakeTokenStorage();
    final repository = FakeAuthRepository(storage: storage, loginUser: makeUser());
    await _pumpApp(tester, storage: storage, repository: repository);

    await _fillAndSubmit(tester);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-greeting')), findsOneWidget);
    expect(find.text('Usuario Demo'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(storage.refresh, isNotNull);
  });

  testWidgets('credenciales inválidas muestran el error y siguen en el login', (tester) async {
    final storage = FakeTokenStorage();
    final repository = FakeAuthRepository(storage: storage, loginError: dioError(401));
    await _pumpApp(tester, storage: storage, repository: repository);

    await _fillAndSubmit(tester);

    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('fallo de red muestra el mensaje de conexión', (tester) async {
    final storage = FakeTokenStorage();
    final repository = FakeAuthRepository(storage: storage, loginError: dioError(null));
    await _pumpApp(tester, storage: storage, repository: repository);

    await _fillAndSubmit(tester);

    expect(find.text('Could not connect to the server. Check your connection.'), findsOneWidget);
  });

  testWidgets('valida el formulario antes de llamar al servidor', (tester) async {
    final storage = FakeTokenStorage();
    final repository = FakeAuthRepository(storage: storage, loginUser: makeUser());
    await _pumpApp(tester, storage: storage, repository: repository);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(storage.refresh, isNull);
  });

  testWidgets('restaura la sesión con el refresh token guardado', (tester) async {
    final storage = FakeTokenStorage()..refresh = 'refresh-1';
    final repository = FakeAuthRepository(storage: storage, meUser: makeUser());
    await _pumpApp(tester, storage: storage, repository: repository);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Usuario Demo'), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve al login', (tester) async {
    final storage = FakeTokenStorage()..refresh = 'refresh-1';
    final repository = FakeAuthRepository(storage: storage, meUser: makeUser());
    await _pumpApp(tester, storage: storage, repository: repository);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    await revealProfileItem(tester, find.byKey(const Key('home-logout')));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(repository.logoutCalls, 1);
    expect(storage.refresh, isNull);
  });

  testWidgets('olvidé mi contraseña muestra la confirmación', (tester) async {
    final storage = FakeTokenStorage();
    final repository = FakeAuthRepository(storage: storage);
    await _pumpApp(tester, storage: storage, repository: repository);

    await tester.tap(find.text('Forgot your password?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('forgot-email')), 'nobody@example.com');
    await tester.tap(find.text('Send link'));
    await tester.pumpAndSettle();

    expect(find.textContaining('If the email exists, you will receive a link'), findsOneWidget);
    expect(repository.forgotRequests, ['nobody@example.com']);
  });

  group('authRedirect', () {
    final admin = AuthSignedIn(makeUser(role: UserRole.admin));
    final user = AuthSignedIn(makeUser());

    test('unknown solo permite el splash', () {
      expect(authRedirect(const AuthUnknown(), '/'), AppRoutes.splash);
      expect(authRedirect(const AuthUnknown(), AppRoutes.splash), isNull);
    });

    test('signedOut solo permite login y recuperación', () {
      expect(authRedirect(const AuthSignedOut(), '/'), AppRoutes.login);
      expect(authRedirect(const AuthSignedOut(), AppRoutes.adminUsers), AppRoutes.login);
      expect(authRedirect(const AuthSignedOut(), AppRoutes.login), isNull);
      expect(authRedirect(const AuthSignedOut(), AppRoutes.forgotPassword), isNull);
    });

    test('signedIn bloquea el login y /admin a un User', () {
      expect(authRedirect(user, AppRoutes.login), AppRoutes.home);
      expect(authRedirect(user, AppRoutes.splash), AppRoutes.home);
      expect(authRedirect(user, AppRoutes.adminUsers), AppRoutes.home);
      expect(authRedirect(user, '/'), isNull);
      expect(authRedirect(admin, AppRoutes.adminUsers), isNull);
    });
  });
}
