class NpcNameTable {
  const NpcNameTable({
    required this.starts,
    this.middles = const [''],
    required this.ends,
    this.families = const [],
  });

  final List<String> starts;

  final List<String> middles;
  final List<String> ends;

  final List<String> families;
}

const npcGenericNames = NpcNameTable(
  starts: [
    'al',
    'bren',
    'cor',
    'dal',
    'en',
    'far',
    'gal',
    'hal',
    'is',
    'jor',
    'kel',
    'lor',
    'mar',
    'nor',
    'or',
    'per',
    'ros',
    'sel',
    'tor',
    'val',
  ],
  middles: ['', '', 'a', 'e', 'i', 'o'],
  ends: ['an', 'ek', 'in', 'is', 'on', 'or', 'us', 'wen', 'ra', 'el'],
);
