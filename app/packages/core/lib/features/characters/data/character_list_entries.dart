import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import 'characters_repository.dart';

const characterEntryWindow = Duration(milliseconds: 16);

mixin CharacterListEntries on AsyncNotifier<List<CharacterSummary>> {
  String get campaignId;

  final Set<String> _staleEntries = {};
  final Map<String, int> _entryRequests = {};
  Timer? _entryTimer;

  void resetEntries() => ref.onDispose(() {
    _entryTimer?.cancel();
    _entryTimer = null;
    _staleEntries.clear();
  });

  void refreshEntry(String characterId) {
    _staleEntries.add(characterId);
    _entryTimer ??= Timer(characterEntryWindow, _flushEntries);
  }

  void _flushEntries() {
    _entryTimer = null;
    final ids = {..._staleEntries};
    _staleEntries.clear();
    final current = state.value;
    if (ids.length != 1 ||
        state.isLoading ||
        current == null ||
        !current.any((c) => c.id == ids.single)) {
      ref.invalidateSelf();
      return;
    }
    unawaited(_fetchEntry(ids.single));
  }

  Future<void> _fetchEntry(String id) async {
    final requestRef = ref;
    final request = _entryRequests[id] = (_entryRequests[id] ?? 0) + 1;
    final CharacterSummary entry;
    try {
      entry = await ref.read(charactersRepositoryProvider).summary(campaignId, id);
    } catch (_) {
      if (requestRef.mounted) ref.invalidateSelf();
      return;
    }
    if (!requestRef.mounted || _entryRequests[id] != request) return;
    final current = state.value;
    final index = current?.indexWhere((c) => c.id == id) ?? -1;
    if (current == null || index < 0 || current[index].name != entry.name) {
      ref.invalidateSelf();
      return;
    }
    state = AsyncData([...current]..[index] = entry);
  }
}
