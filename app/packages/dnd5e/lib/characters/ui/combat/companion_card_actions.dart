import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'companion_actions.dart';
import 'companion_card.dart';
import 'companion_name_dialog.dart';

enum CompanionAction { rename, change, remove }

mixin CompanionCardActions on ConsumerState<CompanionCard> {
  final amount = TextEditingController(text: '1');

  int? readAmount() {
    final value = int.tryParse(amount.text.trim());
    if (value == null || value < 1) {
      showCombatMessage(context, context.l5e.companionAmountInvalid);
      return null;
    }
    return value;
  }

  Future<void> track(int sign) async {
    final amount = readAmount();
    if (amount == null) return;
    await runCombat(
      context,
      () => companionController(
        ref,
        widget.character,
      ).trackCompanionHp(delta: sign * amount, companionId: companionId),
    );
  }

  String? get companionId =>
      widget.character.companions.length > 1 ||
          (widget.character.companionFeature?.maxCount ?? 1) > 1
      ? widget.companion.id
      : null;

  bool get canRemove => widget.isDm || companionId != null;

  Future<void> menu(CompanionAction action) async {
    final l = context.l5e;
    final c = widget.character;
    switch (action) {
      case CompanionAction.change:
        await chooseCompanion(
          context,
          ref,
          c,
          current: companionId == null ? null : widget.companion,
        );
      case CompanionAction.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (_) => CompanionNameDialog(initial: widget.companion.name),
        );
        if (name == null || name == widget.companion.name || !mounted) return;
        await runCombat(
          context,
          () => companionController(ref, c).setCompanion(
            beastIndex: widget.companion.beastIndex,
            name: name,
            companionId: companionId,
            ability: widget.companion.ability,
            archetype: widget.companion.archetype,
          ),
          success: l.companionRenamed,
        );
      case CompanionAction.remove:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.companionRemoveTitle),
            content: Text(l.companionRemoveBody(widget.companion.name, c.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l.companionCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l.companionRemove),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        await runCombat(
          context,
          () => companionController(ref, c).deleteCompanion(companionId: companionId),
          success: l.companionRemoved,
        );
    }
  }
}
