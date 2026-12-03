import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';

import '../../../catalog/ui/detail_widgets.dart' show NameWithOriginal, Paragraphs;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../domain/class_theme.dart';
import 'level_up_class_card.dart';
import 'level_up_widgets.dart';

class LevelUpClassStep extends ConsumerWidget {
  const LevelUpClassStep({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(levelUpControllerProvider(characterId));
    final controller = ref.read(levelUpControllerProvider(characterId).notifier);
    final l = context.l5e;
    final plan = state.plan;
    final theme = Theme.of(context);
    if (plan == null) {
      return Center(
        child: state.loadError == null
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.loadError!,
                      key: const Key('levelup-load-error'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('levelup-retry'),
                      onPressed: controller.reload,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.levelUpRetry),
                    ),
                  ],
                ),
              ),
      );
    }
    final features = state.visibleFeatures;
    final selectedIndex = state.selectedClassIndex;
    final selectedName = plan.classes
        .where((c) => c.classIndex == selectedIndex)
        .map((c) => classLabelOf(c.classIndex, c.name))
        .firstOrNull;
    return LevelUpStepList(
      children: [
        SectionHeader(
          l.levelUpClassTitle(plan.targetLevel),
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(
            plan.classes.length > 1
                ? l.levelUpClassPick
                : l.levelUpClassGain(selectedName ?? plan.classIndex),
          ),
        ),
        for (final option in plan.classes)
          if (!option.auxiliary)
            LevelUpClassCard(
              option: option,
              selected: option.classIndex == selectedIndex,
              onTap: () => controller.selectClass(option.classIndex),
            ),
        if (plan.classes.any((c) => c.auxiliary)) ...[
          SectionHeader(
            l.levelUpClassAuxiliary,
            key: Key('levelup-auxiliary'),
            padding: EdgeInsets.only(top: 12, bottom: 4),
          ),
          Text(l.levelUpClassAuxiliaryNote, style: theme.textTheme.bodySmall),
          for (final option in plan.classes)
            if (option.auxiliary)
              LevelUpClassCard(
                option: option,
                selected: option.classIndex == selectedIndex,
                onTap: () => controller.selectClass(option.classIndex),
              ),
        ],
        if (state.loadError != null && plan.classIndex != selectedIndex)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              state.loadError!,
              key: const Key('levelup-load-error'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        SectionHeader(l.levelUpClassFeatures, padding: const EdgeInsets.symmetric(vertical: 12)),
        if (!state.planIsCurrent)
          const Center(
            child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
          )
        else if (features.isEmpty)
          Text(
            l.levelUpClassNoFeatures,
            key: const Key('levelup-no-features'),
            style: theme.textTheme.bodyMedium,
          )
        else
          for (final feature in features)
            StyledCard(
              key: Key('levelup-feature-${feature.index}'),
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                collapsedShape: const Border(),
                childrenPadding: const EdgeInsets.only(bottom: 8),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: NameWithOriginal(feature.name, original: feature.originalName),
                subtitle: Text(
                  feature.subclassIndex == null
                      ? l.levelUpFeatureLevel(plan.classLevel)
                      : l.levelUpFeatureSubclassLevel(plan.classLevel),
                ),
                children: [
                  feature.description.isEmpty
                      ? Text(l.levelUpFeatureNoDescription)
                      : Paragraphs(feature.description),
                ],
              ),
            ),
      ],
    );
  }
}
