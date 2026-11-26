import 'dart:collection';

/// The hierarchy of the maps of a campaign, deduced from their pins: when a
/// pin of A leads to B, B hangs from A (World › City › Building). The server
/// has no "parent"; the tree is built here from the links of the pins, and the
/// DM may pick a parent by hand on this device ([MapTree.build] `overrides`).
///
/// Rule: the roots are the maps no pin leads to (when all are in cycles, the
/// first of the order). From the roots the links are walked breadth first in
/// the order of the pins: the first map to reach another is its parent, so
/// each map hangs from the shortest path. A pin to go back (B → A) does not
/// turn the tree around. Maps left unreached (a cycle) start a tree of their
/// own from the one that reaches most of them.
class MapTree {
  MapTree._(this.order, this.parent);

  /// [order]: every map, in the order they are listed. [links]: for each map,
  /// the maps its pins lead to (in the order of the pins). [overrides]: the
  /// parents the DM picked by hand (`''` = at the top); one that would close
  /// a cycle (a map under its own descendant) is ignored.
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

  /// The parent of each map that hangs from another.
  final Map<String, String> parent;

  /// The ancestors of [id], from the root to its parent (empty for a root).
  List<String> ancestors(String id) => _ancestors(id, parent);

  /// The maps under [id], at any depth.
  Set<String> descendants(String id) => {
    for (final m in parent.keys)
      if (ancestors(m).contains(id)) m,
  };

  /// The tree flattened for a list: each parent before its children, the
  /// siblings in [order], with their depth.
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

/// The parents deduced from the pins alone (see [MapTree]).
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
  // What is left is in cycles (a pin back to the entrance): the root is the
  // map that reaches most of the missing ones; on a tie, the first of the order.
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

/// How many maps not seen yet [from] reaches by following the links.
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
