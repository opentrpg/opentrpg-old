import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/activity/activity_repository.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_core/features/desktop/ui/desktop_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_repository.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/shops_repository.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_core/features/session/data/rest_requests_repository.dart';
import 'package:opentrpg_core/features/session/data/stash_repository.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_controllers.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';

import 'catalog_fakes.dart';
import 'character_fakes.dart';
import 'content_pack_fakes.dart';
import 'fake_realtime_hub.dart';
import 'fakes.dart';
import 'item_fakes.dart';
import 'motion.dart';
import 'party_fakes.dart';
import 'session_fakes.dart';

/// In-memory backends of [pumpRealApp]; every one defaults to an empty fake.
class AppFakes {
  factory AppFakes({
    FakeCampaignsRepository? campaigns,
    FakeCharactersRepository? characters,
    FakeInventoryRepository? inventory,
    FakeShopsRepository? shops,
    FakeCampaignItemsRepository? campaignItems,
    FakeCatalogRepository? catalog,
    FakeSessionsRepository? sessions,
    FakePartyRepository? party,
    FakeStashRepository? stash,
    FakeMessagesRepository? messages,
    FakeRestRequestsRepository? restRequests,
    FakeCampaignContentPacksRepository? contentPacks,
  }) {
    final items = inventory ?? FakeInventoryRepository();
    return AppFakes._(
      campaigns: campaigns ?? FakeCampaignsRepository(campaigns: [makeCampaign()]),
      characters: characters ?? FakeCharactersRepository(),
      inventory: items,
      shops: shops ?? FakeShopsRepository(inventory: items),
      campaignItems: campaignItems ?? FakeCampaignItemsRepository(),
      catalog: catalog ?? FakeCatalogRepository(),
      sessions: sessions ?? FakeSessionsRepository(),
      party: party ?? FakePartyRepository(),
      stash: stash ?? FakeStashRepository(inventory: items),
      messages: messages ?? FakeMessagesRepository(),
      restRequests: restRequests ?? FakeRestRequestsRepository(),
      contentPacks: contentPacks ?? FakeCampaignContentPacksRepository(),
    );
  }

  AppFakes._({
    required this.campaigns,
    required this.characters,
    required this.inventory,
    required this.shops,
    required this.campaignItems,
    required this.catalog,
    required this.sessions,
    required this.party,
    required this.stash,
    required this.messages,
    required this.restRequests,
    required this.contentPacks,
  });

  final FakeCampaignsRepository campaigns;
  final FakeCharactersRepository characters;
  final FakeInventoryRepository inventory;
  final FakeShopsRepository shops;
  final FakeCampaignItemsRepository campaignItems;
  final FakeCatalogRepository catalog;
  final FakeSessionsRepository sessions;
  final FakePartyRepository party;
  final FakeStashRepository stash;
  final FakeMessagesRepository messages;
  final FakeRestRequestsRepository restRequests;
  final FakeCampaignContentPacksRepository contentPacks;

  /// The rolls and abilities logged for the DMs ("Tiradas" of the table).
  final FakeActivityRepository activity = FakeActivityRepository();

  List<Override> get overrides => [
    campaignsRepositoryProvider.overrideWithValue(campaigns),
    ...fakeCharactersOverrides(characters),
    inventoryRepositoryProvider.overrideWithValue(inventory),
    shopsRepositoryProvider.overrideWithValue(shops),
    campaignItemsRepositoryProvider.overrideWithValue(campaignItems),
    catalogRepositoryProvider.overrideWithValue(catalog),
    sessionsOverride(sessions),
    sessionsClockProvider.overrideWithValue(() => sessionsTestNow),
    partyRepositoryProvider.overrideWithValue(party),
    stashRepositoryProvider.overrideWithValue(stash),
    messagesRepositoryProvider.overrideWithValue(messages),
    restRequestsRepositoryProvider.overrideWithValue(restRequests),
    campaignContentPacksRepositoryProvider.overrideWithValue(contentPacks),
    activityRepositoryProvider.overrideWithValue(activity),
    fakeSystemsOverride(),
    dnd5eSystemsOverride(),
  ];
}

/// Pumps the whole app with the real router (`routerProvider`, with its auth
/// and campaign-role redirects) starting at [location], signed in as [user]
/// (`u1` by default) against a configured server and the in-memory [fakes].
/// The realtime hub is [realtime] (a fresh [FakeRealtimeHub] by default).
/// Motion is reduced ([reducedMotionBuilder]) unless [reducedMotion] is false.
/// The theme is [AppTheme.light] unless [theme] says otherwise.
/// With [desktop], the interface of a computer ([DesktopShell]): its tabs
/// have their own routers, so the router returned is only the app's.
/// Returns the router so tests can check `routeInformationProvider.value`.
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

/// Current location of [router].
String locationOf(GoRouter router) => router.state.uri.toString();

/// A router for the tests that mount only some screens: [routes] plus the real
/// campaign routes (`/campaigns/:id` and its General / DM / player shell), so
/// `/campaigns/c1` opens the "General" view of the campaign.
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

/// Opens a section of the "General" view of a campaign from its card.
/// Scrolls the "Perfil" list until [finder] is visible (its tiles are built
/// lazily, so the lower ones do not exist until they are scrolled into view).
Future<void> revealProfileItem(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.descendant(
      of: find.byKey(const Key('profile-list')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openGeneralSection(WidgetTester tester, String section) async {
  final card = find.byKey(Key('general-$section'));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

/// Opens a sub-tab of "Detalle" ([tabKey], e.g. `tab-skills`): taps the main
/// tab `tab-detail` of the character page (or `player-subview-detail` in the
/// player's session) and then the sub-tab, scrolling the bar if needed.
Future<void> openDetailTab(WidgetTester tester, String tabKey) async {
  final main = find.byKey(const Key('tab-detail'));
  await tester.tap(
    main.evaluate().isNotEmpty ? main : find.byKey(const Key('player-subview-detail')),
  );
  await tester.pumpAndSettle();
  final tab = find.byKey(Key(tabKey));
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

/// The activity of the table in memory: what the sheets log, listed newest
/// first.
class FakeActivityRepository implements ActivityRepository {
  final entries = <ActivityEntry>[];

  @override
  Future<void> log(
    String campaignId, {
    String? characterId,
    required ActivityKind kind,
    required String title,
    String? detail,
  }) async => entries.insert(
    0,
    ActivityEntry(
      id: 'a${entries.length}',
      kind: kind,
      title: title,
      detail: detail,
      characterId: characterId,
    ),
  );

  @override
  Future<List<ActivityEntry>> list(String campaignId) async => List.of(entries);
}
