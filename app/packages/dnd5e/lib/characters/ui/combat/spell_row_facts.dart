import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';
import '../../domain/spell_combat.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'spell_row.dart';
import 'spell_row_casting.dart';
import 'spell_row_data.dart';
import 'spells_section.dart';
import 'trigger_chips.dart';
import '../../../ui/rule_icon_widgets.dart';

mixin SpellRowFacts on ConsumerState<SpellRow>, SpellRowData, SpellRowCasting {
  String attackLabel(Dnd5eLocalizations l) => switch (spellDetail.attackType) {
    'ranged' => l.spellsAttackRanged,
    'melee' => l.spellsAttackMelee,
    _ => l.spellsAttack,
  };

  Widget saveTriggers(String? damage) => TriggerChips(
    triggers: [
      for (final t in widget.character.sheet.triggers)
        if (t.onSpellSaves) t,
    ],
    keyPrefix: 'spell-$spellIndex',
    name: spellDetail.name,
    damage: damage,
  );

  String? get damageTypeText {
    final type = spellDetail.damageType;
    if (type == null || type.isEmpty) return null;
    return type.split(' + ').map(damageTypeLabel).join(' + ');
  }

  Widget factRow(String label, Widget value) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(width: 2),
        value,
      ],
    );
  }

  List<Widget> spellFacts(Spellcasting? casting) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final d = spellDetail;
    final c = widget.character;
    final style = numericStyle(theme.textTheme.bodyLarge);
    final breakdowns = c.sheet.breakdowns;
    final level = castLevelNow;
    final source = spellDamageSource(d, castLevel: level, characterLevel: c.totalLevel);
    final damage = damageText;
    final damageType = damageTypeText;
    final healFormula = scaledValue(d.healAtSlotLevel, level);
    final heal = healText;
    final modifier = abilityModifier;
    final ability = casting?.ability ?? '';
    final cantrip = d.level == 0;
    final cantripDc = cantrip ? casting?.cantripSaveDc : null;
    final saveDc = cantripDc ?? casting?.saveDc ?? 0;
    final dcKey = 'spellSaveDc.${casting?.classIndex}${cantripDc != null ? '.cantrip' : ''}';
    final attackKey =
        'spellAttackBonus.${casting?.classIndex}${cantrip && casting?.cantripAttackBonus != null ? '.cantrip' : ''}';
    return [
      if (d.attackType != null && casting != null)
        factRow(
          attackLabel(l),
          StatValue(
            statKey: 'spell.$spellIndex.attack',
            title: l.spellsAttackSpell(d.name),
            text: formatModifier(attackBonus),
            breakdown: breakdowns[attackKey],
            style: style,
          ),
        ),
      if (d.dcAbility != null)
        casting == null
            ? Text(l.spellsSaveOf(abilityName(l, d.dcAbility!)), style: theme.textTheme.bodyMedium)
            : factRow(
                l.spellsSave,
                StatValue(
                  statKey: 'spell.$spellIndex.dc',
                  title: l.spellsSaveDcTitle(d.name),
                  text: l.spellsSaveDcAbility(saveDc, abilityName(l, d.dcAbility!)),
                  totalText: l.spellsSaveDc(saveDc),
                  breakdown: breakdowns[dcKey],
                  style: style,
                ),
              ),
      if (source != null)
        factRow(
          l.spellsDamage,
          WithGlyph(
            glyph: damageTypeGlyph(spellDetail.damageType),
            child: StatValue(
              statKey: 'spell.$spellIndex.damage',
              title: l.spellsDamageTitle(d.name),
              text: [source.dice.replaceAll(RegExp(r'\s+'), ''), ?damageType].join(' '),
              totalText: [damage ?? source.dice, ?damageType].join(' '),
              lines: [
                source.byCharacterLevel
                    ? l.spellsTableCharacterLevel(c.totalLevel, source.dice)
                    : l.spellsTableLevel(level, source.dice),
                if (isCritical && damage != null) l.spellsCriticalDoubled(damage),
                l.spellsNoAbilityModifier,
              ],
              style: style,
            ),
          ),
        ),
      if (heal != null && healFormula != null)
        factRow(
          l.spellsHeal,
          StatValue(
            statKey: 'spell.$spellIndex.heal',
            title: l.spellsHealTitle(d.name),
            text: heal,
            lines: [l.spellsTableLevel(level, healFormula)],
            breakdown: ValueBreakdown(
              total: modifier,
              parts: [
                if (healFormula.toUpperCase().contains('MOD'))
                  BreakdownPart(
                    source: 'ability',
                    label: ability.isEmpty
                        ? l.spellsAbilityModifier
                        : l.spellsAbilityModifierOf(abilityName(l, ability)),
                    value: modifier,
                  ),
              ],
            ),
            style: style,
          ),
        ),
    ];
  }

  Widget? castButton() {
    final l = context.l5e;
    final d = spellDetail;
    if (d.level == 0) {
      if (!d.concentration) return null;
      final concentrating = widget.character.concentratingOnSpellIndex == spellIndex;
      return OutlinedButton(
        key: Key('spell-concentrate-$spellIndex'),
        onPressed: widget.canEdit && !concentrating ? concentrateOnSpell : null,
        child: Text(concentrating ? l.spellsConcentrated : l.spellsConcentrate),
      );
    }
    if (!widget.castable) return null;
    final use = useResource;
    if (use != null && use.used >= use.max) {
      return OutlinedButton(
        key: Key('spell-spend-$spellIndex'),
        onPressed: null,
        child: Text(
          l.spellsNoUsesUntil(use.rechargePhrase(context.l10n)),
          maxLines: 2,
          textAlign: TextAlign.center,
        ),
      );
    }
    return FilledButton.tonal(
      key: Key('spell-spend-$spellIndex'),
      style: tonalButtonStyle(context),
      onPressed: widget.canEdit ? castSpell : null,
      child: Text(
        ritualOnly && use == null ? l.spellsCastAsRitual : l.spellsCast,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
