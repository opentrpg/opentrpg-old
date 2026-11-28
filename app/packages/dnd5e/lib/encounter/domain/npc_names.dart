import 'dart:math';

/// Names for the quick NPCs of the table: made up from syllables per race,
/// so they sound of their people without copying anyone (no names of real
/// people nor of published settings). The races of the SRD have their own
/// tables; any other race (from a content pack) takes [_generic].
///
/// [random] is injectable so the tests get the same names every time.
class NpcNameGenerator {
  NpcNameGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  /// A name (and, for the peoples that use them, a family name) for a
  /// character of [raceIndex].
  String name(String raceIndex) {
    final table = _tables[raceIndex] ?? _generic;
    final first = _pick(table.starts) + _pick(table.middles) + _pick(table.ends);
    final given = _capitalize(first);
    if (table.families.isEmpty) return given;
    return '$given ${_pick(table.families)}';
  }

  /// One of [options] at random; null when there are none.
  T? pickOf<T>(List<T> options) => options.isEmpty ? null : _pick(options);

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _NameTable {
  const _NameTable({
    required this.starts,
    this.middles = const [''],
    required this.ends,
    this.families = const [],
  });

  final List<String> starts;

  /// Between the start and the end; '' keeps the name short.
  final List<String> middles;
  final List<String> ends;

  /// Family names, clans or epithets; empty for the peoples without them.
  final List<String> families;
}

const _generic = _NameTable(
  starts: ['al', 'bren', 'cor', 'dal', 'en', 'far', 'gal', 'hal', 'is', 'jor', 'kel', 'lor', 'mar', 'nor', 'or', 'per', 'ros', 'sel', 'tor', 'val'],
  middles: ['', '', 'a', 'e', 'i', 'o'],
  ends: ['an', 'ek', 'in', 'is', 'on', 'or', 'us', 'wen', 'ra', 'el'],
);

const _tables = <String, _NameTable>{
  'human': _NameTable(
    starts: ['al', 'bel', 'cas', 'dor', 'el', 'fen', 'gar', 'hel', 'ist', 'jas', 'lis', 'mar', 'nes', 'od', 'ros', 'sab', 'tam', 'ul', 'ver', 'yr'],
    middles: ['', '', 'a', 'e', 'i', 'o'],
    ends: ['ric', 'ana', 'el', 'in', 'ora', 'en', 'eth', 'ia', 'on', 'ina', 'ard', 'ys'],
    families: ['Piedralta', 'Vadoclaro', 'Molinero', 'Robledal', 'Sotoverde', 'Brasaroja', 'Campofrío', 'Alcorán', 'Viñamar', 'Torrenegra', 'Hondovalle', 'Puenteviejo'],
  ),
  'dwarf': _NameTable(
    starts: ['bal', 'dur', 'gim', 'thor', 'brom', 'kor', 'dag', 'har', 'mor', 'rur', 'tor', 'grun', 'ost', 'vond'],
    middles: ['', '', 'a', 'i', 'u'],
    ends: ['in', 'ak', 'rik', 'grim', 'dra', 'na', 'dek', 'ri', 'bur', 'gar', 'hild', 'run'],
    families: ['Barbadehierro', 'Yunquefuerte', 'Martillohondo', 'Piedrafría', 'Forjanegra', 'Picodeplata', 'Hachagris', 'Rocaviva'],
  ),
  'elf': _NameTable(
    starts: ['ae', 'cal', 'el', 'fae', 'gal', 'il', 'lae', 'mir', 'nae', 'syl', 'thal', 'vae', 'ar', 'ili'],
    middles: ['', 'a', 'ia', 'le', 'ri', 'the'],
    ends: ['ndril', 'riel', 'thas', 'wyn', 'lien', 'nor', 'ssa', 'ion', 'reth', 'thiel', 'las', 'mae'],
    families: ['Hojaplata', 'Brisalba', 'Rocíolunar', 'Ramaestrella', 'Velosauce', 'Cantoalto', 'Lunaserena', 'Bosquehondo'],
  ),
  'halfling': _NameTable(
    starts: ['bel', 'cor', 'dim', 'fil', 'lid', 'mer', 'pip', 'pop', 'ros', 'tob', 'wil', 'mil', 'cam', 'nor'],
    middles: ['', '', 'a', 'i', 'o'],
    ends: ['bo', 'do', 'lie', 'ly', 'pin', 'ric', 'sa', 'wise', 'mo', 'nie', 'kin'],
    families: ['Pieligero', 'Buenapanza', 'Colinaverde', 'Tejadorado', 'Cestallena', 'Mantelfino', 'Hojarasca', 'Dulcemiel'],
  ),
  'gnome': _NameTable(
    starts: ['bim', 'dab', 'fiz', 'glim', 'nim', 'pock', 'quil', 'tink', 'wren', 'zan', 'orl', 'ell'],
    middles: ['', 'a', 'e', 'i', 'le', 'bi'],
    ends: ['ble', 'bo', 'dle', 'kin', 'nix', 'wick', 'zzi', 'pip', 'tock', 'li'],
    families: ['Engranajes', 'Chispafina', 'Tuercaloca', 'Relojito', 'Lupaclara', 'Muellebrinca', 'Cobrecito', 'Fuelleamable'],
  ),
  'half-elf': _NameTable(
    starts: ['ar', 'bel', 'cael', 'dar', 'el', 'lir', 'mae', 'ner', 'sil', 'tal', 'val', 'ys'],
    middles: ['', 'a', 'e', 'ia', 'i'],
    ends: ['an', 'eth', 'ia', 'iel', 'on', 'ra', 'wen', 'is', 'or', 'ane'],
    families: ['Doscaminos', 'Vadoplata', 'Brisaclara', 'Hojaterna', 'Sauceviejo', 'Lindesol'],
  ),
  'half-orc': _NameTable(
    starts: ['dra', 'gro', 'kra', 'mok', 'ruk', 'sha', 'thok', 'ur', 'vrag', 'zug', 'bur', 'hag'],
    middles: ['', '', 'a', 'u', 'o'],
    ends: ['ash', 'gar', 'gul', 'ka', 'mak', 'nag', 'rok', 'tha', 'uk', 'ga'],
    families: ['Puñohierro', 'Colmillorroto', 'Sangreviva', 'Rugidosordo', 'Huesoduro', 'Lunarroja'],
  ),
  'dragonborn': _NameTable(
    starts: ['ar', 'bal', 'dra', 'ghe', 'kri', 'med', 'nad', 'pan', 'rho', 'sha', 'tor', 'vor', 'zor'],
    middles: ['', 'a', 'ja', 'ra', 'sa', 'za'],
    ends: ['ash', 'dar', 'ghar', 'jan', 'kas', 'nar', 'rinn', 'thar', 'vix', 'xis', 'ra'],
    families: ['del Clan Escamaígnea', 'del Clan Alarroja', 'del Clan Garrafría', 'del Clan Colmeta', 'del Clan Rugidoazul', 'del Clan Brasaeterna'],
  ),
  'tiefling': _NameTable(
    starts: ['ak', 'bar', 'da', 'ka', 'lev', 'mor', 'nem', 'or', 'ri', 'sar', 'ves', 'zel'],
    middles: ['', 'a', 'e', 'i', 'ia'],
    ends: ['mos', 'kis', 'thai', 'lith', 'ria', 'meth', 'nix', 'zar', 'sha', 'rah'],
    // Many choose a virtue for a name: kept as an epithet.
    families: ['Esperanza', 'Ceniza', 'Penitencia', 'Desvelo', 'Ventura', 'Silencio', 'Templanza', 'Ruego'],
  ),
};
