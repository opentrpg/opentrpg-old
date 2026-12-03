import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef StaleScope = ({String path, bool exact});

StaleScope staleTree(String path) => (path: path, exact: false);

StaleScope staleExact(String path) => (path: path, exact: true);

class StaleDataController extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() => const {};

  void report(String key, DateTime? staleSince) {
    if (staleSince == null) {
      if (!state.containsKey(key)) return;
      state = {...state}..remove(key);
    } else {
      if (state[key] == staleSince) return;
      state = {...state, key: staleSince};
    }
  }

  void clear() {
    if (state.isNotEmpty) state = const {};
  }
}

final staleDataProvider = NotifierProvider<StaleDataController, Map<String, DateTime>>(
  StaleDataController.new,
);

bool _matches(String key, StaleScope scope) {
  final path = scope.path;
  if (key == path || key.startsWith('$path?')) return true;
  return !scope.exact && key.startsWith('$path/');
}

final staleSinceProvider = Provider.family<DateTime?, StaleScope>((ref, scope) {
  DateTime? oldest;
  for (final entry in ref.watch(staleDataProvider).entries) {
    if (!_matches(entry.key, scope)) continue;
    if (oldest == null || entry.value.isBefore(oldest)) oldest = entry.value;
  }
  return oldest;
});
