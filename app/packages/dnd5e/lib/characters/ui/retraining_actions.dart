import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/characters/change_request.dart' show PendingApproval;
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/retraining_models.dart';
import '../dnd5e_characters_controller.dart';
import 'retraining_page.dart';

mixin RetrainingActions on ConsumerState<RetrainingPage> {
  String? editing;
  bool feat = false;
  final Map<String, int> asi = {};
  String? pickedFeat;
  String? ability;
  bool busy = false;
  String? error;

  static const points = 2;

  void edit(RetrainChoice choice) => setState(() {
    editing = editing == choice.choiceId ? null : choice.choiceId;
    feat = choice.featIndex != null;
    asi
      ..clear()
      ..addAll(choice.asi ?? const {});
    pickedFeat = choice.featIndex;
    ability = choice.ability;
    error = null;
  });

  int get spent => asi.values.fold(0, (a, b) => a + b);

  bool complete(RetrainChoice choice) {
    if (!feat) return spent == points;
    final picked = choice.feats.where((f) => f.index == pickedFeat).firstOrNull;
    if (picked == null || !picked.eligible) return false;
    final increase = picked.abilityIncrease;
    return increase == null || !increase.needsPick || ability != null;
  }

  bool unchanged(RetrainChoice choice) {
    if (feat) {
      return choice.featIndex == pickedFeat && (choice.ability == ability || ability == null);
    }
    final before = choice.asi ?? const {};
    final now = {
      for (final e in asi.entries)
        if (e.value > 0) e.key: e.value,
    };
    return before.length == now.length && now.entries.every((e) => before[e.key] == e.value);
  }

  Future<void> confirm(RetrainChoice choice) async {
    setState(() {
      busy = true;
      error = null;
    });
    final l = context.l5e;
    final messenger = ScaffoldMessenger.of(context);
    final picked = choice.feats.where((f) => f.index == pickedFeat).firstOrNull;
    final increase = picked?.abilityIncrease;
    try {
      final result = await ref
          .read(dnd5eCharacterControllerProvider(widget.characterId).notifier)
          .retrain(
            choiceId: choice.choiceId,
            asi: feat
                ? null
                : {
                    for (final e in asi.entries)
                      if (e.value > 0) e.key: e.value,
                  },
            feat: feat ? pickedFeat : null,
            ability: feat && increase != null
                ? ability ?? (increase.needsPick ? null : increase.options.first)
                : null,
          );
      if (!mounted) return;
      ref.invalidate(retrainingProvider(widget.characterId));
      showAppMessageWith(
        messenger,
        result is PendingApproval ? l.retrainingSentToDm : l.retrainingSaved,
        key: const Key('retrain-message'),
      );
      setState(() {
        busy = false;
        editing = null;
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
