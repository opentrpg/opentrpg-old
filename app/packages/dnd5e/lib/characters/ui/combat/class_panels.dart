import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/class_theme.dart';
import '../../models.dart';
import '../character_tabs.dart' show titleFromSpellIndex;
import 'combat_rows.dart';
import 'panels/bard.dart';
import 'panels/cleric.dart';
import 'panels/druid.dart';
import 'panels/paladin.dart';
import 'panel_host/panel_host.dart';
import 'panels/panel_support.dart';
import 'panels/ranger.dart';
import 'panels/rogue.dart';
import 'panels/sorcerer.dart';
import 'panels/warlock.dart';
import 'panels/wizard.dart';

export 'panels/bard.dart';
export 'panels/cleric.dart';
export 'panels/druid.dart';
export 'panels/paladin.dart';
export 'panels/panel_support.dart';
export 'panels/ranger.dart';
export 'panels/rogue.dart';
export 'panels/sorcerer.dart';
export 'panels/warlock.dart';
export 'panels/wizard.dart';

final Map<String, ClassPanelSpec> classPanelSpecs = {
  'bard': bardPanel,
  'cleric': clericPanel,
  'druid': druidPanel,
  'paladin': paladinPanel,
  'ranger': rangerPanel,
  'rogue': roguePanel,
  'sorcerer': sorcererPanel,
  'warlock': warlockPanel,
  'wizard': wizardPanel,
};

const serverPanelClasses = {'wizard', 'paladin'};

List<ClassPanel> classPanelsOf(CharacterDetail character) {
  final classes = {for (final c in character.classes) c.classIndex};
  return [
    for (final c in character.classes)
      if (hasServerPanel(character, c.classIndex))
        ClassPanel(classIndex: c.classIndex, level: c.level)
      else if (character.combat.panelOf(c.classIndex) case final panel?)
        panel
      else if (!serverPanelClasses.contains(c.classIndex) &&
          classPanelSpecs.containsKey(c.classIndex))
        ClassPanel(classIndex: c.classIndex, level: c.level),
    for (final panel in character.combat.classPanels)
      if (!classes.contains(panel.classIndex)) panel,
    for (final index in strayServerPanelClasses(character)) ClassPanel(classIndex: index),
  ];
}

enum ClassPanelPart { actions, spells, more }

bool hasClassSpellRows(CharacterDetail character) => classPanelsOf(character).any(
  (p) => !hasServerPanel(character, p.classIndex) && classPanelSpecs[p.classIndex]?.spells != null,
);

class ClassPanelGroups extends ConsumerWidget {
  const ClassPanelGroups({
    super.key,
    required this.character,
    required this.part,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final ClassPanelPart part;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = <Widget>[];
    for (final panel in classPanelsOf(character)) {
      final index = panel.classIndex;
      if (hasServerPanel(character, index)) {
        if (part == ClassPanelPart.actions) {
          groups.add(ServerPanelGroup(character: character, classIndex: index, canEdit: canEdit));
        }
        continue;
      }
      final spec = classPanelSpecs[index] ?? genericClassPanel;
      final builder = switch (part) {
        ClassPanelPart.actions => spec.actions,
        ClassPanelPart.spells => spec.spells,
        ClassPanelPart.more => spec.more,
      };
      if (builder == null) continue;
      final rows = builder(
        ClassPanelContext(character: character, panel: panel, canEdit: canEdit, isDm: isDm),
        ref,
      );
      if (rows.isEmpty) continue;
      final known = classPanelSpecs.containsKey(index);
      final theme = classThemeOf(index);
      final name = classLabelOf(index, _className(character, panel));
      groups.add(
        ClassAccent(
          classIndex: index,
          child: Builder(
            builder: (context) => CombatGroup(
              key: Key(
                part == ClassPanelPart.actions ? 'class-panel-$index' : 'class-${part.name}-$index',
              ),
              leading: AppIcon(
                known ? theme.icon : AppIcons.dice,
                size: 22,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: context.l5e.classPanelsGroupTitle(name, panel.level),
              children: rows,
            ),
          ),
        ),
      );
    }
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: groups);
  }
}

String _className(CharacterDetail character, ClassPanel panel) {
  for (final c in character.classes) {
    if (c.classIndex == panel.classIndex) return c.className;
  }
  return titleFromSpellIndex(panel.classIndex);
}

const genericClassPanel = ClassPanelSpec(actions: _noRows, more: genericClassRows);

List<Widget> _noRows(ClassPanelContext panel, WidgetRef ref) => const [];

List<Widget> genericClassRows(ClassPanelContext panel, WidgetRef ref) => [
  for (final e in panel.panel.data.entries)
    if (e.value is! Map && e.value is! List) CombatActionRow(title: '${e.key}: ${e.value}'),
];
