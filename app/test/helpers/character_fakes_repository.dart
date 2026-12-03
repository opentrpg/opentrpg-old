import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';

import 'character_fakes_base.dart';
import 'character_fakes_cast.dart';
import 'character_fakes_choices.dart';
import 'character_fakes_combat.dart';
import 'character_fakes_companions.dart';
import 'character_fakes_counters.dart';
import 'character_fakes_damage.dart';
import 'character_fakes_preparation.dart';
import 'character_fakes_requests.dart';
import 'character_fakes_rests.dart';
import 'character_fakes_sheet.dart';

List<Override> fakeCharactersOverrides(FakeCharactersRepository repo) => [
  charactersRepositoryProvider.overrideWithValue(repo),
  dnd5eCharactersRepositoryProvider.overrideWithValue(repo),
];

class FakeCharactersRepository extends FakeCharactersBase
    with
        FakeCharacterSheetOps,
        FakeChoicePlanOps,
        FakeDamageEnhancementOps,
        FakeCompanionOps,
        FakeCombatTrackingOps,
        FakeCounterOps,
        FakeRestLevelUpOps,
        FakeSpellPreparationOps,
        FakeSpellCastOps,
        FakeChangeRequestOps {
  FakeCharactersRepository({super.characters, super.requests, super.currentUserId, super.isDm});
}
