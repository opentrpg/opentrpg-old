import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_repository.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/features/desktop/ui/desktop_shell.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/shops_repository.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_core/features/session/data/rest_requests_repository.dart';
import 'package:opentrpg_core/features/session/data/stash_repository.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_controllers.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../helpers/app_pump.dart';
import '../../helpers/fake_realtime_hub.dart';
import '../../helpers/fakes.dart';
import '../../helpers/motion.dart';
import '../../helpers/session_fakes.dart';
import 'stress_characters.dart';
import 'stress_system.dart';

const stressGameSystem = GameSystem(
  id: 'stress',
  name: 'Stress',
  isDefault: true,
  items: SystemItems(
    categories: [SystemItemOption(key: 'gear', label: 'Gear')],
  ),
);

Future<GoRouter> pumpStressApp(
  WidgetTester tester, {
  required String location,
  required AppFakes fakes,
  required StressCharactersRepository characters,
  bool desktop = false,
  Size size = const Size(800, 2400),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late GoRouter router;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        fakeServerConfigOverride(),
        fakeServerInfoOverride,
        routerInitialLocationProvider.overrideWithValue(location),
        campaignsRepositoryProvider.overrideWithValue(fakes.campaigns),
        charactersRepositoryProvider.overrideWithValue(characters),
        inventoryRepositoryProvider.overrideWithValue(fakes.inventory),
        shopsRepositoryProvider.overrideWithValue(fakes.shops),
        campaignItemsRepositoryProvider.overrideWithValue(fakes.campaignItems),
        sessionsOverride(fakes.sessions),
        sessionsClockProvider.overrideWithValue(() => sessionsTestNow),
        stashRepositoryProvider.overrideWithValue(fakes.stash),
        messagesRepositoryProvider.overrideWithValue(fakes.messages),
        restRequestsRepositoryProvider.overrideWithValue(fakes.restRequests),
        campaignContentPacksRepositoryProvider.overrideWithValue(fakes.contentPacks),
        activityRepositoryProvider.overrideWithValue(fakes.activity),
        fakeSystemsOverride(const [stressGameSystem]),
        gameSystemsProvider.overrideWithValue(const [StressSystem()]),
        fakeRealtimeOverride(),
        if (desktop) desktopUiProvider.overrideWithValue(true),
        ...overrides,
      ],
      child: Consumer(
        builder: (context, ref, _) {
          router = ref.watch(routerProvider);
          return MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: coreLocalizationsDelegates,
            supportedLocales: CoreLocalizations.supportedLocales,
            builder: (context, child) {
              final page = desktop ? DesktopGate(child: child ?? const SizedBox.shrink()) : child;
              return reducedMotionBuilder(context, page);
            },
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
