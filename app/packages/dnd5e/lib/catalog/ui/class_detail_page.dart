import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../i18n/glossary.dart' show proficienciesLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'class_facts.dart';
import 'class_level_table.dart';
import 'class_subclass_entry.dart';
import 'detail_widgets.dart';

class ClassDetailPage extends ConsumerWidget {
  const ClassDetailPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final detail = ref.watch(classDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.displayName ?? l.catalogClass)),
      body: CatalogAsyncBody<ClassDetail>(
        value: detail,
        onRetry: () => ref.invalidate(classDetailProvider(index)),
        builder: (c) => DetailList(
          children: [
            OriginalName(shown: c.displayName, original: c.originalName),
            Align(alignment: Alignment.centerLeft, child: SourceChip(c.source)),
            ProvenanceLine(c.provenance),
            if (c.auxiliary) ...[
              FactRow(l.catalogType, l.catalogClassAuxiliaryLevel),
              FactRow(l.catalogClassRequirements, c.prerequisitesText),
              if (c.countsAsCasterLevel)
                FactRow(l.catalogClassCasting, l.catalogClassCountsAsCaster),
            ],
            FactGrid([
              (l.catalogClassHitDie, c.hitDie == null ? null : 'd${c.hitDie}'),
              (l.catalogSavingThrows, c.savingThrows.map((a) => abilityLabel(l, a)).join(', ')),
              (
                l.catalogClassSpellcastingAbility,
                c.spellcastingAbility == null
                    ? (c.isSpellcaster ? null : l.catalogClassNoSpells)
                    : abilityLabel(l, c.spellcastingAbility!),
              ),
              if (c.subclassLevel > 0)
                (
                  c.subclassFlavor ?? l.catalogSubclass,
                  l.catalogClassChosenAtLevel(c.subclassLevel),
                ),
              (l.catalogClassProficiencies, proficienciesLabel(c.proficiencies)),
              (l.catalogClassStartingEquipment, c.startingEquipmentText),
            ]),
            if (c.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Paragraphs(c.description),
              OriginalText(shown: c.description, original: c.original, field: 'description'),
            ],
            if (c.spellcasting case final spellcasting?) ...[
              SectionHeader.flush(l.catalogClassSpellcasting),
              ClassSpellcastingFacts(spellcasting: spellcasting),
            ],
            if (c.resources.isNotEmpty) ...[
              SectionHeader.flush(l.catalogClassResources),
              for (final resource in c.resources) ClassResourceEntry(resource: resource),
            ],
            if (c.multiclassing case final multiclassing?) ...[
              SectionHeader.flush(l.catalogClassMulticlassing),
              ClassMulticlassingFacts(multiclassing: multiclassing),
            ],
            if (c.subclasses.isNotEmpty) ...[
              SectionHeader.flush(
                c.subclassFlavor == null
                    ? l.catalogClassSubclasses
                    : l.catalogClassSubclassesFlavored(c.subclassFlavor!),
              ),
              for (final sub in c.subclasses) ClassSubclassEntry(subclass: sub),
            ],
            if (c.levels.isNotEmpty) ...[
              SectionHeader.flush(l.catalogClassLevelTable),
              ClassLevelTable(detail: c),
            ],
            if (c.levels.any((lv) => lv.features.isNotEmpty)) ...[
              SectionHeader.flush(l.catalogTraits),
              for (final level in c.levels)
                for (final feature in level.features)
                  ExpandableEntry(
                    key: Key('feature-${level.level}-${feature.index}'),
                    title: feature.name,
                    subtitle: feature.trigger == null
                        ? l.catalogLevelNumber(level.level)
                        : l.catalogClassLevelTrigger(level.level, feature.trigger!),
                    description: feature.description,
                    original: feature.original,
                  ),
            ],
          ],
        ),
      ),
    );
  }
}
