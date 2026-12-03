import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

const characterApprovalNotice =
    'Los cambios de un personaje activo se envían al DM para su aprobación.';

FakeCatalogRepository buildCharactersCatalog() => FakeCatalogRepository(
  classList: [
    ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10),
    ClassSummary(index: 'wizard', name: 'Wizard', hitDie: 6, isSpellcaster: true),
  ],
  classDetails: {
    'wizard': ClassDetail(
      index: 'wizard',
      name: 'Wizard',
      hitDie: 6,
      isSpellcaster: true,
      savingThrows: const ['int', 'wis'],
      levels: const [
        ClassLevel(level: 1, spellSlots: [2, 0, 0, 0, 0, 0, 0, 0, 0]),
      ],
    ),
    'fighter': ClassDetail(
      index: 'fighter',
      name: 'Fighter',
      hitDie: 10,
      savingThrows: const ['str', 'con'],
      levels: const [
        ClassLevel(
          level: 1,
          features: [
            Feature(index: 'second-wind', name: 'Second Wind', level: 1, description: ['Heal.']),
          ],
        ),
        ClassLevel(
          level: 5,
          features: [Feature(index: 'extra-attack', name: 'Extra Attack', level: 5)],
        ),
      ],
    ),
  },
  raceList: [RaceSummary(index: 'human', name: 'Human')],
  raceDetails: {
    'human': RaceDetail(
      index: 'human',
      name: 'Human',
      traits: const [
        Trait(index: 'versatile', name: 'Versatile', description: ['Adaptable.']),
      ],
    ),
  },
  spellList: [
    makeSpell(index: 'fire-bolt', name: 'Fire Bolt', level: 0),
    makeSpell(index: 'magic-missile', name: 'Magic Missile', level: 1),
    makeSpell(index: 'fireball', name: 'Fireball', level: 3),
  ],
  spellDetails: {
    'fire-bolt': const SpellDetail(index: 'fire-bolt', name: 'Fire Bolt', level: 0),
    'magic-missile': const SpellDetail(index: 'magic-missile', name: 'Magic Missile', level: 1),
  },
);

Future<void> pumpCharactersApp(
  WidgetTester tester, {
  required FakeCharactersRepository characters,
  required String location,
  CampaignRole role = CampaignRole.player,
  FakeCatalogRepository? catalog,
}) async {
  await pumpRealApp(
    tester,
    location: location,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
      characters: characters,
      catalog: catalog ?? buildCharactersCatalog(),
    ),
  );
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class StatusAdapter implements HttpClientAdapter {
  int status = 200;
  Object? body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
