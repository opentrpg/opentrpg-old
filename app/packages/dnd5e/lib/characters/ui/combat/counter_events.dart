import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_errors.dart';

String counterNames(List<CharacterCounter> counters) => counters.map((c) => c.name).join(', ');

Future<bool> addCounterEvent(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CounterEvent on,
  int amount,
) {
  final names = counterNames(character.combat.listeningTo(on));
  return runCombat(
    context,
    () => combatController(ref, character).addCounterEvent(on, amount),
    success: context.l5e.counterAdded(names),
  );
}

class CounterDealtButton extends StatelessWidget {
  const CounterDealtButton({
    super.key,
    required this.index,
    required this.amount,
    required this.names,
    required this.onAdd,
  });

  final int index;
  final int amount;
  final String names;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: FilledButton.tonalIcon(
      key: Key('attack-$index-counter-add'),
      style: tonalButtonStyle(context),
      onPressed: onAdd,
      icon: const Icon(Icons.add),
      label: Text(context.l5e.counterAddDealt(amount, names)),
    ),
  );
}

class CounterPreventedField extends ConsumerStatefulWidget {
  const CounterPreventedField({super.key, required this.character});

  final CharacterDetail character;

  @override
  ConsumerState<CounterPreventedField> createState() => _CounterPreventedFieldState();
}

class _CounterPreventedFieldState extends ConsumerState<CounterPreventedField> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l = context.l5e;
    final value = int.tryParse(_amount.text.trim());
    if (value == null || value < 1 || value > CharacterCounter.maxValue) {
      showCombatMessage(context, l.vitalsAmountInvalid);
      return;
    }

    final done = await addCounterEvent(
      context,
      ref,
      widget.character,
      CounterEvent.damagePrevented,
      value,
    );
    if (done && mounted) _amount.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: TextField(
              key: const Key('hp-prevented'),
              controller: _amount,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l.counterPreventedLabel,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            key: const Key('hp-prevented-add'),
            style: tonalButtonStyle(context),
            onPressed: _add,
            child: Text(l.counterPreventedAdd),
          ),
        ],
      ),
    );
  }
}
