import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_state.dart';
import 'panel_support.dart';
import 'wild_shape_forms.dart';
import 'wild_shape_rules.dart';

class WildShapeRow extends ConsumerWidget {
  const WildShapeRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final c = panel.character;
    final level = panel.level;
    final moon = isCircleOfTheMoon(c);
    final rules = wildShapeRules(level, moon: moon);
    final active = ref.watch(wildShapeControllerProvider(c.id));
    final form = ref.read(wildShapeControllerProvider(c.id).notifier);

    Future<void> transform(BuildContext context, WidgetRef ref, CharacterResource resource) async {
      final done = await spendClassResource(context, ref, c, resource, success: l.wildShapeAssumed);
      if (done) form.set(true);
    }

    return ClassResourceActionRow(
      panel: panel,
      resourceKey: 'wild-shape',
      title: featureLabel('wild-shape'),
      original: featureOriginal('wild-shape'),
      featureIndex: 'wild-shape-cr-1-4-or-below-no-flying-or-swim-speed',
      actionKind: ActionKind.action,
      actionKey: 'druid-wild-shape',
      buttonLabel: l.wildShapeButton,
      icon: AppIcons.druid,
      minLevel: 2,
      onUse: transform,
      extra: [
        if (level >= 2) ...[
          PanelFact(
            key: const Key('druid-wild-shape-cr'),
            label: l.wildShapeMaxCr,
            value: rules.crText,
            detail: l.wildShapeDetail(rules.movement.name, level ~/ 2),
          ),
          SwitchListTile(
            key: const Key('druid-wild-shape-active'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l.wildShapeActive),
            subtitle: Text(active ? l.wildShapeActiveHint : l.wildShapeLocalHint),
            value: active,
            onChanged: panel.canEdit ? form.set : null,
          ),
          if (level >= 20) Text(l.wildShapeArchdruid, style: theme.textTheme.bodySmall),
          WildShapeForms(level: level, moon: moon),
        ],
      ],
    );
  }
}
