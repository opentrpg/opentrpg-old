int compareVersions(String a, String b) {
  final (coreA, preA) = _split(a);
  final (coreB, preB) = _split(b);
  for (var i = 0; i < 3; i++) {
    final diff = coreA[i].compareTo(coreB[i]);
    if (diff != 0) return diff;
  }
  if (preA == preB) return 0;
  if (preA.isEmpty) return 1;
  if (preB.isEmpty) return -1;
  return preA.compareTo(preB);
}

(List<int>, String) _split(String version) {
  final clean = version.trim().replaceFirst(RegExp('^v'), '').split('+').first;
  final dash = clean.indexOf('-');
  final core = dash < 0 ? clean : clean.substring(0, dash);
  final numbers = core.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  while (numbers.length < 3) {
    numbers.add(0);
  }
  return (numbers, dash < 0 ? '' : clean.substring(dash + 1));
}
