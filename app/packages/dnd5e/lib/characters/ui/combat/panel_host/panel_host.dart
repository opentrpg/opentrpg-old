import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../dnd5e_routes.dart';
import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../domain/class_theme.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import '../resources_section.dart' show regularSlots;
import '../panel/panel_context.dart';
import '../panel/panel_rows.dart';
import '../panel/panel_view.dart';
import 'class_action_runner_impl.dart';
import 'panel_list_tables.dart';

class ServerPanelGroup extends ConsumerWidget {
  const ServerPanelGroup({
    super.key,
    required this.character,
    required this.classIndex,
    required this.canEdit,
  });

  final CharacterDetail character;
  final String classIndex;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = character.combat.serverPanelOf(classIndex);
    final error = character.combat.panelErrorOf(classIndex);
    final l = context.l5e;
    final name = classLabelOf(classIndex, _className());
    return ClassAccent(
      classIndex: classIndex,
      child: Builder(
        builder: (context) => CombatGroup(
          key: Key('class-panel-$classIndex'),
          leading: AppIcon(
            classThemeOf(classIndex).icon,
            size: 22,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: data == null ? name : l.classPanelsGroupTitle(name, data.level),
          children: [
            if (data != null)
              PanelView(rows: data.rows, panel: _context(context, ref, data))
            else
              CombatActionRow(
                key: Key('class-panel-error-$classIndex'),
                icon: AppIcons.dice,
                title: l.combatPanelError,
                subtitle: error?.message,
              ),
          ],
        ),
      ),
    );
  }

  String? _subclassIndex() =>
      character.classes.where((c) => c.classIndex == classIndex).firstOrNull?.subclassIndex;

  String _className() =>
      character.classes.where((c) => c.classIndex == classIndex).firstOrNull?.className ??
      classIndex;

  PanelContext _context(BuildContext context, WidgetRef ref, PanelData data) => PanelContext(
    classIndex: classIndex,
    canEdit: canEdit,
    runner: ControllerClassActionRunner(context: context, ref: ref, character: character),
    featureTitle: featureLabel,
    featureInfo: (feature) => FeatureInfoButton(index: feature),
    slots: regularSlots(character),
    openItem: (context, row, item) {
      if (row.source == PanelListSource.beasts) context.push(Dnd5eRoutes.beast(item.id));
    },
    listBuilder: (context, row) =>
        PanelRollTables(row: row, subclassIndex: data.subclassIndex ?? _subclassIndex()),
  );
}

bool hasServerPanel(CharacterDetail character, String classIndex) =>
    character.combat.serverPanelOf(classIndex) != null ||
    character.combat.panelErrorOf(classIndex) != null;

List<String> strayServerPanelClasses(CharacterDetail character) {
  final known = {for (final c in character.classes) c.classIndex};
  return {
    for (final p in character.combat.panels) p.classIndex,
    for (final e in character.combat.panelErrors) e.classIndex,
  }.where((index) => !known.contains(index)).toList();
}
