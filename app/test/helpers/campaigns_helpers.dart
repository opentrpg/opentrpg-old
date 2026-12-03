import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaigns_page.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import 'app_pump.dart';
import 'character_fakes.dart';
import 'fakes.dart';

final campaignsDirectory = [
  const UserSummary(id: 'u7', displayName: 'Carla', email: 'carla@example.com'),
  const UserSummary(id: 'u8', displayName: 'Diego', email: 'diego@example.com'),
  const UserSummary(id: 'p2', displayName: 'Beto', email: 'p2@example.com'),
];

Widget campaignsProviderScope(
  FakeCampaignsRepository repository,
  Widget child, {
  List<GameSystem>? systems,
}) => ProviderScope(
  overrides: [
    authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
    campaignsRepositoryProvider.overrideWithValue(repository),
    ...fakeCharactersOverrides(FakeCharactersRepository()),
    fakeSystemsOverride(systems),
  ],
  child: child,
);

Future<void> pumpCampaignList(
  WidgetTester tester,
  FakeCampaignsRepository repository, {
  List<GameSystem>? systems,
}) async {
  await tester.pumpWidget(
    campaignsProviderScope(repository, const MaterialApp(home: CampaignsPage()), systems: systems),
  );
  await tester.pumpAndSettle();
}

Future<GoRouter> pumpCampaignDetail(
  WidgetTester tester,
  FakeCampaignsRepository repository, {
  String section = 'settings',
}) async {
  final router = await pumpRealApp(
    tester,
    location: '/campaigns/c1',
    fakes: AppFakes(campaigns: repository),
  );
  await openGeneralSection(tester, section);
  return router;
}
