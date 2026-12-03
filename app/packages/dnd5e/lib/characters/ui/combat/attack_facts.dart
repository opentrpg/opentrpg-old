import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/rule_icon_widgets.dart';
import '../../domain/character_format.dart';
import '../../models.dart';
import 'combat_support.dart';

class AttackFacts extends StatelessWidget {
  const AttackFacts({super.key, required this.index, required this.attack});

  final int index;
  final CombatAttack attack;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final a = attack;
    final small = Theme.of(context).textTheme.bodySmall;
    final details = [
      if (a.range != null) l.attacksRange(a.range!),
      for (final p in a.properties)
        localizedTerm(GlossaryGroup.weaponProperties, p, capitalize: true),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.isNotEmpty) Text(details, style: small),
        if (a.notes != null)
          Text(
            a.natural ? l.attacksNaturalWeapon(a.notes!) : a.notes!,
            key: Key('attack-notes-$index'),
            style: small,
          ),
        if (a.criticalRange < 20)
          Text(
            [
              l.attacksCriticalRange(a.criticalRange),
              if (a.criticalRangeSource != null) a.criticalRangeSource!,
            ].join(' · '),
            key: Key('attack-crit-range-$index'),
            style: small,
          ),
      ],
    );
  }
}

class AttackDamageValue extends StatelessWidget {
  const AttackDamageValue({
    super.key,
    required this.index,
    required this.attack,
    required this.name,
  });

  final int index;
  final CombatAttack attack;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final a = attack;
    return WithGlyph(
      glyph: damageTypeGlyph(a.damageType),
      child: StatValue(
        statKey: 'attack.$index.damage',
        textKey: Key('attack-damage-text-$index'),
        title: l.attacksDamageTitle(name),
        text: a.damage.isEmpty ? l.attacksNoDamage : damageWithTypeLabel(a.damage, a.damageType),
        totalText: a.damageBreakdown == null ? null : formatModifier(a.damageBreakdown!.total),
        breakdown: a.damage.isEmpty ? null : a.damageBreakdown,
        style: numericStyle(Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}
