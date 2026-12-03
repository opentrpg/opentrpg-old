import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

Future<FakeCharactersRepository> resinPump(
  WidgetTester tester, {
  Size size = const Size(400, 860),
  double scale = 1,
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({'character.ch1.mainView': 'combat'});
  final prefs = await SharedPreferences.getInstance();
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final characters = FakeCharactersRepository(
    characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
  );
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    size: size,
    theme: theme,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
    ),
    overrides: [localPreferencesProvider.overrideWithValue(prefs)],
  );
  return characters;
}

Future<void> resinLoadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

bool resinFullyShown(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true),
  );
  return !paragraph.didExceedMaxLines &&
      paragraph.size.width + 0.5 >= paragraph.getMaxIntrinsicWidth(double.infinity);
}
