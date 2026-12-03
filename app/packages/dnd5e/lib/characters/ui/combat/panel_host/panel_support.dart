import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dnd5e_characters_controller.dart';
import '../../../models.dart';
import '../combat_support.dart';

Dnd5eCharacterController panelController(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

Future<bool> restoreClassResource(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CharacterResource resource, {
  int amount = 1,
  String? success,
}) async {
  final n = amount > resource.used ? resource.used : amount;
  if (n <= 0) return false;
  return runCombat(
    context,
    () => panelController(ref, character).restoreResource(resource.id, amount: n),
    success: success,
  );
}
