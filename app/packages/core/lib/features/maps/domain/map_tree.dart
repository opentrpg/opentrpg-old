import 'dart:collection';

class MapTree {
  MapTree._(this.order, this.parent);

  factory MapTree.build(
    List<String> order,
    Map<String, List<String>> links, {
    Map<String, String> overrides = const {},
  }) {
    final parent = deduceParents(order, links);
    for (final child in order) {
      final picked = overrides[child];
      if (picked == null) continue;
      if (picked.isEmpty) {
        parent.remove(child);
      } else if (picked != child &&
          order.contains(picked) &&
          !_ancestors(picked, parent).contains(child)) {
        parent[child] = picked;
      }
    }
    return MapTree._(List.unmodifiable(order), parent);
  }

  final List<String> order;

  final Map<String, String> parent;

  List<String> ancestors(String id) => _ancestors(id, parent);

  Set<String> descendants(String id) => {
    for (final m in parent.keys)
      if (ancestors(m).contains(id)) m,
  };

  List<({String id, int depth})> flatten() {
    final children = <String, List<String>>{};
    for (final m in order) {
      final p = parent[m];
      if (p != null) (children[p] ??= []).add(m);
    }
    final out = <({String id, int depth})>[];
    void push(String id, int depth) {
      out.add((id: id, depth: depth));
      for (final c in children[id] ?? const <String>[]) {
        push(c, depth + 1);
      }
    }

    for (final root in order.where((m) => !parent.containsKey(m))) {
      push(root, 0);
    }
    return out;
  }
}

Map<String, String> deduceParents(List<String> order, Map<String, List<String>> links) {
  final known = order.toSet();
  final linked = {
    for (final m in order)
      for (final to in links[m] ?? const <String>[])
        if (known.contains(to)) to,
  };
  final parent = <String, String>{};
  final seen = <String>{};
  void walk(String root) {
    final queue = Queue<String>()..add(root);
    seen.add(root);
    while (queue.isNotEmpty) {
      final from = queue.removeFirst();
      for (final to in links[from] ?? const <String>[]) {
        if (known.contains(to) && seen.add(to)) {
          parent[to] = from;
          queue.add(to);
        }
      }
    }
  }

  for (final root in order) {
    if (!linked.contains(root) && !seen.contains(root)) walk(root);
  }
  while (true) {
    String? best;
    var bestReach = -1;
    for (final m in order) {
      if (seen.contains(m)) continue;
      final r = _reach(m, links, seen);
      if (r > bestReach) {
        best = m;
        bestReach = r;
      }
    }
    if (best == null) break;
    walk(best);
  }
  return parent;
}

int _reach(String from, Map<String, List<String>> links, Set<String> seen) {
  final found = <String>{from};
  final queue = Queue<String>()..add(from);
  while (queue.isNotEmpty) {
    final at = queue.removeFirst();
    for (final to in links[at] ?? const <String>[]) {
      if (!seen.contains(to) && found.add(to)) queue.add(to);
    }
  }
  return found.length;
}

List<String> _ancestors(String id, Map<String, String> parent) {
  final out = <String>[];
  var at = id;
  while (true) {
    final p = parent[at];
    if (p == null || out.contains(p) || p == id) break;
    out.add(p);
    at = p;
  }
  return out.reversed.toList();
}
