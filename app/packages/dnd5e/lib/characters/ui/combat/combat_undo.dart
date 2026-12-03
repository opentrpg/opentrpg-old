import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/connectivity.dart' show canWriteProvider;
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart' show needsConnectionMessage;
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_snapshot.dart';
import 'combat_support.dart';
import 'combat_undo_messages.dart';

export 'combat_snapshot.dart';
export 'combat_undo_messages.dart';

const combatUndoDuration = Duration(seconds: 5);

Future<bool> runUndoableCombat(
  BuildContext context,
  WidgetRef ref, {
  required String characterId,
  required Future<void> Function() action,
  required FutureOr<String?> Function(CharacterDetail before, CharacterDetail after) describe,
}) async {
  final l = context.l5e;
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  CharacterDetail? read() => container.read(characterControllerProvider(characterId)).value;

  final before = read();
  final done = await runCombat(context, action);
  final after = read();
  if (!done || before == null || after == null) return done;
  final from = CombatSnapshot.of(before);
  final to = CombatSnapshot.of(after);
  final message = await describe(before, after);
  if (message == null || planUndo(before: from, after: to, current: to) is UndoNothing) {
    return done;
  }

  Future<void> undo() async {
    void show(String text) => showAppMessageWith(messenger, text);
    if (!container.read(canWriteProvider)) {
      show(needsConnectionMessage);
      return;
    }
    final current = read();
    if (current == null) return;
    switch (planUndo(before: from, after: to, current: CombatSnapshot.of(current))) {
      case UndoNothing():
        return;
      case UndoConflict():
        show(changedSinceMessage(l, current.name));
      case UndoWrite(:final patch):
        try {
          await container
              .read(dnd5eCharacterControllerProvider(characterId).notifier)
              .patchCombat(patch);
          show(l.combatUndoDone(message));
        } catch (error) {
          show(describeCombatError(error, l: l));
        }
    }
  }

  showAppMessageWith(
    messenger,
    message,
    key: const Key('combat-undo-message'),
    duration: combatUndoDuration,
    persist: false,
    action: SnackBarAction(
      key: const Key('combat-undo'),
      label: l.combatUndoAction,
      onPressed: undo,
    ),
  );
  return done;
}
