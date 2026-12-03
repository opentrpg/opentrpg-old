import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/models.dart' show BackgroundTable;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import 'personality_blocks.dart';
import 'personality_text_field.dart';
import 'step_basics.dart' show stepPadding;

class PersonalityStep extends ConsumerWidget {
  const PersonalityStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final background = state.background;
    final theme = Theme.of(context);
    final warning = state.personalityWarning;

    return ListView(
      key: const Key('step-personality'),
      padding: stepPadding,
      children: [
        Text(
          background?.personality == null
              ? l.wizardPersonalityWrite
              : l.wizardPersonalityRoll(background!.name),
          style: theme.textTheme.bodyMedium,
        ),
        for (final kind in PersonalityKind.values)
          PersonalityBlock(
            kind: kind,
            entries: state.personalityEntries(kind),
            alignments: kind == PersonalityKind.ideal
                ? [for (final i in background?.personality?.ideals ?? const []) i.alignment]
                : const [],
            values: state.personalityOf(kind),
            onRoll: () => controller.rollPersonality(kind),
            onToggle: (entry) => controller.togglePersonalityEntry(kind, entry),
            onText: (slot, text) => controller.setPersonalityText(kind, slot, text),
          ),
        for (final table in background?.optionalTables ?? const <BackgroundTable>[])
          PersonalityTableBlock(
            table: table,
            detail: state.backgroundDetail,
            onRoll: () => controller.rollBackgroundTable(table),
            onToggle: (entry) => controller.toggleBackgroundTableEntry(table, entry),
          ),
        if (background?.optionalTables.isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          PersonalityTextField(
            fieldKey: const Key('personality-text-detail'),
            value: state.backgroundDetail,
            label: l.wizardPersonalityDetail,
            maxLength: backgroundDetailMaxLength,
            onChanged: controller.setBackgroundDetail,
          ),
        ],
        if (warning != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              warning,
              key: const Key('personality-warning'),
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
