import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/api_error.dart';

import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'prepare_spells_page.dart';

mixin PrepareSpellsActions on ConsumerState<PrepareSpellsPage> {
  Map<String, Set<String>>? selected;
  bool busy = false;
  String? error;

  Dnd5eCharacterController get controller =>
      ref.read(dnd5eCharacterControllerProvider(widget.characterId).notifier);

  void init(SpellPreparation prep) {
    selected ??= {
      for (final c in prep.classes) c.classIndex: {...c.prepared},
    };
  }

  bool valid(SpellPreparation prep) {
    final current = selected;
    if (current == null) return false;
    for (final c in prep.classes) {
      final n = current[c.classIndex]?.length ?? 0;
      final min = c.candidates.isEmpty ? 0 : 1;
      if (n < min || n > c.max) return false;
    }
    return true;
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      if (!mounted) return;
      ref.invalidate(spellPreparationProvider(widget.characterId));
      _close();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = problemDetail(e) ?? describeCharacterError(e);
      });
    }
  }

  void _close() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      }
    });
  }

  Future<void> confirm(SpellPreparation prep) => run(
    () => controller.prepareSpells({
      for (final c in prep.classes) c.classIndex: [...?selected?[c.classIndex]],
    }),
  );
}
