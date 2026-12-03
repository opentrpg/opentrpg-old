import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_controllers.dart';

import 'package:opentrpg_core/core/ui/conditioned_entry.dart';
import 'package:opentrpg_core/core/ui/requirement_lines.dart' show AvailableNowFilter;

import '../../catalog/ui/detail_widgets.dart';
import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'combat/combat_rows.dart' show ClampedDescription;

String rechargeLabelOf(Dnd5eLocalizations l, String recharge) =>
    Recharge.fromApi(recharge).labelOf(l);

class CharacterFeatures extends ConsumerStatefulWidget {
  const CharacterFeatures({super.key, required this.character});

  final CharacterDetail character;

  @override
  ConsumerState<CharacterFeatures> createState() => _CharacterFeaturesState();
}

class _CharacterFeaturesState extends ConsumerState<CharacterFeatures> {
  bool _availableOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final c = widget.character;
    final theme = Theme.of(context);
    final unavailable = c.features.where((f) => !isAvailableNow(f.requirements)).length;
    return Column(
      key: const Key('sheet-features'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unavailable > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AvailableNowFilter(
                  key: const Key('features-available-now'),
                  selected: _availableOnly,
                  onChanged: (value) => setState(() => _availableOnly = value),
                ),
                Text(
                  l.sheetFeaturesUnavailable(unavailable),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        for (final cls in c.classes)
          ClassFeatureList(
            characterClass: cls,
            features: [
              for (final f in c.features)
                if (f.classIndex == cls.classIndex &&
                    (!_availableOnly || isAvailableNow(f.requirements)))
                  f,
            ],
          ),
      ],
    );
  }
}

class ClassFeatureList extends ConsumerWidget {
  const ClassFeatureList({super.key, required this.characterClass, required this.features});

  final CharacterClass characterClass;
  final List<CharacterFeature> features;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final cls = characterClass;
    final detail = ref.watch(classDetailProvider(cls.classIndex)).value;
    final descriptions = <String, List<String>>{
      if (detail != null) ...{
        for (final level in detail.levels)
          for (final f in level.features) f.index: f.description,
        for (final s in detail.subclasses)
          for (final f in s.features) f.index: f.description,
      },
    };
    return Column(
      key: Key('sheet-features-${cls.classIndex}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l.sheetFeaturesClassTitle(cls.localizedName, cls.level)),
        if (features.isEmpty) Text(l.sheetFeaturesNone),
        for (final f in features)
          ConditionedEntry(
            key: Key('sheet-feature-${f.index}'),
            keyPrefix: 'feature-${f.index}',
            title: featureTerm(f.name) ?? f.name,
            originalTitle: f.name,
            subtitle: f.subclassName,
            trigger: f.trigger,
            requirements: f.requirements,
            gm: context.l5e.gameMasterShort,
            uses: f.uses,
            rechargeLabel: (recharge) => rechargeLabelOf(l, recharge),
            description: switch (descriptions[f.index]) {
              final text? when text.isNotEmpty => ClampedDescription(
                text.join('\n\n'),
                title: f.name,
                textKey: ValueKey('feature-${f.index}-description'),
              ),
              _ => null,
            },
          ),
      ],
    );
  }
}
