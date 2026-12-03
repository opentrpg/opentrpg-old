import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/features/desktop/ui/desktop_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'app_pump_fakes.dart';
import 'fake_realtime_hub.dart';
import 'fakes.dart';
import 'motion.dart';

Future<GoRouter> pumpRealApp(
  WidgetTester tester, {
  required String location,
  AppFakes? fakes,
  UserDto? user,
  FakeRealtimeHub? realtime,
  List<Override> overrides = const [],
  Size size = const Size(800, 2400),
  bool reducedMotion = true,
  bool settle = true,
  ThemeData? theme,
  bool desktop = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backends = fakes ?? AppFakes();
  late GoRouter router;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => FixedAuthController(AuthSignedIn(user ?? makeUser())),
        ),
        fakeServerConfigOverride(),
        fakeServerInfoOverride,
        routerInitialLocationProvider.overrideWithValue(location),
        ...backends.overrides,
        fakeRealtimeOverride(realtime),
        if (desktop) desktopUiProvider.overrideWithValue(true),
        ...overrides,
      ],
      child: Consumer(
        builder: (context, ref, _) {
          router = ref.watch(routerProvider);
          return MaterialApp.router(
            theme: theme ?? AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            supportedLocales: CoreLocalizations.supportedLocales,
            builder: (context, child) {
              final page = desktop ? DesktopGate(child: child ?? const SizedBox.shrink()) : child;
              return reducedMotion ? reducedMotionBuilder(context, page) : page!;
            },
          );
        },
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump();
  }
  return router;
}

String locationOf(GoRouter router) => router.state.uri.toString();

GoRouter buildTestRouter({required String location, required List<RouteBase> routes}) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: location,
    routes: [...routes, ...campaignShellRoutes(rootKey)],
  );
  addTearDown(router.dispose);
  return router;
}
