import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/api_error.dart';

import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'invalid_choices_page.dart';

mixin InvalidChoicesActions on ConsumerState<InvalidChoicesPage> {
  final Map<String, String> picked = {};
  final Map<String, String> abilities = {};
  bool busy = false;
  String? error;

  Dnd5eCharacterController get _controller =>
      ref.read(dnd5eCharacterControllerProvider(widget.characterId).notifier);

  bool answered(LevelUpChoice choice) {
    if (choice.required == 0) return true;
    final index = picked[choice.key];
    if (index == null) return false;
    final increase = choice.option(index)?.abilityIncrease;
    if (choice.kind == LevelChoiceKind.asiOrFeat && increase != null && increase.needsPick) {
      return abilities[choice.key] != null;
    }
    return true;
  }

  List<LevelUpChoiceAnswer> _answers(InvalidChoices plan) {
    final answers = <LevelUpChoiceAnswer>[];
    for (final choice in plan.choices) {
      final index = picked[choice.key];
      if (index == null) {
        answers.add(LevelUpChoiceAnswer.picks(choice.key, const []));
      } else if (choice.kind == LevelChoiceKind.asiOrFeat) {
        final increase = choice.option(index)?.abilityIncrease;
        answers.add(
          LevelUpChoiceAnswer.feat(
            choice.key,
            index,
            ability: increase == null
                ? null
                : abilities[choice.key] ?? (increase.needsPick ? null : increase.options.first),
          ),
        );
      } else {
        answers.add(LevelUpChoiceAnswer.picks(choice.key, [index]));
      }
    }
    return answers;
  }

  void toggle(LevelUpChoice choice, String optionIndex) => setState(() {
    if (picked[choice.key] == optionIndex) {
      picked.remove(choice.key);
    } else {
      picked[choice.key] = optionIndex;
    }
    abilities.remove(choice.key);
    error = null;
  });

  Future<void> confirm(InvalidChoices plan) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await _controller.replaceInvalidChoices(_answers(plan));
      if (!mounted) return;
      ref.invalidate(invalidChoicesProvider(widget.characterId));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && context.canPop()) context.pop();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = problemDetail(e) ?? describeCharacterError(e);
      });
    }
  }
}
