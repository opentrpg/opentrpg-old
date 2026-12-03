import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'detail_widgets.dart';

class ClassSpellcastingFacts extends StatelessWidget {
  const ClassSpellcastingFacts({super.key, required this.spellcasting});

  final ClassSpellcasting spellcasting;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Column(
      key: const Key('class-spellcasting'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FactRow(l.catalogClassProgression, spellProgressionLabel(l, spellcasting.progression)),
        FactRow(l.catalogSpells, spellPreparationLabel(l, spellcasting.preparation)),
        FactRow(l.catalogClassRituals, spellcasting.ritual ? l.catalogYes : l.catalogNo),
        if (spellcasting.maxSpellLevel.isNotEmpty)
          FactRow(
            l.catalogClassMaxSpellLevel,
            [
              for (final e in spellcasting.maxSpellLevel.entries)
                l.catalogClassSpellLevelFrom(e.value, e.key),
            ].join(', '),
          ),
        if (spellcasting.hitPointCost.isNotEmpty)
          FactRow(
            l.catalogClassHitPointCost,
            [
              for (var i = 0; i < spellcasting.hitPointCost.length; i++)
                l.catalogClassHitPointCostEntry(i + 1, spellcasting.hitPointCost[i]),
            ].join(', '),
          ),
        FactRow(
          l.catalogClassFocus,
          spellcasting.focus == null ? null : titleFromIndex(spellcasting.focus!),
        ),
      ],
    );
  }
}

class ClassMulticlassingFacts extends StatelessWidget {
  const ClassMulticlassingFacts({super.key, required this.multiclassing});

  final ClassMulticlassing multiclassing;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final m = multiclassing;
    return Column(
      key: const Key('class-multiclassing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FactRow(
          l.catalogClassRequirements,
          m.prerequisites.isEmpty
              ? l.catalogClassNone
              : [for (final e in m.prerequisites.entries) '${abilityLabel(l, e.key)} ${e.value}']
                    .join(', '),
        ),
        FactRow(
          l.catalogClassProficiencies,
          [...m.armor, ...m.weapons, ...m.tools].map(titleFromIndex).join(', '),
        ),
        if (m.skills > 0) FactRow(l.catalogSkills, l.catalogClassSkillCount(m.skills)),
      ],
    );
  }
}

class ClassResourceEntry extends StatelessWidget {
  const ClassResourceEntry({super.key, required this.resource});

  final ClassResource resource;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final byTable = resource.maxByLevel != null || resource.max.startsWith('classSpecific:');
    return ListTile(
      key: Key('class-resource-${resource.key}'),
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.bolt_outlined),
      title: NameWithOriginal(resource.name, original: resource.originalName),
      subtitle: Text(
        [
          byTable ? l.catalogClassMaxByTable : l.catalogClassMax(resourceMaxLabel(l, resource.max)),
          l.catalogClassRecharge(
            rechargeLabel(l, context.l10n, resource.recharge, resource.rechargeText),
          ),
        ].join(' · '),
      ),
    );
  }
}
