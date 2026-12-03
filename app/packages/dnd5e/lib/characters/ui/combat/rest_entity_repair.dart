import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'hit_dice_picker.dart';

CharacterEntity? hitDiceRepairTarget(CharacterDetail character) {
  for (final e in character.entities) {
    if (!e.isForm && e.repairs.shortRestHitDice && e.status != EntityStatus.lost) return e;
  }
  return null;
}

Map<String, Object>? entityHitDicePayload(CharacterEntity? entity, Map<String, int> spent) {
  final dice = {
    for (final e in spent.entries)
      if (e.value > 0) e.key: e.value,
  };
  if (entity == null || dice.isEmpty) return null;
  return {'entityId': entity.id, 'dice': dice};
}

class RestEntityRepair extends StatelessWidget {
  const RestEntityRepair({
    super.key,
    required this.character,
    required this.entity,
    required this.spent,
    required this.reserved,
    required this.onChanged,
  });

  final CharacterDetail character;
  final CharacterEntity entity;
  final Map<String, int> spent;
  final Map<String, int> reserved;
  final void Function(String classIndex, int count) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    key: const Key('rest-entity-repair'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 12),
      Text(
        context.l5e.restRequestEntityRepair(entity.name),
        style: Theme.of(context).textTheme.titleSmall,
      ),
      HitDicePicker(
        character: character,
        spent: spent,
        reserved: reserved,
        keyPrefix: 'entity-hit-dice',
        onChanged: onChanged,
      ),
    ],
  );
}
