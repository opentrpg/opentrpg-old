import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../catalog/ui/catalog_detail_links.dart';
import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../concentration_flow.dart';
import 'critical_damage_roll.dart';
import 'panel_support.dart';

const huntersMarkIndex = 'hunters-mark';

int favoredEnemies(int level) => level >= 14
    ? 3
    : level >= 6
    ? 2
    : 1;

int favoredTerrains(int level) => level >= 10
    ? 3
    : level >= 6
    ? 2
    : 1;

const rangerPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => [
  HuntersMarkRow(panel: panel),
  if (panel.level >= 5)
    PanelText(
      builder: (context, l) => FeatureReminder(
        key: const Key('ranger-extra-attack'),
        icon: AppIcons.sword,
        title: featureLabel('extra-attack'),
        original: featureOriginal('extra-attack'),
        featureIndex: 'ranger-extra-attack',
        text: l.rangerExtraAttack,
      ),
    ),
];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final enemies = favoredEnemies(panel.level);
  final terrains = favoredTerrains(panel.level);
  return [
    PanelText(
      builder: (context, l) => FeatureReminder(
        key: const Key('ranger-favored-enemy'),
        icon: AppIcons.eye,
        title: l.rangerFeatureCount(featureLabel('favored-enemy'), enemies),
        original: featureOriginal('favored-enemy'),
        featureIndex: 'favored-enemy-1-type',
        text: l.rangerFavoredEnemy,
      ),
    ),
    PanelText(
      builder: (context, l) => FeatureReminder(
        key: const Key('ranger-natural-explorer'),
        icon: AppIcons.map,
        title: l.rangerFeatureCount(featureLabel('natural-explorer'), terrains),
        original: featureOriginal('natural-explorer'),
        featureIndex: 'natural-explorer-1-terrain-type',
        text: l.rangerNaturalExplorer,
      ),
    ),
  ];
}

class HuntersMarkRow extends ConsumerWidget {
  const HuntersMarkRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = panel.character;
    final marking = c.concentratingOnSpellIndex == huntersMarkIndex;
    final unlocked = panel.level >= 2;
    return CombatActionRow(
      icon: AppIcons.bow,
      title: l.huntersMarkTitle,
      actionKind: unlocked ? ActionKind.bonusAction : null,
      subtitle: l.huntersMarkDescription,
      info: DetailInfoButton(
        key: const Key('detail-spell-$huntersMarkIndex'),
        onPressed: () => openSpellDetail(context, huntersMarkIndex),
      ),
      action: unlocked
          ? FilledButton.tonalIcon(
              key: const Key('ranger-hunters-mark'),
              style: tonalButtonStyle(context),
              onPressed: panel.canEdit && !marking
                  ? () async {
                      if (!await confirmReplaceConcentration(context, ref, c, huntersMarkIndex)) {
                        return;
                      }
                      if (!context.mounted) return;
                      await runCombat(
                        context,
                        () => panelController(ref, c).setConcentration(huntersMarkIndex),
                        success: l.huntersMarkConcentrating,
                      );
                    }
                  : null,
              icon: const AppIcon(AppIcons.bow, size: 18),
              label: Text(
                marking ? l.huntersMarkButtonActive : l.huntersMarkButton,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          : null,
      details: [
        if (!unlocked)
          Text(
            l.huntersMarkLocked,
            key: const Key('ranger-hunters-mark-locked'),
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          CriticalDamageRoll(
            expression: '1d6',
            label: l.huntersMarkTitle,
            keyPrefix: 'ranger-hunters-mark',
          ),
      ],
    );
  }
}
