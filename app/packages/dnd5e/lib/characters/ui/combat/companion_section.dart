import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'companion_actions.dart';
import 'companion_card.dart';
import 'companion_orders.dart';

export 'companion_actions.dart';
export 'companion_attack_tile.dart';
export 'companion_card.dart';
export 'companion_choices_dialog.dart';
export 'companion_fact.dart';
export 'companion_growth.dart';
export 'companion_improvements_dialog.dart';
export 'companion_name_dialog.dart';
export 'companion_number_dialog.dart';
export 'companion_orders.dart';
export 'companion_picker_page.dart';

class CompanionSection extends ConsumerWidget {
  const CompanionSection({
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
    final c = character;
    final feature = c.companionFeature;
    final companions = c.companions.isNotEmpty ? c.companions : [?c.companion];
    if (companions.isNotEmpty) {
      final budgetLeft = feature?.budgetLeft(companions);
      final canAdd =
          feature != null &&
          companions.length < feature.maxCount &&
          (budgetLeft == null || budgetLeft > 0);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, companion) in companions.indexed)
            CompanionCard(
              key: Key(i == 0 ? 'companion-card' : 'companion-card-$i'),
              character: c,
              companion: companion,
              canEdit: canEdit,
              isDm: isDm,
            ),
          if (feature != null) CompanionOrders(character: c, feature: feature, canEdit: canEdit),
          if (feature != null && feature.maxCount > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      l.companionCount(companions.length, feature.maxCount),
                      if (feature.challengeBudgetText != null)
                        l.companionBudgetMax(feature.challengeBudgetText!),
                    ].join(' · '),
                    key: const Key('companions-count'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (canAdd)
                    OutlinedButton.icon(
                      key: const Key('companion-add'),
                      onPressed: canEdit ? () => addCompanion(context, ref, c) : null,
                      icon: const Icon(Icons.add),
                      label: Text(l.companionAdd),
                    ),
                ],
              ),
            ),
        ],
      );
    }
    if (feature == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return CombatCard(
      key: const Key('companion-pending'),
      title: feature.filter != null ? l.companionAnimalTitle : l.companionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            feature.filter != null
                ? l.companionPickBeast(feature.featureName, feature.filterTextOf(l))
                : l.companionPickCreature(feature.featureName),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('companion-choose'),
              onPressed: canEdit ? () => chooseCompanion(context, ref, c) : null,
              icon: const AppIcon(AppIcons.ranger, size: 20),
              label: Text(l.companionChoose),
            ),
          ),
        ],
      ),
    );
  }
}
