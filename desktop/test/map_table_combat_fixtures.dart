import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/lore/data/lore_repository.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/content_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';
import '../../app/test/helpers/party_fakes.dart';

class RecordingProjector implements ProjectorOutput {
  final List<TableScene> scenes = [];

  @override
  Stream<void> get closed => const Stream.empty();

  @override
  Future<void> open() async {}

  @override
  Future<void> show(TableScene scene) async => scenes.add(scene);

  @override
  Future<void> refresh(TableScene scene) async {}

  @override
  Future<void> reframe(Rect view) async {}

  @override
  Future<void> pause(bool paused) async {}

  @override
  Future<void> close() async {}
}

Future<void> pumpCombatTable(
  WidgetTester tester, {
  required FakeEncounterRepository encounter,
  RecordingProjector? output,
  Size size = const Size(1600, 900),
  bool desktop = false,
  FakePartyRepository? party,
  FakeLibraryRepository? library,
  AppFakes? fakes,
  SharedPreferences? prefs,
}) async {
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/maps/m1',
    size: size,
    desktop: desktop,
    fakes: fakes ?? (party == null ? null : AppFakes(party: party)),
    overrides: [
      fakeImageLoaderOverride(),
      mapsRepositoryProvider.overrideWithValue(
        FakeMapsRepository(
          isDm: true,
          maps: [
            makeMap(pins: [makePin(x: 0.5, y: 0.5)]),
          ],
        ),
      ),
      loreRepositoryProvider.overrideWithValue(FakeLoreRepository(isDm: true)),
      encounterRepositoryProvider.overrideWithValue(encounter),
      libraryRepositoryProvider.overrideWithValue(library ?? FakeLibraryRepository()),
      libraryStorageProvider.overrideWithValue(FakeLibraryStorage()),
      if (output != null) projectorOutputProvider.overrideWithValue(output),
      if (prefs != null) localPreferencesProvider.overrideWithValue(prefs),
    ],
  );
}

FakeEncounterRepository fightRepository() => FakeEncounterRepository(
  activeId: 'jefe',
  combatants: [
    makeCreatureCombatant(id: 'jefe', name: 'Jefe goblin', initiative: 17, hitPointsMax: 21),
    makeCharacterCombatant(id: 'mirela', name: 'Mirela', initiative: 15),
  ],
);
