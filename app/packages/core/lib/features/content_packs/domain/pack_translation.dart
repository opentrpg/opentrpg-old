enum ContentPackKind {
  content,
  translation;

  static ContentPackKind fromApi(Object? value) =>
      value == 'Translation' ? ContentPackKind.translation : ContentPackKind.content;
}

String? packLanguageOf(Object? value) => value is String && value.isNotEmpty ? value : null;

List<T> withTranslationsAfterTargets<T>(
  List<T> packs, {
  required String Function(T pack) id,
  required List<String> Function(T pack) translates,
}) {
  final ids = {for (final p in packs) id(p)};
  final anchored = <String, List<T>>{};
  final rest = <T>[];
  for (final pack in packs) {
    final targets = translates(pack).where(ids.contains);
    if (targets.isEmpty) {
      rest.add(pack);
    } else {
      (anchored[_lastOf(ids, targets)] ??= []).add(pack);
    }
  }
  return [
    for (final pack in rest) ...[pack, ...?anchored[id(pack)]],
  ];
}

String _lastOf(Set<String> order, Iterable<String> targets) => order.lastWhere(targets.contains);
