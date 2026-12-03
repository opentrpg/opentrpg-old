import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/data/models.dart' show SpellDetail;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/action_type.dart';
import '../../../ui/rule_icons.dart';
import '../../../ui/spell_category.dart';
import '../../domain/spell_combat.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'spell_row_casting.dart';
import 'spell_row_channel.dart';
import 'spell_row_data.dart';
import 'spell_row_facts.dart';
import 'spell_row_rolls.dart';
import 'slot_trigger_prompt.dart';

class SpellRow extends ConsumerStatefulWidget {
  const SpellRow({
    super.key,
    required this.character,
    required this.spell,
    required this.detail,
    required this.canEdit,
    this.castable = true,
    this.showRolls = true,
  });

  final CharacterDetail character;
  final CharacterSpell spell;
  final SpellDetail detail;
  final bool canEdit;
  final bool castable;
  final bool showRolls;

  @override
  ConsumerState<SpellRow> createState() => _SpellRowState();
}

class _SpellRowState extends ConsumerState<SpellRow>
    with SpellRowData, SpellRowRolls, SpellRowCasting, SpellRowFacts {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final d = spellDetail;
    final casting = castingInfo;
    final damage = damageText;
    final heal = healText;
    final levels = levelOptions;
    final rolls = widget.showRolls;
    final facts = rolls ? spellFacts(casting) : const <Widget>[];
    final timing = ActionKind.fromCastingTime(d.castingTime);
    final missing = [
      for (final r in widget.spell.requirements)
        if (!r.isMet) r,
    ];
    final trigger = d.trigger ?? widget.spell.trigger;
    final about = [
      if (!widget.castable && missing.isEmpty) l.spellsNotPrepared,
      ...spellRowMeasures(d),
      if ((d.concentration || widget.spell.concentration) && !spellDurationNamesConcentration(d))
        l.spellsConcentration,
      if (d.ritual || widget.spell.ritual || d.ritualForClasses.contains(widget.spell.classIndex))
        l.spellsRitual,
    ].where((e) => e.isNotEmpty).join(' · ');
    final small = theme.textTheme.bodySmall;
    final channel = spellChannelNames(widget.character, d);
    final offerRitual =
        !rolls &&
        isRitualSpell &&
        !ritualOnly &&
        useResource == null &&
        (widget.castable || widget.spell.classIndex == 'wizard');

    return CombatActionRow(
      icon: schoolIcon(d.school) ?? AppIcons.spellbook,
      iconColor: context.tokens.arcane,
      title: d.name,
      actionKind: d.castingTime == null ? null : timing.kind,
      actionLabel: d.castingTime == null ? null : timing.label,
      cost: costLabel(l),
      costKey: Key('spell-cost-$spellIndex'),
      badge: SpellCategoryIcon(widget.spell.category ?? d.category),
      info: DetailInfoButton(
        key: Key('detail-spell-$spellIndex'),
        onPressed: () => openSpellDetail(context, spellIndex),
      ),
      action: castButton(),
      details: [
        if (trigger != null) TriggerLine(trigger, key: Key('spell-trigger-$spellIndex')),
        if (missing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: RequirementChips(
              missing,
              keyPrefix: 'spell-requirement-$spellIndex',
              gm: context.l5e.gameMasterShort,
            ),
          ),
        if (about.isNotEmpty) Text(about, key: Key('spell-about-$spellIndex'), style: small),
        if (facts.isNotEmpty)
          Wrap(
            key: Key('spell-facts-$spellIndex'),
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: facts,
          )
        else if (rolls && d.description.isNotEmpty)
          ClampedDescription(
            d.description.first,
            fullText: d.description.join('\n\n'),
            title: d.name,
            textKey: Key('spell-summary-$spellIndex'),
          ),
        if (rolls && d.dcAbility != null) saveTriggers(damage),
        if (d.level > 0 && withHitPoints && levels.isNotEmpty && widget.castable)
          Text(
            l.spellsHitPointCost(castLevelNow, hitPointCastCost(castingInfo!, castLevelNow)),
            key: Key('spell-hp-cost-$spellIndex'),
            style: small,
          ),
        if (d.level > 0 && levels.length > 1 && widget.castable)
          Row(
            children: [
              Text(l.spellsCastAtLevel, style: theme.textTheme.bodyMedium),
              const SizedBox(width: 12),
              DropdownButton<int>(
                style: controlTextStyle(context),
                key: Key('spell-level-$spellIndex'),
                value: castLevelNow,
                isDense: true,
                items: [
                  for (final option in levels)
                    DropdownMenuItem(value: option, child: Text('$option')),
                ],
                onChanged: (value) => setState(() => chosenLevel = value),
              ),
            ],
          ),
        if (spentSlotLevel case final level?)
          SlotTriggerPrompt(
            character: widget.character,
            slotLevel: level,
            canEdit: widget.canEdit,
            onDismiss: () => setState(() => spentSlotLevel = null),
          ),
      ],
      actions: [
        if (channel.isNotEmpty) SpellChannelToggle(spellIndex: spellIndex, names: channel),
        if (rolls && d.attackType != null)
          FilledButton.icon(
            key: Key('spell-attack-$spellIndex'),
            onPressed: rollSpellAttack,
            onLongPress: chooseSpellAttackMode,
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.spellsRollAttack),
          ),
        if (rolls && damage != null)
          FilterChip(
            key: Key('spell-crit-$spellIndex'),
            label: Text(l.spellsCritical),
            selected: isCritical,
            onSelected: (value) => setState(() => isCritical = value),
          ),
        if (rolls && damage != null)
          FilledButton.tonalIcon(
            key: Key('spell-damage-$spellIndex'),
            style: tonalButtonStyle(context),
            onPressed: rollSpellDamage,
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.spellsRollDamage),
          ),
        if (rolls && heal != null)
          FilledButton.tonalIcon(
            key: Key('spell-heal-$spellIndex'),
            style: tonalButtonStyle(context),
            onPressed: rollSpellHeal,
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.spellsRollHeal),
          ),
        if (offerRitual)
          OutlinedButton(
            key: Key('spell-ritual-$spellIndex'),
            onPressed: widget.canEdit ? () => castSpell(asRitual: true) : null,
            child: Text(l.spellsAsRitual),
          ),
      ],
    );
  }
}
