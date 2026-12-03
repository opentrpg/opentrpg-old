import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'attack_mode_switch.dart';
import 'attack_row.dart';
import 'combat_rows.dart';
import 'counter_events.dart';
import 'resources_section.dart' show openCombatItemDetail;

export 'attack_row.dart';

class AttacksSection extends ConsumerWidget {
  const AttacksSection({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final attacks = character.combat.attacks;
    final triggers = [
      for (final t in character.sheet.triggers)
        if (t.onAttacks) t,
    ];
    final dealt = character.combat.listeningTo(CounterEvent.damageDealt);
    if (attacks.isEmpty) return const SizedBox.shrink();
    String ownerOf(CombatAttack attack) =>
        attack.fromEntity ? character.occupancy?.ownerCharacterId ?? character.id : character.id;
    return CombatGroup(
      key: const Key('combat-attacks'),
      title: l.attacksTitle,
      children: [
        for (var i = 0; i < attacks.length; i++)
          AttackRow(
            key: Key('attack-$i'),
            index: i,
            attack: attacks[i],
            triggers: triggers,
            dealtNames: counterNames(dealt),
            onDealt: dealt.isEmpty
                ? null
                : (amount) =>
                      addCounterEvent(context, ref, character, CounterEvent.damageDealt, amount),
            onDetail: attacks[i].itemId == null
                ? null
                : () => openCombatItemDetail(context, ref, ownerOf(attacks[i]), attacks[i].itemId!),
            onSwitchMode: attacks[i].itemId == null
                ? null
                : () => switchAttackMode(context, ref, ownerOf(attacks[i]), attacks[i]),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(l.attacksHoldHint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
