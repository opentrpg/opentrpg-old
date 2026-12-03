import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'companion_actions.dart';
import 'companion_improvements_dialog.dart';
import 'companion_number_dialog.dart';

class CompanionGrowth extends ConsumerWidget {
  const CompanionGrowth({
    super.key,
    required this.character,
    required this.companion,
    required this.companionId,
    required this.canEdit,
  });

  final CharacterDetail character;
  final CharacterCompanion companion;
  final String? companionId;
  final bool canEdit;

  Future<void> _rollDice(BuildContext context, WidgetRef ref, CompanionHitDice dice) async {
    final previous = dice.rolled != null && (dice.rolledCount ?? 0) < dice.count ? dice.rolled! : 0;
    final known = previous == 0 ? 0 : dice.rolledCount!;
    final count = dice.count - known;
    final sides = dice.count == 0 ? 0 : dice.max ~/ dice.count;
    final value = await showDialog<int>(
      context: context,
      builder: (_) =>
          CompanionHitDiceDialog(dice: '${count}d$sides', min: count, max: count * sides),
    );
    if (value == null || !context.mounted) return;
    final p = companion;
    await runCombat(
      context,
      () => companionController(ref, character).setCompanion(
        beastIndex: p.beastIndex,
        name: p.name,
        companionId: companionId,
        ability: p.ability,
        archetype: p.archetype,
        hitDiceRolled: previous + value,
      ),
    );
  }

  Future<void> _improve(BuildContext context, WidgetRef ref) async {
    final bonuses = await showDialog<Map<String, int>>(
      context: context,
      builder: (_) => CompanionImprovementsDialog(companion: companion),
    );
    if (bonuses == null || !context.mounted) return;
    await runCombat(
      context,
      () => companionController(ref, character).setCompanionImprovements(companion.id, bonuses),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final p = companion;
    final archetype = character.companionFeature?.archetypes
        .where((a) => a.key == p.archetype)
        .firstOrNull;
    final chosen = [
      if (p.ability case final ability?) l.companionAbilityChosen(abilityLabel(l, ability)),
      if (archetype != null) l.companionArchetypeChosen(archetype.name),
      if (p.hitDice case final dice?) l.companionHitDiceShort(dice.text),
    ];
    final dice = p.hitDice;
    final improvements = p.improvements;
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (chosen.isNotEmpty)
          Text(
            chosen.join(' · '),
            key: const Key('companion-choices'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (dice != null && dice.pending)
          TextButton.icon(
            key: const Key('companion-hit-dice'),
            onPressed: canEdit ? () => _rollDice(context, ref, dice) : null,
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.companionHitDiceButton),
          ),
        if (improvements != null && improvements.open)
          TextButton(
            key: const Key('companion-improvements'),
            onPressed: canEdit ? () => _improve(context, ref) : null,
            child: Text(l.companionImprovementsButton(improvements.earned - improvements.used)),
          ),
      ],
    );
  }
}
