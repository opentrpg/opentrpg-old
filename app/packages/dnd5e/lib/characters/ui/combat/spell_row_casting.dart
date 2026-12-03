import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'concentration_flow.dart' show confirmReplaceConcentration;
import 'resources_section.dart' show pactSlotsOf, regularSlots;
import 'spell_row.dart';
import 'spell_row_data.dart';
import 'spells_section.dart';

mixin SpellRowCasting on ConsumerState<SpellRow>, SpellRowData {
  Future<void> castSpell({bool asRitual = false}) async {
    final l = context.l5e;
    final use = useResource;
    final level = castLevelNow;
    final ritual = asRitual || (ritualOnly && use == null);
    if (!ritual && !atWill && use == null && !withHitPoints) {
      final regular = regularSlots(widget.character).where((s) => s.level == level).firstOrNull;
      final pact = pactSlotsOf(widget.character);
      final hasSlot =
          (regular != null && regular.used < regular.max) ||
          (pact != null && pact.level == level && pact.used < pact.max);
      if (!hasSlot) {
        showCombatMessage(context, l.spellsNoSlots(level));
        return;
      }
    }
    final name = spellDetail.name;
    final concentration = spellDetail.concentration;
    if (concentration &&
        !await confirmReplaceConcentration(context, ref, widget.character, spellIndex)) {
      return;
    }
    if (!mounted) return;
    final controller = ref.read(dnd5eCharacterControllerProvider(widget.character.id).notifier);
    SpellCastResult? result;
    final cast = await runCombat(context, () async {
      result = await controller.castSpell(
        spellIndex,
        classIndex: widget.spell.classIndex,
        level: ritual ? null : level,
        ritual: ritual,
      );
    });
    final done = result;
    if (!cast || done == null || !mounted) return;
    if (concentration) {
      final concentrated = await runCombat(context, () => controller.setConcentration(spellIndex));
      if (!concentrated || !mounted) return;
    }
    if (done.cost == SpellCastCost.ritual) {
      final marked = await runCombat(context, () => controller.markRitual(spellIndex, name));
      if (!marked || !mounted) return;
    }
    final duration = spellDetail.duration?.toLowerCase();
    if (concentration || (duration != null && !duration.startsWith('instantaneous'))) {
      controller.cue(AlertCue.activation);
    }
    final slotLevel = done.slotLevel ?? level;
    final message = switch (done.cost) {
      SpellCastCost.use => l.spellsCastUse(name, done.usesLeft ?? 0),
      SpellCastCost.hitPoints => l.spellsCastHitPoints(name, level, done.hitPointsLost ?? 0),
      SpellCastCost.ritual => l.spellsCastRitual(name),
      SpellCastCost.cantrip => l.spellsCastCantrip(name),
      SpellCastCost.atWill => l.spellsCastAtWill(name),
      SpellCastCost.slot || SpellCastCost.pactSlot =>
        concentration ? l.spellsCastSlot(slotLevel) : l.spellsCastSlotNamed(slotLevel, name),
    };
    showCombatMessage(
      context,
      concentration ? l.spellsCastConcentrating(message, name) : l.spellsCastDone(message),
    );
    final slot = done.cost == SpellCastCost.slot || done.cost == SpellCastCost.pactSlot;
    if (slot && level >= 1) setState(() => spentSlotLevel = slotLevel);
  }

  Future<void> concentrateOnSpell() async {
    if (!await confirmReplaceConcentration(context, ref, widget.character, spellIndex)) return;
    if (!mounted) return;
    final l = context.l5e;
    await runCombat(
      context,
      () => ref
          .read(dnd5eCharacterControllerProvider(widget.character.id).notifier)
          .setConcentration(spellIndex),
      success: l.spellsConcentrating(spellDetail.name),
    );
  }
}
