import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/format/ability_format.dart';
import '../../models.dart';
import '../combat/combat_group.dart';
import 'entity_commands.dart';

class EntityCombatGroup extends ConsumerWidget {
  const EntityCombatGroup({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = character.combat.entity;
    if (info == null) return const SizedBox.shrink();
    final l = context.l5e;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    return CombatGroup(
      key: const Key('entity-combat'),
      title: info.name,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      info.attacksLabel,
                      key: const Key('entity-combat-attacks'),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  if (info.attackAbilityChoices.isNotEmpty)
                    OfflineAware(
                      builder: (context, canWrite) => DropdownButton<String>(
                        key: const Key('entity-combat-ability'),
                        style: theme.textTheme.bodyMedium,
                        value: info.attackAbility,
                        hint: Text(l.entityAttackAbility),
                        items: [
                          for (final a in info.attackAbilityChoices)
                            DropdownMenuItem(value: a, child: Text(abilityName(l, a))),
                        ],
                        onChanged: canWrite && canEdit
                            ? (a) {
                                if (a == null || a == info.attackAbility) return;
                                runEntity(
                                  context,
                                  ref,
                                  (r) => r.attackAbility(character.id, a),
                                  success: l.entityAttackAbilitySaved(abilityName(l, a)),
                                );
                              }
                            : null,
                      ),
                    ),
                ],
              ),
              if (info.convertedActions.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final a in info.convertedActions)
                      Chip(
                        key: Key('entity-combat-action-${a.key}'),
                        label: Text(a.label),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              for (final note in info.notes) Text(note, style: small),
            ],
          ),
        ),
      ],
    );
  }
}
