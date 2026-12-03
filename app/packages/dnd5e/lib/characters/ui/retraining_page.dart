import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart' show describeCharacterError;
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../data/retraining_models.dart';
import '../dnd5e_characters_controller.dart';
import '../domain/character_format.dart' show abilityAbbreviation, abilityName;
import '../domain/class_theme.dart';
import '../models.dart';
import 'level_up/level_up_widgets.dart';
import 'retraining_actions.dart';
import 'retraining_editor.dart';

class RetrainingPage extends ConsumerStatefulWidget {
  const RetrainingPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<RetrainingPage> createState() => _RetrainingPageState();
}

class _RetrainingPageState extends ConsumerState<RetrainingPage>
    with RetrainingActions, RetrainingEditor {
  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final planAsync = ref.watch(retrainingProvider(widget.characterId));
    final character = ref.watch(characterControllerProvider(widget.characterId)).value;
    return Scaffold(
      key: const Key('retraining'),
      appBar: AppBar(title: Text(l.retrainingTitle)),
      body: planAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCharacterError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(retrainingProvider(widget.characterId)),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.retrainingRetry),
                ),
              ],
            ),
          ),
        ),
        data: (plan) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (plan.choices.isEmpty) Text(l.retrainingEmpty, key: const Key('retraining-empty')),
            for (final choice in plan.choices) _choice(choice, character),
          ],
        ),
      ),
    );
  }

  String _className(String classIndex, CharacterDetail? character) =>
      character?.classes
          .where((c) => c.classIndex == classIndex)
          .map((c) => c.localizedName)
          .firstOrNull ??
      classThemes[classIndex]?.label ??
      classIndex;

  String _current(RetrainChoice choice) {
    final l = context.l5e;
    if (choice.featName case final name?) {
      return choice.ability == null
          ? l.retrainingCurrentFeat(name)
          : l.retrainingCurrentFeatAbility(name, abilityAbbreviation(l, choice.ability!));
    }
    return [
      for (final e in (choice.asi ?? const <String, int>{}).entries)
        l.retrainingCurrentAsi(e.value, abilityName(l, e.key)),
    ].join(', ');
  }

  Widget _choice(RetrainChoice choice, CharacterDetail? character) {
    final l = context.l5e;
    final isEditing = editing == choice.choiceId;
    return Padding(
      key: Key('retrain-${choice.choiceId}'),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            l.retrainingLevelHeading(choice.level, _className(choice.classIndex, character)),
            padding: LevelUpNote.headingPadding,
            subtitle: LevelUpNote.of(_current(choice)),
            trailing: TextButton(
              key: Key('retrain-edit-${choice.choiceId}'),
              onPressed: busy ? null : () => edit(choice),
              child: Text(isEditing ? l.retrainingCancel : l.retrainingChange),
            ),
          ),
          if (isEditing) ...editor(choice),
        ],
      ),
    );
  }
}
