import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_client.dart';

import 'repository/combat_api.dart';
import 'repository/level_up_api.dart';
import 'repository/repository_base.dart';
import 'repository/sheet_api.dart';

class Dnd5eCharactersRepository extends Dnd5eRepositoryBase
    with CharacterSheetApi, CharacterCombatApi, CharacterLevelUpApi {
  Dnd5eCharactersRepository(super.client);
}

final dnd5eCharactersRepositoryProvider = Provider<Dnd5eCharactersRepository>(
  (ref) => Dnd5eCharactersRepository(ref.watch(apiClientProvider)),
);
