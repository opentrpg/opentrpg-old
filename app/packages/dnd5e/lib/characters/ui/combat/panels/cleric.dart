import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'panel_support.dart';

String? destroyUndeadCr(int level) => level >= 17
    ? '4'
    : level >= 14
    ? '3'
    : level >= 11
    ? '2'
    : level >= 8
    ? '1'
    : level >= 5
    ? '1/2'
    : null;

Future<void> rollDivineIntervention(BuildContext context, int level) async {
  final l = context.l5e;
  final result = await rollAndShow(context, '1d100', label: l.clericDivineInterventionLabel);
  if (result == null || !context.mounted) return;
  showCombatMessage(
    context,
    result.total <= level
        ? l.clericDivineInterventionAnswers(result.total)
        : l.clericDivineInterventionSilent(result.total),
  );
}

const clericPanel = ClassPanelSpec(actions: _actions);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final level = panel.level;
  final cr = destroyUndeadCr(level);
  final dc = panel.character.sheet.spellcasting
      .where((s) => s.classIndex == 'cleric')
      .firstOrNull
      ?.saveDc;
  return [
    PanelText(
      builder: (context, l) => ClassResourceActionRow(
        panel: panel,
        resourceKey: 'channel-divinity',
        title: featureLabel('channel-divinity'),
        original: featureOriginal('channel-divinity'),
        featureIndex: 'channel-divinity-1-rest',
        actionKind: ActionKind.action,
        actionKey: 'cleric-channel-divinity',
        buttonLabel: l.clericChannel,
        icon: AppIcons.sun,
        minLevel: 2,
        success: l.clericChannelSpent,
        extra: [
          if (level >= 2)
            PanelFact(
              key: const Key('cleric-turn-undead'),
              label: l.clericTurnUndead,
              value: dc == null ? l.clericTurnUndeadSave : l.clericTurnUndeadSaveDc(dc),
              detail: l.clericTurnUndeadDetail,
            ),
          if (cr != null)
            PanelFact(
              key: const Key('cleric-destroy-undead'),
              label: l.clericDestroyUndead,
              value: l.clericDestroyUndeadValue(cr),
              detail: l.clericDestroyUndeadDetail,
            ),
        ],
      ),
    ),
    if (level >= 10) _DivineInterventionRow(level: level),
  ];
}

class _DivineInterventionRow extends StatelessWidget {
  const _DivineInterventionRow({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return CombatActionRow(
      icon: AppIcons.sun,
      title: featureLabel('divine-intervention'),
      original: featureOriginal('divine-intervention'),
      actionKind: ActionKind.action,
      subtitle: level >= 20
          ? l.clericDivineInterventionAuto
          : l.clericDivineInterventionDescription(level),
      subtitleKey: const Key('cleric-divine-intervention'),
      info: const FeatureInfoButton(index: 'divine-intervention'),
      action: level >= 20
          ? null
          : FilledButton.tonal(
              key: const Key('cleric-divine-intervention-roll'),
              style: tonalButtonStyle(context),
              onPressed: () => rollDivineIntervention(context, level),
              child: Text(l.clericDivineInterventionButton),
            ),
    );
  }
}
