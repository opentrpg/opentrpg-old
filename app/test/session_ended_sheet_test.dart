import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/session_end.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/auth/ui/session_ended_gate.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import 'helpers/fakes.dart';

class _SignInAgainController extends FixedAuthController {
  _SignInAgainController() : super(AuthSignedIn(makeUser()));

  final List<String?> signInAgainCalls = [];

  @override
  Future<void> signInAgain({String? location}) async => signInAgainCalls.add(location);
}

Future<(ProviderContainer, _SignInAgainController)> _pump(WidgetTester tester) async {
  final controller = _SignInAgainController();
  final navigatorKey = GlobalKey<NavigatorState>();
  final container = ProviderContainer(
    overrides: [authControllerProvider.overrideWith(() => controller)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        theme: AppTheme.dark(),
        localizationsDelegates: coreLocalizationsDelegates,
        supportedLocales: CoreLocalizations.supportedLocales,
        builder: (context, child) => SessionEndedGate(
          navigatorKey: navigatorKey,
          location: () => '/campaigns/c1/player',
          child: child!,
        ),
        home: const Scaffold(body: Text('Character sheet')),
      ),
    ),
  );
  return (container, controller);
}

void main() {
  testWidgets('a session end shows the sheet once over the current screen', (tester) async {
    final (container, _) = await _pump(tester);
    expect(find.byKey(const Key('session-ended-sheet')), findsNothing);

    container.read(sessionEndProvider.notifier).end(makeUser());
    await tester.pumpAndSettle();
    container.read(sessionEndProvider.notifier).remind();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('session-ended-sheet')), findsOneWidget);
    expect(find.text('Your session ended'), findsOneWidget);
    expect(find.text('Sign in again to keep playing. What you see is not lost.'), findsOneWidget);
    expect(find.text('Character sheet'), findsOneWidget);
    expect(find.text('An unexpected error occurred'), findsNothing);
  });

  testWidgets('View offline closes it and it can be opened again', (tester) async {
    final (container, controller) = await _pump(tester);
    container.read(sessionEndProvider.notifier).end(makeUser());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('session-ended-view-offline')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session-ended-sheet')), findsNothing);
    expect(find.text('Character sheet'), findsOneWidget);
    expect(controller.signInAgainCalls, isEmpty);

    container.read(sessionEndProvider.notifier).remind();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('session-ended-sheet')), findsOneWidget);
  });

  testWidgets('Sign in again goes to sign in remembering where the user was', (tester) async {
    final (container, controller) = await _pump(tester);
    container.read(sessionEndProvider.notifier).end(makeUser());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('session-ended-sign-in')));
    await tester.pumpAndSettle();

    expect(controller.signInAgainCalls, ['/campaigns/c1/player']);
    expect(find.byKey(const Key('session-ended-sheet')), findsNothing);
  });
}
