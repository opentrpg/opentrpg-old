import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dnd5e_characters_controller.dart';
import '../../models.dart';

Dnd5eCharacterController combatController(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);
