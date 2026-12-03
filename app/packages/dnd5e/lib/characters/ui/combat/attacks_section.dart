import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'attack_row.dart';
import 'combat_rows.dart';
import 'combat_state.dart';
import 'resources_section.dart' show openCombatItemDetail;

export 'attack_row.dart';

class AttacksSection extends ConsumerWidget {
  const AttacksSection({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final attacks = character.combat.attacks;
    if (attacks.isEmpty) return const SizedBox.shrink();
    final rage = ref.watch(rageControllerProvider(character.id));
    final rageBonus = rage.active ? rageDamageBonusOf(character) : 0;
    return CombatGroup(
      key: const Key('combat-attacks'),
      title: l.attacksTitle,
      children: [
        for (var i = 0; i < attacks.length; i++)
          AttackRow(
            key: Key('attack-$i'),
            index: i,
            attack: attacks[i],
            rageBonus: attacks[i].isRanged ? 0 : rageBonus,
            onDetail: attacks[i].itemId == null
                ? null
                : () => openCombatItemDetail(context, ref, character.id, attacks[i].itemId!),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(l.attacksHoldHint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
