import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/ui/rich_fact_row.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'resource_actions.dart';
import 'resources_data.dart' show resourcesOf;

class CompanionOrders extends ConsumerWidget {
  const CompanionOrders({
    super.key,
    required this.character,
    required this.feature,
    required this.canEdit,
  });

  final CharacterDetail character;
  final CompanionFeature feature;
  final bool canEdit;

  CharacterResource? _resource(CompanionShared shared) =>
      resourcesOf(character).where((r) => r.id == shared.resourceId).firstOrNull;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final command = feature.command;
    final commandText = command == null ? null : l.companionCommand(command.cost);
    final rules = [
      if (feature.turn case final turn?) l.companionTurn(turn),
      if (command != null && commandText != null)
        command.oncePerTurn ? l.companionCommandOncePerTurn(commandText) : commandText,
      if (feature.spellChannel case final channel?)
        l.companionSpellChannel('${channel.excludeTouch}'),
    ];
    final orders = feature.withoutOrders;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, rule) in rules.indexed)
            Text(rule, key: Key('companion-rule-$i'), style: small),
          if (feature.spellChannel?.text case final text?)
            Paragraphs.text(text, key: const Key('companion-spell-channel'), style: small),
          if (orders != null && orders.active)
            RichFactRow(
              l.companionWithoutOrders,
              orders.text,
              key: const Key('companion-without-orders'),
              style: theme.textTheme.bodyMedium,
            ),
          if (feature.sharedPerRound.isNotEmpty) Text(l.companionSharedTitle, style: small),
          for (final shared in feature.sharedPerRound) _shared(context, ref, shared),
        ],
      ),
    );
  }

  Widget _shared(BuildContext context, WidgetRef ref, CompanionShared shared) {
    final l = context.l5e;
    final resource = _resource(shared);
    final count = resource?.max ?? shared.count;
    final left = count - (resource?.used ?? shared.used);
    final actions = resource == null
        ? null
        : ResourceActions(ref: ref, character: character, resource: resource, canRestore: canEdit);
    return Row(
      children: [
        Expanded(
          child: Text(
            l.companionSharedLeft(shared.label, left, count),
            key: Key('companion-shared-${shared.key}-left'),
          ),
        ),
        TextButton(
          key: Key('companion-shared-${shared.key}'),
          onPressed: canEdit && actions != null && left > 0 ? () => actions.spend(context) : null,
          child: Text(l.companionSharedSpend),
        ),
      ],
    );
  }
}
