import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import '../character_tabs.dart' show titleFromSpellIndex;
import 'combat_support.dart';
import '../../../dice/d20_rolls.dart';

Future<String> concentrationSpellName(WidgetRef ref, String index) async {
  try {
    final info = await ref.read(spellInfoProvider(spellInfoKey([index])).future);
    return info[index]?.name ?? titleFromSpellIndex(index);
  } catch (_) {
    return titleFromSpellIndex(index);
  }
}

Future<void> resolveDamageOutcome(
  BuildContext context,
  WidgetRef ref,
  DamageOutcome outcome, {
  required String characterId,
  String? characterName,
  int? constitutionSave,
  void Function(String message)? report,
}) async {
  void tell(String message) =>
      report == null ? showCombatMessage(context, message) : report(message);
  final spellIndex = outcome.concentratingOn;
  if (spellIndex == null || !outcome.affectsConcentration) return;
  final spell = await concentrationSpellName(ref, spellIndex);
  if (!context.mounted) return;
  final l = context.l5e;
  final who = characterName == null ? '' : l.concentrationWho(characterName);

  final controller = ref.read(dnd5eCharacterControllerProvider(characterId).notifier);
  if (outcome.concentrationEnded) {
    controller.cue(AlertCue.concentration);
    tell('$who${l.concentrationLost(spell)}');
    return;
  }
  final dc = outcome.concentrationCheckDc;
  if (dc == null) return;
  final saveBonus =
      constitutionSave ??
      ref.read(characterControllerProvider(characterId)).value?.sheet.savingThrows['con']?.value;
  final answer = await showDialog<_ConcentrationAnswer>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      key: const Key('concentration-save-dialog'),
      title: Text(
        characterName == null ? l.concentrationTitle : l.concentrationTitleOf(characterName),
      ),
      content: Text(l.concentrationSavePrompt(dc, spell)),
      actions: [
        if (saveBonus != null)
          TextButton.icon(
            key: const Key('concentration-save-roll'),
            onPressed: () => Navigator.of(dialogContext).pop(_ConcentrationAnswer.roll),
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.concentrationSaveRoll),
          ),
        TextButton(
          key: const Key('concentration-save-no'),
          onPressed: () => Navigator.of(dialogContext).pop(_ConcentrationAnswer.failed),
          child: Text(l.concentrationNo),
        ),
        FilledButton(
          key: const Key('concentration-save-yes'),
          onPressed: () => Navigator.of(dialogContext).pop(_ConcentrationAnswer.passed),
          child: Text(l.concentrationYes),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  var passed = answer != _ConcentrationAnswer.failed;
  if (answer == _ConcentrationAnswer.roll && saveBonus != null) {
    final result = await rollAndShow(
      context,
      d20Expression(saveBonus),
      label: l.concentrationSaveLabel(dc),
    );
    if (result == null || !context.mounted) return;
    passed = result.total >= dc;
    if (passed) {
      tell('$who${l.concentrationHeld(result.total, dc, spell)}');
      return;
    }
  }
  if (passed) return;
  final keepAlive = ref.listenManual(characterControllerProvider(characterId), (_, _) {});
  try {
    final done = await runCombat(context, () => controller.setConcentration(null));
    if (!done) return;
    controller.cue(AlertCue.concentration);
    tell('$who${l.concentrationLost(spell)}');
  } finally {
    keepAlive.close();
  }
}

enum _ConcentrationAnswer { passed, failed, roll }

Future<bool> confirmReplaceConcentration(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  String newSpellIndex,
) async {
  final current = character.concentratingOnSpellIndex;
  if (current == null || current == newSpellIndex) return true;
  final name = await concentrationSpellName(ref, current);
  if (!context.mounted) return false;
  final l = context.l5e;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('concentration-replace-dialog'),
      title: Text(l.concentrationReplaceTitle),
      content: Text(l.concentrationReplaceBody(name)),
      actions: [
        TextButton(
          key: const Key('concentration-replace-cancel'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l.concentrationCancel),
        ),
        FilledButton(
          key: const Key('concentration-replace-confirm'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l.concentrationContinue),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
