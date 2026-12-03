import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'class_panel_renderer_fixtures.dart' show fighterJson;
import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

Future<void> resinPumpFighter(
  WidgetTester tester, {
  Size size = const Size(400, 860),
  double scale = 1,
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({'character.ch1.mainView': 'combat'});
  final prefs = await SharedPreferences.getInstance();
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    size: size,
    theme: theme,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            combat: {
              ...makeCombatJson(),
              'panels': [fighterJson(level: 3)],
            },
          ),
        ],
      ),
    ),
    overrides: [localPreferencesProvider.overrideWithValue(prefs)],
  );
}
