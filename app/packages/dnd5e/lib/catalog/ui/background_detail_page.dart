import 'package:material_ui/material_ui.dart';

import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../characters/domain/character_format.dart' show skillLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';
import 'table_entry_tags.dart';

String _choiceLabel(Dnd5eLocalizations l, String kind, int? languagesToChoose) => switch (kind) {
  'abilityBonuses' => l.catalogAbilityBonuses,
  'skills' => l.catalogSkills,
  'languages' =>
    languagesToChoose != null && languagesToChoose > 0
        ? l.catalogBackgroundLanguagesChoose(languagesToChoose)
        : l.catalogLanguages,
  'tools' => l.catalogBackgroundChoiceTools,
  'cantrip' => l.catalogBackgroundChoiceCantrip,
  'feats' => l.catalogBackgroundChoiceFeats,
  'traitOptions' => l.catalogBackgroundChoiceTraitOptions,
  _ => kind,
};

String _skillOf(Dnd5eLocalizations l, String name) =>
    skillLabel(l, name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-'), name);

class BackgroundDetailPage extends StatelessWidget {
  const BackgroundDetailPage({super.key, required this.background});

  final Background background;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final b = background;
    final personality = b.personality;
    final choices = [
      for (final kind in b.choices.kinds) _choiceLabel(l, kind, b.choices.languagesToChoose),
    ];
    String fixedNames(List<GrantGroupSpec> groups) =>
        [for (final g in groups) ...g.fixed.map((f) => f.name)].join(', ');
    final fixedSkills = [
      for (final g in b.choices.skills) ...g.fixed.map((f) => _skillOf(l, f.index)),
    ];
    final fixedTools = fixedNames(b.choices.tools);
    final fixedLanguages = fixedNames(b.choices.languages);
    return Scaffold(
      appBar: AppBar(title: Text(b.displayName)),
      body: DetailList(
        key: Key('background-detail-${b.index}'),
        children: [
          OriginalName(shown: b.displayName, original: b.originalName),
          if (b.source != null) Align(alignment: Alignment.centerLeft, child: SourceChip(b.source)),
          ProvenanceLine(b.provenance),
          if (fixedSkills.isNotEmpty) FactRow(l.catalogSkills, fixedSkills.join(', ')),
          if (fixedTools.isNotEmpty) FactRow(l.catalogBackgroundChoiceTools, fixedTools),
          if (fixedLanguages.isNotEmpty) FactRow(l.catalogLanguages, fixedLanguages),
          RichFactRow(l.catalogBackgroundEquipment, b.startingEquipmentText),
          if (choices.isNotEmpty) FactRow(l.catalogBackgroundChoices, choices.join(', ')),
          if ((b.featureName ?? '').isNotEmpty || b.featureDescription.isNotEmpty) ...[
            SectionHeader.flush(l.catalogBackgroundFeature),
            ExpandableEntry(
              title: (b.featureName ?? '').isEmpty
                  ? l.catalogBackgroundFeatureFallback
                  : b.featureName!,
              originalTitle: b.original?.text('featureName'),
              description: b.featureDescription,
            ),
            OriginalText(
              shown: b.featureDescription,
              original: b.original,
              field: 'featureDescription',
            ),
          ],
          for (final table in b.optionalTables)
            if (table.entries.isNotEmpty) ...[
              SectionHeader.flush(table.name),
              if (table.originalName case final original?)
                OriginalName(shown: table.name, original: original),
              _Numbered(table.entries, keyPrefix: 'background-table-${table.key}'),
            ],
          if (personality != null) ...[
            if (personality.traits.isNotEmpty) ...[
              SectionHeader.flush(l.catalogBackgroundPersonalityTraits),
              _Numbered(personality.traits, keyPrefix: 'background-traits'),
            ],
            if (personality.ideals.isNotEmpty) ...[
              SectionHeader.flush(l.catalogBackgroundIdeals),
              _Numbered(personality.ideals, keyPrefix: 'background-ideals'),
            ],
            if (personality.bonds.isNotEmpty) ...[
              SectionHeader.flush(l.catalogBackgroundBonds),
              _Numbered(personality.bonds, keyPrefix: 'background-bonds'),
            ],
            if (personality.flaws.isNotEmpty) ...[
              SectionHeader.flush(l.catalogBackgroundFlaws),
              _Numbered(personality.flaws, keyPrefix: 'background-flaws'),
            ],
          ],
        ],
      ),
    );
  }
}

class _Numbered extends StatelessWidget {
  const _Numbered(this.entries, {required this.keyPrefix});

  final List<BackgroundTableEntry> entries;

  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < entries.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${i + 1}. ${entries[i].text}'),
              if (entries[i].tags.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 16),
                  child: TableEntryTags(tags: entries[i].tags, keyPrefix: '$keyPrefix-$i-tag'),
                ),
            ],
          ),
        ),
    ],
  );
}
