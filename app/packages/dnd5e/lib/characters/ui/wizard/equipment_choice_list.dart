import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../../catalog/data/models.dart' hide Page;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'equipment_category_picker.dart';
import 'equipment_line_tile.dart';
import 'equipment_option_card.dart';
import 'equipment_phrases.dart';

class EquipmentChoiceList extends ConsumerWidget {
  const EquipmentChoiceList({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final active = state.activeChoiceIndexes;
    final choices = state.allEquipmentChoices;
    if (active.isEmpty) return const SizedBox.shrink();

    void openPicker(int choice, int option, int category, StartingCategoryPick pick) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => EquipmentCategoryPickerPage(
            args: args,
            pickKey: categoryPickKey(choice, option, category),
            pick: pick,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          l.wizardEquipmentChoices,
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          trailing: Text(
            l.wizardEquipmentChoicesCounter(state.completedChoices, active.length),
            key: const Key('equipment-choices-counter'),
            style: AppTypography.numeric.copyWith(color: tokens.boneMuted),
          ),
        ),
        for (final origin in EquipmentOrigin.values)
          for (final (n, i)
              in active.where((i) => state.equipmentChoiceOrigin(i) == origin).indexed) ...[
            if (n == 0)
              Padding(
                key: Key('equipment-choices-origin-${origin.name}'),
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  origin == EquipmentOrigin.characterClass
                      ? l.wizardEquipmentFromClass
                      : l.wizardEquipmentFromBackground,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            Column(
              key: Key('equipment-choice-$i'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: equipmentChoiceShowsDescription(l, choices[i])
                            ? Paragraphs.text(
                                choices[i].description,
                                key: Key('equipment-choice-heading-$i'),
                                style: theme.textTheme.labelLarge,
                              )
                            : Text(
                                equipmentChoiceHeading(l, choices[i]),
                                key: Key('equipment-choice-heading-$i'),
                                style: theme.textTheme.labelLarge,
                              ),
                      ),
                      if (state.isChoiceComplete(i))
                        Icon(Icons.check, size: 18, color: tokens.moss),
                      const SizedBox(width: 8),
                      EquipmentOriginBadge(origin),
                    ],
                  ),
                ),
                for (var j = 0; j < choices[i].options.length; j++)
                  if (state.isEquipmentOptionOffered(choices[i].options[j]))
                    EquipmentOptionCard(
                      key: Key('equipment-option-$i-$j'),
                      keyPrefix: '$i-$j',
                      option: choices[i].options[j],
                      selected: state.offeredEquipmentOptions(i).contains(j),
                      picks: [
                        for (var k = 0; k < choices[i].options[j].categories.length; k++)
                          state.categoryPicks[categoryPickKey(i, j, k)] ?? const [],
                      ],
                      onTap: () {
                        controller.selectEquipmentOption(i, j);
                        final option = choices[i].options[j];
                        final current = ref.read(characterWizardControllerProvider(args));
                        for (var k = 0; k < option.categories.length; k++) {
                          final done = current.categoryPicks[categoryPickKey(i, j, k)]?.length ?? 0;
                          if (done != option.categories[k].choose) {
                            openPicker(i, j, k, option.categories[k]);
                            break;
                          }
                        }
                      },
                      onPick: (k) => openPicker(i, j, k, choices[i].options[j].categories[k]),
                    ),
              ],
            ),
          ],
      ],
    );
  }
}
