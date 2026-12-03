import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../catalog/data/models.dart' show SpellDetail;
import '../../../i18n/glossary.dart' show spellMeasureLabel;
import '../../../ui/measure_format.dart' show convertMeasures;
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';
import '../../domain/spell_combat.dart';
import '../../models.dart';
import 'resources_section.dart' show pactSlotsOf, regularSlots, resourcesOf;
import 'spell_row.dart';
import 'spells_section.dart';

mixin SpellRowData on ConsumerState<SpellRow> {
  bool isCritical = false;

  int? chosenLevel;

  int? spentSlotLevel;

  SpellDetail get spellDetail => widget.detail;
  String get spellIndex => spellDetail.index;

  bool get withHitPoints {
    final casting = castingInfo;
    return casting != null &&
        casting.castsWithHitPoints &&
        casting.classIndex == widget.spell.classIndex;
  }

  bool get ritualOnly {
    final casting = castingInfo;
    if (casting != null && casting.ritualsOnly && casting.classIndex == widget.spell.classIndex) {
      return true;
    }
    final classIndex = widget.spell.classIndex;
    return isRitualSpell &&
        useResource == null &&
        widget.character.classes.any((c) => c.classIndex == classIndex) &&
        !widget.character.sheet.spellcasting.any((s) => s.classIndex == classIndex);
  }

  CharacterResource? get useResource {
    final key = '${widget.spell.classIndex}.$spellIndex';
    for (final r in resourcesOf(widget.character)) {
      if (r.key == key && r.max > 0) return r;
    }
    return null;
  }

  bool get atWill => widget.spell.atWill;

  List<int> get levelOptions => atWill || ritualOnly || useResource != null
      ? [spellDetail.level]
      : withHitPoints
      ? hitPointCastLevels(spellDetail.level, castingInfo!)
      : castLevels(
          spellDetail.level,
          regularSlots(widget.character),
          pactSlotsOf(widget.character),
        );

  int get castLevelNow {
    final levels = levelOptions;
    final chosen = chosenLevel;
    return chosen != null && levels.contains(chosen) ? chosen : levels.first;
  }

  Spellcasting? get castingInfo => spellcastingFor(widget.character, widget.spell);

  int get abilityModifier {
    final ability = castingInfo?.ability;
    if (ability == null || ability.isEmpty) return 0;
    return widget.character.sheet.abilities[abilityKeyOf(ability)]?.modifier ?? 0;
  }

  int get attackBonus {
    final casting = castingInfo;
    if (casting == null) return 0;
    return spellDetail.level == 0
        ? casting.cantripAttackBonus ?? casting.attackBonus
        : casting.attackBonus;
  }

  String? get damageText => spellDamageExpression(
    spellDetail,
    castLevel: castLevelNow,
    characterLevel: widget.character.totalLevel,
    critical: isCritical,
  );

  String? get healText =>
      spellHealExpression(spellDetail, castLevel: castLevelNow, modifier: abilityModifier);

  String costLabel(Dnd5eLocalizations l) {
    if (spellDetail.level == 0) return l.spellsCostCantrip;
    if (atWill) return l.spellsCostAtWill;
    if (useResource case final use?) {
      return l.spellsCostUse(use.max, use.rechargePhrase(context.l10n));
    }
    if (ritualOnly) return l.spellsCostRitual;
    if (withHitPoints) return l.spellsCostHitPoints(hitPointCastCost(castingInfo!, castLevelNow));
    return l.spellsCostSlot(castLevelNow);
  }

  bool get isRitualSpell =>
      spellDetail.level > 0 &&
      (spellDetail.ritual || spellDetail.ritualForClasses.contains(widget.spell.classIndex));
}

List<String> spellRowMeasures(SpellDetail d) => [
  if (d.range case final range?) convertMeasures(spellMeasureLabel(range)),
  if (d.duration case final duration?) spellMeasureLabel(duration),
];

bool spellDurationNamesConcentration(SpellDetail d) =>
    d.duration?.trim().toLowerCase().startsWith('concentration') ?? false;
