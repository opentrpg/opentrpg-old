import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../characters/domain/height_weight.dart' show describeHeightWeightTable;
import '../../characters/domain/character_format.dart' show sizeLabel;
import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'detail_widgets.dart';
import '../../ui/measure_format.dart';

String _bonuses(Dnd5eLocalizations l, List<AbilityBonus> bonuses) => bonuses
    .map((b) => '${abilityLabel(l, b.ability)} ${b.bonus >= 0 ? '+' : ''}${b.bonus}')
    .join(', ');

class RaceDetailPage extends ConsumerWidget {
  const RaceDetailPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final detail = ref.watch(raceDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.displayName ?? l.catalogRaceTitle)),
      body: CatalogAsyncBody<RaceDetail>(
        value: detail,
        onRetry: () => ref.invalidate(raceDetailProvider(index)),
        builder: (r) => DetailList(
          children: [
            OriginalName(shown: r.displayName, original: r.originalName),
            Align(alignment: Alignment.centerLeft, child: SourceChip(r.source)),
            ProvenanceLine(r.provenance),
            FactRow(l.catalogSpeed, r.speed == null ? null : formatFeet(r.speed!)),
            FactRow(l.catalogRaceSize, r.size == null ? null : sizeLabel(r.size!)),
            FactRow(l.catalogAbilityBonuses, _bonuses(l, r.abilityBonuses)),
            FactRow(l.catalogLanguages, r.languages.map(languageLabel).join(', ')),
            for (final (label, text, field) in [
              (l.catalogRaceAge, r.age, 'age'),
              (l.catalogRaceAlignment, r.alignment, 'alignment'),
              (l.catalogRaceSizeDescription, r.sizeDescription, 'sizeDescription'),
            ]) ...[
              RichFactRow(label, text),
              if (text != null) OriginalText(shown: [text], original: r.original, field: field),
            ],
            if (r.heightWeight != null)
              FactRow(
                l.catalogRaceHeightWeight,
                describeHeightWeightTable(l, r.heightWeight!),
                key: const Key('race-height-weight'),
              ),
            if (r.traits.isNotEmpty) ...[
              SectionHeader.flush(l.catalogTraits),
              for (final t in r.traits)
                ExpandableEntry(title: t.name, description: t.description, original: t.original),
            ],
            if (r.subraces.isNotEmpty) ...[
              SectionHeader.flush(l.catalogRaceSubraces),
              for (final sub in r.subraces) SubraceCard(subrace: sub),
            ],
          ],
        ),
      ),
    );
  }
}

class SubraceCard extends StatelessWidget {
  const SubraceCard({super.key, required this.subrace});

  final Subrace subrace;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('subrace-${subrace.index}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NameWithOriginal(
              subrace.displayName,
              original: subrace.originalName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ...subraceDetails(context.l5e, subrace),
          ],
        ),
      ),
    );
  }
}

List<Widget> subraceDetails(Dnd5eLocalizations l, Subrace subrace) => [
  FactRow(l.catalogAbilityBonuses, _bonuses(l, subrace.abilityBonuses)),
  if (subrace.languages.isNotEmpty)
    FactRow(l.catalogLanguages, subrace.languages.map(languageLabel).join(', ')),
  if (subrace.heightWeight != null)
    FactRow(
      l.catalogRaceHeightWeight,
      describeHeightWeightTable(l, subrace.heightWeight!),
      key: Key('subrace-height-weight-${subrace.index}'),
    ),
  if (subrace.description.isNotEmpty) ...[
    Paragraphs(subrace.description),
    OriginalText(shown: subrace.description, original: subrace.original, field: 'description'),
  ],
  for (final t in subrace.traits)
    ExpandableEntry(title: t.name, description: t.description, original: t.original),
];

class SubraceDetailPage extends StatelessWidget {
  const SubraceDetailPage({super.key, required this.subrace, this.raceName});

  final Subrace subrace;
  final String? raceName;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Scaffold(
      appBar: AppBar(title: Text(subrace.displayName)),
      body: DetailList(
        key: Key('subrace-detail-${subrace.index}'),
        children: [
          OriginalName(shown: subrace.displayName, original: subrace.originalName),
          if (raceName != null) FactRow(l.catalogRaceSubraceOf, raceName),
          ...subraceDetails(l, subrace),
          if (subrace.traits.isEmpty && subrace.description.isEmpty) Text(l.catalogRaceNoOwnTraits),
        ],
      ),
    );
  }
}
