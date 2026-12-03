import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/action_type.dart';
import '../../ui/spell_category.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'detail_widgets.dart';
import '../../ui/measure_format.dart';

class SpellDetailPage extends ConsumerWidget {
  const SpellDetailPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final spell = ref.watch(spellDetailProvider(index));
    final classNames = spell.value?.ritualForClasses.isNotEmpty ?? false
        ? {
            for (final c in ref.watch(classesProvider(null)).value ?? const <ClassSummary>[])
              c.index: c.name,
          }
        : const <String, String>{};
    final tagNames = spell.value?.tags.isNotEmpty ?? false
        ? ref.watch(referenceProvider(ReferenceKinds.spellTags)).value
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(spell.value?.name ?? l.catalogSpellTitle)),
      body: CatalogAsyncBody<SpellDetail>(
        value: spell,
        onRetry: () => ref.invalidate(spellDetailProvider(index)),
        builder: (s) => DetailList(
          children: [
            OriginalName(shown: s.name, original: s.originalName),
            Align(alignment: Alignment.centerLeft, child: SourceChip(s.source)),
            ProvenanceLine(s.provenance),
            Row(
              children: [
                SpellCategoryIcon(s.category),
                if (SpellCategory.fromApi(s.category) != null) const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    [
                      spellLevelLabel(l, s.level),
                      if (s.school case final school?) schoolLabel(school),
                    ].join(' · '),
                    key: const Key('spell-subtitle'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (s.castingTime != null) ActionTypeChip.castingTime(s.castingTime),
              ],
            ),
            if (ActionKind.fromCastingTime(s.castingTime).note case final note?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l.catalogSpellReaction(note),
                  key: const Key('spell-reaction-note'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 8),
            FactGrid([
              (
                l.catalogSpellCastingTime,
                s.castingTime == null ? null : spellMeasureLabel(s.castingTime!),
              ),
              (
                l.catalogRange,
                s.range == null ? null : convertMeasures(spellMeasureLabel(s.range!)),
              ),
              (l.catalogSpellDuration, s.duration == null ? null : spellMeasureLabel(s.duration!)),
              (l.catalogSpellSave, s.dcAbility == null ? null : abilityLabel(l, s.dcAbility!)),
              (
                l.catalogSpellAttackType,
                s.attackType == null
                    ? null
                    : localizedTerm(
                        GlossaryGroup.equipmentCategories,
                        s.attackType!,
                        capitalize: true,
                      ),
              ),
              (l.catalogDamage, s.damage),
              if (s.concentration) (l.catalogSpellConcentration, l.catalogYes),
              if (s.ritual) (l.catalogSpellRitual, l.catalogYes),
              (l.catalogSpellComponents, _components(s)),
            ]),
            if (!s.ritual && s.ritualForClasses.isNotEmpty)
              FactRow(
                l.catalogSpellRitual,
                l.catalogSpellRitualOnlyFor(
                  s.ritualForClasses.map((c) => classNames[c] ?? titleFromIndex(c)).join(', '),
                ),
              ),
            FactRow(
              l.catalogSpellClasses,
              s.classes
                  .map((c) => localizedTerm(GlossaryGroup.classes, c, capitalize: true))
                  .join(', '),
            ),
            if (s.tags.isNotEmpty)
              FactRow(
                l.catalogSpellTags,
                s.tags.map((t) => tagNames?[t]?.name ?? titleFromIndex(t)).join(', '),
                key: const Key('spell-tags'),
              ),
            for (final e in s.expandedBy)
              Padding(
                key: Key('spell-expanded-${e.subclassIndex}'),
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '${e.label(l)} (${titleFromIndex(e.classIndex)})',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            SectionHeader.flush(l.catalogDescription),
            s.description.isEmpty ? Text(l.catalogNoDescription) : Paragraphs(s.description),
            OriginalText(shown: s.description, original: s.original, field: 'description'),
            if (s.higherLevel.isNotEmpty) ...[
              SectionHeader.flush(l.catalogSpellHigherLevel),
              Paragraphs(s.higherLevel),
              OriginalText(shown: s.higherLevel, original: s.original, field: 'higherLevel'),
            ],
          ],
        ),
      ),
    );
  }

  static String? _components(SpellDetail s) {
    if (s.components.isEmpty) return null;
    final text = s.components.join(', ');
    final material = s.material;
    return material == null || material.isEmpty ? text : '$text ($material)';
  }
}
