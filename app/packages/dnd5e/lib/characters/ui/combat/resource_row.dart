import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'resource_actions.dart';
import 'resource_origin.dart';
import 'resource_pool_control.dart';
import 'resources_data.dart';

export 'resource_origin.dart';

const maxPipResource = 10;

class ResourceRow extends ConsumerWidget {
  const ResourceRow({
    super.key,
    required this.character,
    required this.resource,
    required this.canEdit,
    this.isDm = false,
    this.spendable = true,
  });

  final CharacterDetail character;
  final CharacterResource resource;
  final bool canEdit;
  final bool isDm;
  final bool spendable;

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
    final timing = [
      ?r.timing.labelOf(l),
      for (final a in r.allows) a.labelOf(l),
      if (!spendable) l.resourcesSpentFromPanel,
    ];
    final canSpend = canEdit && spendable;
    return CombatActionRow(
      icon: dice != null
          ? AppIcons.blockDicePool
          : isPool
          ? AppIcons.blockCounter
          : AppIcons.blockUses,
      title: r.name,
      original: r.originalName,
      cost: isPool ? null : '$remaining / ${r.max}',
      costKey: Key('resource-${r.id}-count'),
      subtitle: [r.rechargeLabel(context.l10n), ?regainLabelOf(l, r.regain)].join(' · '),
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
              onTap: canSpend ? () => _actions(ref).spend(context) : null,
              onLongPress: _canRestore ? () => _actions(ref).restore(context) : null,
            ),
      details: [
        if (timing.isNotEmpty)
          Text(timing.join(' · '), key: Key('resource-${r.id}-timing'), style: small),
        if (r.diceBreakdown case final breakdown? when _showsDice(r, breakdown))
          Text(breakdown.line, key: Key('resource-${r.id}-dice'), style: small),
        if (isPool)
          ResourcePoolControl(
            resource: r,
            canEdit: canSpend,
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
                  onPressed: canSpend && remaining >= option.amount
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
        if (r.spend case final rule?)
          FilledButton.tonal(
            key: Key('resource-${r.id}-spend'),
            style: tonalButtonStyle(context),
            onPressed: canSpend && remaining > 0
                ? () => _actions(ref).spendVariable(context, rule)
                : null,
            child: Text(l.resourcesSpend),
          ),
        if (dice != null && r.spend == null)
          FilledButton.tonalIcon(
            key: Key('resource-${r.id}-roll'),
            style: tonalButtonStyle(context),
            onPressed: canSpend && remaining > 0
                ? () => _actions(ref).spendAndRoll(context, dice)
                : null,
            icon: const AppIcon(AppIcons.dice),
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

  static bool _showsDice(CharacterResource r, DiceBreakdown breakdown) =>
      breakdown.parts.length > 1 ||
      breakdown.parts.any((p) => p.label != r.name && p.label != r.source);
}
