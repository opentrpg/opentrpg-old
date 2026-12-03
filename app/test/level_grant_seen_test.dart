import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_dnd5e/characters/data/level_up_controller.dart';
import 'package:opentrpg_dnd5e/session/level_grants.dart';

import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'level_up_fixtures.dart';
import 'level_up_plans_fixtures.dart';

void main() {
  group('level grant seen', () {
    Future<FakeCharactersRepository> open({String me = 'u1', int? pending = 3}) async {
      final characters = FakeCharactersRepository(
        characters: [levelUpCharacterJson(pendingLevelUpTo: pending)],
      );
      characters.levelUpPlans[''] = archetypeLevelUpPlan();
      final container = ProviderContainer(
        overrides: [
          ...fakeCharactersOverrides(characters),
          authControllerProvider.overrideWith(
            () => FixedAuthController(AuthSignedIn(makeUser(id: me))),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(levelUpControllerProvider('ch1'), (_, _) {});
      await pumpEventQueue();
      return characters;
    }

    test('opening the wizard tells the server the player saw the granted level', () async {
      expect((await open()).levelGrantsSeen, ['ch1']);
    });

    test('the DM opening the wizard or a level without a grant sends nothing', () async {
      expect((await open(me: 'dm1')).levelGrantsSeen, isEmpty);
      expect((await open(pending: null)).levelGrantsSeen, isEmpty);
    });

    test('a failed acknowledgement is dropped silently', () async {
      final characters = _RefusingSeen(characters: [levelUpCharacterJson()]);
      characters.levelUpPlans[''] = archetypeLevelUpPlan();
      final container = ProviderContainer(
        overrides: [
          ...fakeCharactersOverrides(characters),
          authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        ],
      );
      addTearDown(container.dispose);
      container.listen(levelUpControllerProvider('ch1'), (_, _) {});
      await pumpEventQueue();
      expect(container.read(levelUpControllerProvider('ch1')).character, isNotNull);
    });
  });

  group('LevelGrant', () {
    test('parses the delivery state of a granted level', () {
      final grant = LevelGrant.fromJson({
        'id': 'g1',
        'characterId': 'ch1',
        'characterName': 'Tordek',
        'level': 4,
        'grantedAt': '2026-12-04T11:03:00Z',
        'seenAt': '2026-12-04T11:03:20Z',
        'completedAt': null,
      });

      expect((grant.level, grant.characterName), (4, 'Tordek'));
      expect(grant.grantedAt, DateTime.utc(2026, 12, 4, 11, 3));
      expect(grant.seenAt, DateTime.utc(2026, 12, 4, 11, 3, 20));
      expect(grant.completedAt, isNull);
    });
  });
}

class _RefusingSeen extends FakeCharactersRepository {
  _RefusingSeen({super.characters});

  @override
  Future<void> markLevelGrantSeen(String id) async => throw dioError(503);
}
