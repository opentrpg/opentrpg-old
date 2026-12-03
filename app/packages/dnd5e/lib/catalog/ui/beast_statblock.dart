import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../characters/domain/character_format.dart' show sizeLabel, skillLabel;
import '../../i18n/glossary.dart' show damageDefenseLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/measure_format.dart';
import '../data/beast_models.dart';
import '../domain/catalog_format.dart';
import 'beast_actions.dart';
import 'beast_labels.dart';
import 'detail_widgets.dart';

class BeastStatblock extends StatelessWidget {
  const BeastStatblock({
    super.key,
    required this.beast,
    this.shrinkWrap = false,
    this.inSheet = false,
  });

  final Beast beast;
  final bool shrinkWrap;
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final b = beast;
    final children = <Widget>[
      OriginalName(shown: b.displayName, original: b.originalName),
      Align(alignment: Alignment.centerLeft, child: SourceChip(b.source)),
      ProvenanceLine(b.provenance),
      if (!inSheet)
        Text(
          [
            if (b.size.isNotEmpty) sizeLabel(b.size),
            creatureKindLabel(b),
            if (b.alignment.isNotEmpty) b.alignment,
          ].join(' · '),
          key: const Key('beast-type'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      FactRow(l.catalogBeastChallenge, l.catalogBeastChallengeValue(b.challengeRatingText, b.xp)),
      if (!inSheet) ...[
        FactRow(
          l.catalogArmorClass,
          b.armorClassType == 'natural'
              ? l.catalogBeastNaturalArmor(b.armorClass)
              : '${b.armorClass}',
        ),
        FactRow(
          l.catalogBeastHitPoints,
          b.hitPointsRoll == null ? '${b.hitPoints}' : '${b.hitPoints} (${b.hitPointsRoll})',
        ),
      ],
      if (!inSheet || b.speeds.keys.any((mode) => mode != 'walk'))
        FactRow(l.catalogSpeed, formatBeastSpeeds(l, b.speeds, b.speedTags)),
      const SizedBox(height: 8),
      BeastAbilityRow(abilities: b.abilities),
      const SizedBox(height: 8),
      if (b.savingThrows.isNotEmpty)
        FactRow(
          l.catalogSavingThrows,
          [
            for (final e in b.savingThrows.entries)
              '${abilityLabel(l, e.key)} ${signedNumber(e.value)}',
          ].join(', '),
        ),
      if (b.skills.isNotEmpty)
        FactRow(
          l.catalogSkills,
          [for (final e in b.skills.entries) '${skillLabel(l, e.key)} ${signedNumber(e.value)}']
              .join(', '),
        ),
      if (b.damageVulnerabilities.isNotEmpty)
        FactRow(l.catalogBeastVulnerabilities, b.damageVulnerabilities.map(damageDefenseLabel).join(', ')),
      if (b.damageResistances.isNotEmpty)
        FactRow(l.catalogBeastResistances, b.damageResistances.map(damageDefenseLabel).join(', ')),
      if (b.damageImmunities.isNotEmpty)
        FactRow(l.catalogBeastDamageImmunities, b.damageImmunities.map(damageDefenseLabel).join(', ')),
      if (b.conditionImmunities.isNotEmpty)
        FactRow(l.catalogBeastConditionImmunities, b.conditionImmunities.join(', ')),
      FactRow(
        l.catalogBeastSenses,
        [
          for (final e in b.senses.entries) '${senseLabel(l, e.key)} ${convertMeasures(e.value)}',
          l.catalogBeastPassivePerception(b.passivePerception),
        ].join(', '),
      ),
      if (b.traits.isNotEmpty) ...[
        SectionHeader.flush(l.catalogTraits),
        for (final t in b.traits)
          ExpandableEntry(
            key: Key('beast-trait-${t.name}'),
            title: beastNameWithUsage(l, context.l10n, t.name, t.usage),
            originalTitle: t.originalName,
            subtitle: t.save == null
                ? null
                : l.catalogBeastSaveDc(t.save!.dc, abilityLabel(l, t.save!.ability)),
            description: [t.description],
          ),
      ],
      if (b.actions.isNotEmpty) ...[
        SectionHeader.flush(l.catalogBeastActions),
        for (final (i, a) in b.actions.indexed) BeastActionCard(action: a, position: i),
      ],
      if (b.reactions.isNotEmpty) ...[
        SectionHeader.flush(l.catalogBeastReactions),
        for (final (i, a) in b.reactions.indexed)
          BeastActionCard(action: a, position: b.actions.length + i),
      ],
      if (b.legendaryActions.isNotEmpty) ...[
        SectionHeader.flush(l.catalogBeastLegendaryActions),
        for (final (i, a) in b.legendaryActions.indexed)
          BeastActionCard(action: a, position: b.actions.length + b.reactions.length + i),
      ],
      if (b.description != null) ...[
        SectionHeader.flush(l.catalogDescription),
        Paragraphs.text(b.description!),
        OriginalText(shown: [b.description!], original: b.original, field: 'description'),
      ],
      const SizedBox(height: 12),
      if (b.source == null || b.source == 'srd')
        Text(l.catalogBeastSrdNotice, style: Theme.of(context).textTheme.bodySmall),
    ];
    return shrinkWrap
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)
        : DetailList(children: children);
  }
}
