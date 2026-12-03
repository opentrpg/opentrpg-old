import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'combat/combat_support.dart' show CombatCard;

class RestRollCard extends StatelessWidget {
  const RestRollCard({
    super.key,
    required this.resource,
    required this.controllerFor,
    required this.isInvalid,
    required this.onTyped,
    required this.onRolled,
  });

  final CharacterResource resource;
  final TextEditingController Function(int index) controllerFor;
  final bool Function(int index) isInvalid;
  final void Function(int index, String text) onTyped;
  final void Function(int index, int total) onRolled;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final r = resource;
    final roll = r.rollOnRest!;
    return CombatCard(
      key: Key('rest-roll-${r.id}'),
      title: r.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.restRollsInstruction(roll.count, roll.dice),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          for (var i = 0; i < roll.count; i++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                key: Key('rest-roll-${r.id}-$i'),
                controller: controllerFor(i),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.restRollsFieldLabel(i + 1, roll.sides),
                  border: const OutlineInputBorder(),
                  isDense: true,
                  errorText: isInvalid(i) ? l.restRollsFieldError(roll.sides) : null,
                  suffixIcon: RollInputButton(
                    key: Key('rest-roll-${r.id}-$i-dice'),
                    expression: '1d${roll.sides}',
                    label: l.restRollsDiceLabel(r.name, i + 1),
                    onRolled: (total, _) => onRolled(i, total),
                  ),
                ),
                onChanged: (text) => onTyped(i, text),
              ),
            ),
        ],
      ),
    );
  }
}
