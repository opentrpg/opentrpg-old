import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_repository.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/home.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_controllers.dart';
import 'package:opentrpg_core/features/sessions/ui/session_form_page.dart';
import 'package:opentrpg_core/features/sessions/ui/session_page.dart';
import 'package:opentrpg_core/features/sessions/ui/summary_editor_page.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import 'helpers/content_pack_fakes.dart';
import 'helpers/app_pump.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/motion.dart';
import 'helpers/party_fakes.dart';
import 'helpers/session_fakes.dart';

Future<GoRouter> pumpSessionsApp(
  WidgetTester tester, {
  required String location,
  CampaignRole role = CampaignRole.player,
  FakeSessionsRepository? sessions,
  FakeCampaignsRepository? campaigns,
  FakeAuthRepository? authRepository,
}) async {
  final router = buildTestRouter(
    location: location,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomePage()),
      GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage()),
      GoRoute(
        path: AppRoutes.campaignSessionNew,
        builder: (_, state) => SessionFormPage(campaignId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.campaignSession,
        builder: (_, state) => SessionPage(
          campaignId: state.pathParameters['id']!,
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.campaignSessionEdit,
        builder: (_, state) => SessionFormPage(
          campaignId: state.pathParameters['id']!,
          sessionId: state.pathParameters['sessionId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.campaignSessionSummary,
        builder: (_, state) => SummaryEditorPage(
          campaignId: state.pathParameters['id']!,
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
    ],
  );
  tester.view.physicalSize = const Size(1400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final user = makeUser();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        messagesRepositoryProvider.overrideWithValue(FakeMessagesRepository()),
        fakeRealtimeOverride(),
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(user))),
        authRepositoryProvider.overrideWithValue(
          authRepository ?? FakeAuthRepository(storage: FakeTokenStorage(), meUser: user),
        ),
        campaignsRepositoryProvider.overrideWithValue(
          campaigns ?? FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
        ),
        sessionsOverride(sessions ?? FakeSessionsRepository(isDm: role.isAtLeastDm)),
        sessionsClockProvider.overrideWithValue(() => sessionsTestNow),
        fakeServerConfigOverride(),
        fakeServerInfoOverride,
        campaignContentPacksRepositoryProvider.overrideWithValue(
          FakeCampaignContentPacksRepository(),
        ),
      ],
      child: MaterialApp.router(
        localizationsDelegates: coreLocalizationsDelegates,
        routerConfig: router,
        builder: reducedMotionBuilder,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> tapSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> expandJournal(WidgetTester tester, String id) =>
    tapSettle(tester, find.byKey(Key('journal-toggle-$id')));

Future<void> jumpJournal(WidgetTester tester, String number) async {
  await tapSettle(tester, find.byKey(const Key('journal-jump')));
  await tester.enterText(find.byKey(const Key('journal-jump-number')), number);
  await tapSettle(tester, find.byKey(const Key('journal-jump-go')));
}

final upcomingSession = makeSession(
  id: 's3',
  number: 3,
  title: 'The Mage Tower',
  startsAt: DateTime.utc(2026, 10, 10, 18),
  location: 'Marta House',
  myRsvp: RsvpStatus.yes,
  counts: const RsvpCounts(yes: 2, no: 1, maybe: 0, pending: 1),
);

final pastSession = makeSession(
  id: 's2',
  number: 2,
  title: 'Crossroads',
  startsAt: DateTime.utc(2026, 9, 20, 18),
  status: SessionStatus.done,
  summary: 'The heroes **crossed** the bridge.',
  counts: const RsvpCounts(yes: 3, no: 1),
);

final oldestSession = makeSession(
  id: 's1',
  number: 1,
  title: 'The Tavern',
  startsAt: DateTime.utc(2026, 9, 6, 18),
  status: SessionStatus.done,
  summary: 'They met at the tavern.',
);

class RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  Object? body = <String, dynamic>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> sessionJson() => {
  'id': 's1',
  'number': 1,
  'campaignId': 'c1',
  'campaignName': 'La Mina Perdida',
  'title': 'T',
  'startsAt': '2026-10-10T18:00:00+00:00',
  'startsAtLocal': '2026-10-10T20:00:00+02:00',
  'timeZoneId': 'Europe/Madrid',
  'status': 'Scheduled',
  'rsvps': [],
  'counts': {'yes': 0, 'no': 0, 'maybe': 0, 'pending': 1},
};
