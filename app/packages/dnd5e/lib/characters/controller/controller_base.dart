import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../dnd5e_characters_repository.dart';

mixin CharacterControllerBase on Notifier<void> {
  String get id;

  Dnd5eCharactersRepository get repository => ref.read(dnd5eCharactersRepositoryProvider);

  CharacterController get core => ref.read(characterControllerProvider(id).notifier);
}
