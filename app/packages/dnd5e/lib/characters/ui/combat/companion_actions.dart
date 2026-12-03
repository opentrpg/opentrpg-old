import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'companion_choices_dialog.dart';
import 'companion_name_dialog.dart';
import 'companion_picker_page.dart';

Dnd5eCharacterController companionController(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

typedef CompanionPick = ({String index, String name});

Future<CompanionPick?> _pickCreature(
  BuildContext context,
  CompanionFeature feature, {
  double? budgetLeft,
}) => Navigator.of(context).push<CompanionPick>(
  MaterialPageRoute(
    builder: (_) => CompanionPickerPage(feature: feature, budgetLeft: budgetLeft),
  ),
);

Future<CompanionChoices?> _askChoices(
  BuildContext context,
  CompanionFeature feature, {
  CharacterCompanion? current,
}) async {
  if (!feature.asksChoices) return (ability: null, archetype: null);
  return showDialog<CompanionChoices>(
    context: context,
    builder: (_) => CompanionChoicesDialog(
      feature: feature,
      ability: current?.ability,
      archetype: current?.archetype,
    ),
  );
}

Future<void> addCompanion(BuildContext context, WidgetRef ref, CharacterDetail character) async {
  final feature = character.companionFeature;
  if (feature == null) return;
  final l = context.l5e;
  final creature = await _pickCreature(
    context,
    feature,
    budgetLeft: feature.budgetLeft(character.companions),
  );
  if (creature == null || !context.mounted) return;
  final name = await showDialog<String>(
    context: context,
    builder: (_) => CompanionNameDialog(initial: creature.name, beastName: creature.name),
  );
  if (name == null || !context.mounted) return;
  final choices = await _askChoices(context, feature);
  if (choices == null || !context.mounted) return;
  await runCombat(
    context,
    () => companionController(ref, character).addCompanion(
      beastIndex: creature.index,
      name: name,
      ability: choices.ability,
      archetype: choices.archetype,
    ),
    success: l.companionJoined(name),
  );
}

Future<void> chooseCompanion(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character, {
  CharacterCompanion? current,
}) async {
  final feature = character.companionFeature;
  if (feature == null) return;
  final l = context.l5e;
  final others = [
    for (final c in character.companions)
      if (c.id != current?.id) c,
  ];
  final beast = await _pickCreature(
    context,
    feature,
    budgetLeft: current == null && character.companions.isEmpty
        ? feature.challengeBudget
        : feature.budgetLeft(others),
  );
  if (beast == null || !context.mounted) return;
  final existing = current ?? character.companion;
  final name = await showDialog<String>(
    context: context,
    builder: (_) =>
        CompanionNameDialog(initial: existing?.name ?? beast.name, beastName: beast.name),
  );
  if (name == null || !context.mounted) return;
  final choices = await _askChoices(context, feature, current: existing);
  if (choices == null || !context.mounted) return;
  SheetSaveResult? result;
  final done = await runCombat(context, () async {
    result = await companionController(ref, character).setCompanion(
      beastIndex: beast.index,
      name: name,
      companionId: current?.id,
      ability: choices.ability,
      archetype: choices.archetype,
    );
  });
  if (!done || !context.mounted) return;
  showCombatMessage(context, switch (result) {
    PendingApproval() => l.companionSentToDm,
    _ => l.companionNowYours(beast.name),
  });
}
