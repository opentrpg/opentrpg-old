import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'counter_row.dart';
import 'resource_row.dart';
import 'resources_data.dart';

export 'combat_controller.dart';
export 'combat_item_detail.dart';
export 'consumables_section.dart';
export 'resource_row.dart';
export 'resources_data.dart';
export 'spell_slots_section.dart';
export 'wide_slot_row.dart';

const _onInitiative = {Recharge.initiative, Recharge.roundStart, Recharge.turnStart};

class ResourcesSection extends ConsumerWidget {
  const ResourcesSection({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final bool canEdit;

  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final resources = resourcesOf(character).where((r) => r.max > 0).toList();
    final betweenTurns = resources.where((r) => r.timing.betweenTurns).toList();
    final once = character.combat.onceSinceLongRest;
    final counters = character.combat.counters;
    if (resources.isEmpty && once.isEmpty && counters.isEmpty) return const SizedBox.shrink();
    Widget row(CharacterResource resource) => ResourceRow(
      key: Key('resource-${resource.id}'),
      character: character,
      resource: resource,
      canEdit: canEdit,
      isDm: isDm,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canEdit && resources.any((r) => _onInitiative.contains(r.recharge)))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.tonalIcon(
              key: const Key('resources-initiative'),
              style: tonalButtonStyle(context),
              onPressed: () => runCombat(
                context,
                () => combatController(ref, character).rechargeOnInitiative(),
                success: l.resourcesInitiativeDone,
              ),
              icon: const Icon(Icons.bolt_outlined),
              label: Text(l.resourcesInitiative),
            ),
          ),
        CombatGroup(
          key: const Key('combat-counters'),
          title: l.countersTitle,
          children: [
            for (final counter in counters)
              CounterRow(
                key: Key('counter-${counter.key}'),
                character: character,
                counter: counter,
                canEdit: canEdit,
              ),
          ],
        ),
        CombatGroup(
          key: const Key('combat-between-turns'),
          title: l.resourcesBetweenTurns,
          children: [for (final resource in betweenTurns) row(resource)],
        ),
        CombatGroup(
          key: const Key('combat-resources'),
          title: l.resourcesTitle,
          children: [
            for (final resource in resources)
              if (!resource.timing.betweenTurns) row(resource),
            for (final item in once)
              CombatActionRow(
                key: Key('once-${item.key}'),
                icon: AppIcons.blockUses,
                title: item.name,
                cost: item.used ? l.resourcesOnceUsed : l.resourcesOncePerLongRest,
                subtitle: l.resourcesOnceSubtitle,
                action: Pip(
                  filled: !item.used,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
