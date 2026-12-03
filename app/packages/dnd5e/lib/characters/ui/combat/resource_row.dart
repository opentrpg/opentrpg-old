import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'resource_actions.dart';
import 'resource_pool_control.dart';
import 'resources_data.dart';

VoidCallback? resourceOriginOpener(
  BuildContext context,
  CharacterDetail character,
  CharacterResource resource,
) {
  final l = context.l5e;
  final index = resource.sourceIndex;
  final description = resource.sourceDescription;
  void sheet() =>
      showRulesTextSheet(context, resource.name, description ?? l.resourcesNoDescription);
  switch (resource.sourceKind) {
    case 'feature' when index != null:
      return () => openFeatureDetail(context, index);
    case 'spell' when index != null:
      return () => openSpellDetail(context, index);
    case 'trait':
      final trait = resource.name.replaceFirst(RegExp(r' \((raza|subraza)\)$'), '');
      return () => showRulesTextSheet(context, trait, description ?? l.resourcesNoDescription);
    case 'option' || 'feat':
      return description == null && index == null ? null : sheet;
    default:
      return description == null ? null : sheet;
  }
}

const maxPipResource = 10;

class ResourceRow extends ConsumerWidget {
  const ResourceRow({
    super.key,
    required this.character,
    required this.resource,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final CharacterResource resource;
  final bool canEdit;
  final bool isDm;

  ResourceActions _actions(WidgetRef ref) =>
      ResourceActions(ref: ref, character: character, resource: resource, canRestore: _canRestore);

  bool get _canRestore => canEdit && canRestoreResource(resource, isDm: isDm);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final r = resource;
    final remaining = r.max - r.used;
    final isPool = r.max > maxPipResource;
    final small = theme.textTheme.bodySmall;
    final origin = resourceOriginOpener(context, character, r);
    final dice = r.dice;
    final timing = [?r.timing.labelOf(l), for (final a in r.allows) a.labelOf(l)];
    return CombatActionRow(
      title: r.name,
      cost: isPool ? null : '$remaining / ${r.max}',
      costKey: Key('resource-${r.id}-count'),
      subtitle: r.rechargeLabel(context.l10n),
      info: origin == null
          ? null
          : DetailInfoButton(
              key: Key('resource-${r.id}-info'),
              tooltip: l.resourcesViewOrigin,
              onPressed: origin,
            ),
      action: isPool
          ? null
          : PipRow(
              key: Key('resource-${r.id}-pips'),
              total: r.max,
              filled: remaining,
              semanticLabel: l.resourcesAvailable(r.name, remaining, r.max),
              onTap: canEdit ? () => _actions(ref).spend(context) : null,
              onLongPress: _canRestore ? () => _actions(ref).restore(context) : null,
            ),
      details: [
        if (timing.isNotEmpty)
          Text(timing.join(' · '), key: Key('resource-${r.id}-timing'), style: small),
        if (isPool)
          ResourcePoolControl(
            resource: r,
            canEdit: canEdit,
            canRestore: _canRestore,
            actions: _actions(ref),
          ),
        for (final option in r.options)
          Padding(
            key: Key('resource-${r.id}-option-${option.index}'),
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(child: Text(option.name, style: theme.textTheme.bodyMedium)),
                Text(
                  option.label,
                  key: Key('resource-${r.id}-option-${option.index}-cost'),
                  style: small,
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  key: Key('resource-${r.id}-use-${option.index}'),
                  style: tonalButtonStyle(context),
                  onPressed: canEdit && remaining >= option.amount
                      ? () => _actions(ref).spend(context, option.amount)
                      : null,
                  child: Text(l.resourcesUse),
                ),
              ],
            ),
          ),
        if (r.source != null || r.breakdown != null)
          Row(
            children: [
              StatValue(
                statKey: 'resource-${r.id}-max',
                text: l.resourcesMaximum(r.max),
                title: r.name,
                breakdown: r.breakdown,
                totalText: '${r.max}',
                style: small,
              ),
              if (r.source != null)
                Expanded(
                  child: Text(
                    ' · ${r.source}',
                    key: Key('resource-${r.id}-source'),
                    style: small,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        if (r.rolls.isNotEmpty || r.rollsPending)
          Text(
            r.rollsPending ? l.resourcesRollsPending : l.resourcesRolls(r.rolls.join(' · ')),
            key: Key('resource-${r.id}-rolls'),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
      ],
      actions: [
        if (dice != null)
          FilledButton.tonalIcon(
            key: Key('resource-${r.id}-roll'),
            style: tonalButtonStyle(context),
            onPressed: canEdit && remaining > 0
                ? () => _actions(ref).spendAndRoll(context, dice)
                : null,
            icon: const Icon(Icons.casino_outlined),
            label: Text(l.resourcesRollDie(dice)),
          ),
        if (r.rechargeRoll case final roll?)
          OutlinedButton.icon(
            key: Key('resource-${r.id}-recharge-roll'),
            onPressed: canEdit && r.used > 0
                ? () => _actions(ref).rechargeRoll(context, roll)
                : null,
            icon: const Icon(Icons.replay_outlined),
            label: Text(l.resourcesRechargeRoll(roll.label)),
          ),
      ],
    );
  }
}
