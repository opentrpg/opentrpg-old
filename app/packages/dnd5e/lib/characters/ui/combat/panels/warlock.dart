import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../catalog/data/catalog_controllers.dart';
import '../../../../catalog/data/models.dart' show Feature;
import '../../../../i18n/glossary.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'panel_support.dart';

int invocationsKnown(int level) => level >= 18
    ? 8
    : level >= 15
    ? 7
    : level >= 12
    ? 6
    : level >= 9
    ? 5
    : level >= 7
    ? 4
    : level >= 5
    ? 3
    : level >= 2
    ? 2
    : 0;

List<int> mysticArcanum(int level) => [
  if (level >= 11) 6,
  if (level >= 13) 7,
  if (level >= 15) 8,
  if (level >= 17) 9,
];

const warlockPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => const [];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final level = panel.level;
  final known = invocationsKnown(level);
  final arcanum = mysticArcanum(level);
  final detail = known > 0 ? ref.watch(classDetailProvider('warlock')).value : null;
  final invocations = <Feature>[
    if (detail != null)
      for (final l in detail.levels)
        if (l.level <= level)
          for (final f in l.features)
            if (f.index.contains('invocation')) f,
  ];
  return [
    if (known > 0)
      PanelText(
        builder: (context, l) => CombatActionRow(
          icon: AppIcons.warlock,
          title: featureLabel('eldritch-invocations'),
          original: featureOriginal('eldritch-invocations'),
          cost: l.warlockInvocationsKnown(known),
          costKey: const Key('warlock-invocations-known'),
          subtitle: invocations.isEmpty ? l.warlockInvocationsHint : null,
          info: const FeatureInfoButton(index: 'eldritch-invocations'),
          details: [
            for (final f in invocations)
              ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                key: Key('warlock-invocation-${f.index}'),
                tilePadding: EdgeInsets.zero,
                dense: true,
                title: Text(f.name),
                childrenPadding: const EdgeInsets.only(bottom: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [ClampedDescription(f.description.join('\n\n'), title: f.name)],
              ),
          ],
        ),
      ),
    if (arcanum.isNotEmpty)
      PanelText(
        builder: (context, l) => CombatActionRow(
          icon: AppIcons.warlock,
          title: featureLabel('mystic-arcanum'),
          original: featureOriginal('mystic-arcanum'),
          subtitle: l.warlockMysticArcanum(arcanum.join(', ')),
          subtitleKey: const Key('warlock-mystic-arcanum'),
          info: const FeatureInfoButton(index: 'mystic-arcanum-6th-level'),
        ),
      ),
  ];
}
