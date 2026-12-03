import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../dnd5e_routes.dart';
import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../domain/class_theme.dart';
import '../../../models.dart';
import '../../../../catalog/data/catalog_providers.dart' show rollTablesProvider;
import '../../../../catalog/data/models.dart' show RollTable;
import '../../../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton, openSpellDetail;
import '../../../../catalog/ui/roll_table_widgets.dart' show showRollTableSheet;
import '../combat_errors.dart';
import '../combat_rows.dart';
import '../concentration_flow.dart' show confirmReplaceConcentration;
import '../combat_support.dart';
import '../resources_section.dart' show regularSlots;
import '../panel/panel_context.dart';
import '../panel/panel_rows.dart';
import '../panel/panel_view.dart';
import 'class_action_runner_impl.dart';
import 'panel_uses.dart';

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
    spellInfo: (spell) => DetailInfoButton(
      key: Key('detail-spell-$spell'),
      onPressed: () => openSpellDetail(context, spell),
    ),
    preparedMax: character.sheet.spellcasting
        .where((s) => s.classIndex == classIndex)
        .firstOrNull
        ?.preparedMax,
    slots: regularSlots(character),
    openItem: (context, row, item) => switch (row.source) {
      PanelListSource.beasts => context.push(Dnd5eRoutes.beast(item.id)),
      PanelListSource.spellbook => openSpellDetail(context, item.id),
      PanelListSource.rollTables => _openRollTable(context, ref, data, item),
      _ => null,
    },
    uses: panelUsesByResource(data.rows),
    confirmConcentration: (context, spell) =>
        confirmReplaceConcentration(context, ref, character, spell),
  );

  Future<void> _openRollTable(
    BuildContext context,
    WidgetRef ref,
    PanelData data,
    PanelItem item,
  ) async {
    final subclass = data.subclassIndex ?? _subclassIndex();
    final List<RollTable> tables;
    try {
      tables = await ref.read(rollTablesProvider(subclass).future);
    } on Object catch (error) {
      if (context.mounted) showCombatMessage(context, describeCombatError(error));
      return;
    }
    if (!context.mounted) return;
    final found = tables.where((t) => t.key == item.id).firstOrNull;
    if (found == null) {
      showCombatMessage(context, context.l5e.panelRollTableMissing(item.name));
      return;
    }
    await showRollTableSheet(context, found);
  }
}

List<String> serverPanelClassesOf(CharacterDetail character) {
  final combat = character.combat;
  final known = [for (final c in character.classes) c.classIndex];
  return [
    for (final index in known)
      if (combat.serverPanelOf(index) != null || combat.panelErrorOf(index) != null) index,
    ...{
      for (final p in combat.panels) p.classIndex,
      for (final e in combat.panelErrors) e.classIndex,
    }.where((index) => !known.contains(index)),
  ];
}
