import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import 'controller/activity_log.dart';
import 'controller/controller_base.dart';
import 'controller/resource_actions.dart';
import 'controller/sheet_actions.dart';
import 'controller/spell_actions.dart';
import 'models.dart';

export 'controller/spell_info.dart';

final dnd5eCharacterProvider = Provider.autoDispose.family<AsyncValue<Dnd5eCharacter>, String>(
  (ref, id) => ref.watch(characterControllerProvider(id)).whenData(Dnd5eCharacter.fromDetail),
);

class Dnd5eCharacterController extends Notifier<void>
    with
        CharacterControllerBase,
        CharacterActivityLog,
        SheetActions,
        ResourceActions,
        SpellActions {
  Dnd5eCharacterController(this.id);

  @override
  final String id;

  @override
  void build() {}
}

final dnd5eCharacterControllerProvider =
    NotifierProvider.family<Dnd5eCharacterController, void, String>(Dnd5eCharacterController.new);
