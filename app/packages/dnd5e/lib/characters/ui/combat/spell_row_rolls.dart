import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../skill_rolls.dart' show pickAdvantageMode;
import 'spell_row.dart';
import 'spell_row_data.dart';
import 'spells_section.dart';
import '../../../dice/d20_rolls.dart';

mixin SpellRowRolls on ConsumerState<SpellRow>, SpellRowData {
  Future<void> rollSpellAttack([AdvantageMode mode = AdvantageMode.normal]) async {
    final criticalRange = castingInfo?.criticalRange ?? 20;
    final l = context.l5e;
    await rollAndShow(
      context,
      d20Expression(attackBonus, mode: mode),
      label: l.spellsAttackLabel(spellDetail.name),
      rollContext: RollContext(
        kind: Dnd5eRollKind.attack,
        system: {Dnd5eRollSystem.criticalRange: criticalRange},
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() => isCritical = isNaturalCritical(result, criticalRange));
      },
    );
  }

  Future<void> chooseSpellAttackMode() async {
    final mode = await pickAdvantageMode(context, context.l5e.spellsAttackLabel(spellDetail.name));
    if (mode == null || !mounted) return;
    await rollSpellAttack(mode);
  }

  Future<void> rollSpellDamage() async {
    final expression = damageText;
    if (expression == null) return;
    await rollAndShow(
      context,
      expression,
      label: context.l5e.spellsDamageLabel(
        spellDetail.level == 0
            ? (isCritical ? 'critical' : 'plain')
            : (isCritical ? 'both' : 'level'),
        spellDetail.name,
        castLevelNow,
      ),
    );
  }

  Future<void> rollSpellHeal() async {
    final expression = healText;
    if (expression == null) return;
    await rollAndShow(
      context,
      expression,
      label: context.l5e.spellsHealLabel(
        spellDetail.level == 0 ? 'plain' : 'level',
        spellDetail.name,
        castLevelNow,
      ),
    );
  }
}
