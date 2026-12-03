import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/characters/models.dart';
import '../../../../core/systems/game_system_ui.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/theme/icons.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../../l10n/device_locale.dart';
import '../../../characters/data/characters_controller.dart';
import '../../data/session_controllers.dart';
import '../../data/todo_state.dart';
import 'message_dialog.dart';

typedef TodoItems = ({List<PendingItem> items, bool complete});

final campaignTodoItemsProvider = Provider.autoDispose.family<TodoItems, String>((ref, campaignId) {
  final auth = ref.watch(authControllerProvider);
  final me = auth is AuthSignedIn ? auth.user.id : null;
  final list = ref.watch(campaignCharactersControllerProvider(campaignId)).value;
  final messages = ref.watch(messagesControllerProvider(campaignId)).value;
  if (me == null || list == null) return (items: const <PendingItem>[], complete: false);
  final system = ref.watch(campaignSystemUiProvider(campaignId));
  final mine = [
    for (final c in list)
      if (c.ownerUserId == me && c.status == CharacterStatus.active) c,
  ];
  final items = <PendingItem>[];
  var complete = messages != null || mine.isEmpty;
  for (final summary in mine) {
    final detail = ref.watch(characterControllerProvider(summary.id)).value;
    if (detail == null) {
      complete = false;
      continue;
    }
    items.addAll(system.pendingItems(ref, detail));
  }
  final ids = {for (final c in mine) c.id};
  final l = lookupCoreLocalizations(deviceLocale());
  for (final m in messages ?? const []) {
    if (m.isRead || !ids.contains(m.characterId)) continue;
    items.add(
      PendingItem(
        key: '${PendingKinds.message}:${m.id}',
        kind: PendingKinds.message,
        icon: AppIcons.envelope,
        title: l.todoMessage,
        characterId: m.characterId,
        characterName: m.characterName,
        detail: l.todoMessageUnread,
        open: (context, ref) => openDirectMessage(context, ref, campaignId, m),
      ),
    );
  }
  return (items: items, complete: complete);
});

final campaignTodoUnseenProvider = Provider.autoDispose.family<int, String>((ref, campaignId) {
  final seen = ref.watch(todoSeenProvider(campaignId));
  final todo = ref.watch(campaignTodoItemsProvider(campaignId));
  final keys = [for (final i in todo.items) i.key];
  if (todo.complete && !seen.every(keys.contains)) {
    scheduleMicrotask(() {
      if (ref.mounted) ref.read(todoSeenProvider(campaignId).notifier).retain(keys);
    });
  }
  return keys.where((k) => !seen.contains(k)).length;
});
