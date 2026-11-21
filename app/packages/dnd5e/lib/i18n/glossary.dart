/// Spanish glossary of the D&D 5e terms the interface shows often (ADR 0013):
/// classes, subclasses, races, damage types, weapon properties, weapon and
/// armor categories, mundane weapons and armor, conditions, schools of magic,
/// sizes, creature types, languages and coins.
///
/// Each group is keyed by the SRD `index` ("longsword", "two-handed",
/// "hill-dwarf"). The terms are loose vocabulary in the usual translation of
/// the Spanish-speaking community, never text taken from a book. Rules texts
/// and the proper names of content (spells, features, feats, magic items)
/// stay as the SRD or the content pack gives them.
///
/// A term the glossary does not know shows the original name: never a blank
/// or the key.
library;

/// The groups of the glossary.
enum GlossaryGroup {
  classes,
  subclasses,
  races,
  subraces,
  damageTypes,
  weaponProperties,
  equipmentCategories,
  items,
  conditions,
  magicSchools,
  sizes,
  creatureTypes,
  languages,
  coins,
}

/// The 12 SRD classes.
const glossaryClasses = {
  'barbarian': 'Bárbaro',
  'bard': 'Bardo',
  'cleric': 'Clérigo',
  'druid': 'Druida',
  'fighter': 'Guerrero',
  'monk': 'Monje',
  'paladin': 'Paladín',
  'ranger': 'Explorador',
  'rogue': 'Pícaro',
  'sorcerer': 'Hechicero',
  'warlock': 'Brujo',
  'wizard': 'Mago',
};

/// The SRD subclasses (one per class).
const glossarySubclasses = {
  'berserker': 'Senda del Berserker',
  'lore': 'Colegio del Conocimiento',
  'life': 'Dominio de la Vida',
  'land': 'Círculo de la Tierra',
  'champion': 'Campeón',
  'open-hand': 'Camino de la Mano Abierta',
  'devotion': 'Juramento de Devoción',
  'hunter': 'Cazador',
  'thief': 'Ladrón',
  'draconic': 'Linaje Dracónico',
  'fiend': 'El Infernal',
  'evocation': 'Escuela de Evocación',
};

/// The SRD races.
const glossaryRaces = {
  'dwarf': 'Enano',
  'elf': 'Elfo',
  'halfling': 'Mediano',
  'human': 'Humano',
  'dragonborn': 'Dracónido',
  'gnome': 'Gnomo',
  'half-elf': 'Semielfo',
  'half-orc': 'Semiorco',
  'tiefling': 'Tiefling',
};

/// The SRD subraces.
const glossarySubraces = {
  'hill-dwarf': 'Enano de las colinas',
  'high-elf': 'Alto elfo',
  'lightfoot-halfling': 'Mediano piesligeros',
  'rock-gnome': 'Gnomo de las rocas',
};

/// The 13 damage types, lower case: they follow the dice ("1d8 + 3 cortante").
const glossaryDamageTypes = {
  'acid': 'ácido',
  'bludgeoning': 'contundente',
  'cold': 'frío',
  'fire': 'fuego',
  'force': 'fuerza',
  'lightning': 'relámpago',
  'necrotic': 'necrótico',
  'piercing': 'perforante',
  'poison': 'veneno',
  'psychic': 'psíquico',
  'radiant': 'radiante',
  'slashing': 'cortante',
  'thunder': 'trueno',
};

/// The weapon properties, lower case and in the feminine of "arma".
const glossaryWeaponProperties = {
  'ammunition': 'munición',
  'finesse': 'sutil',
  'heavy': 'pesada',
  'light': 'ligera',
  'loading': 'recarga',
  'reach': 'alcance',
  'special': 'especial',
  'thrown': 'arrojadiza',
  'two-handed': 'a dos manos',
  'versatile': 'versátil',
  'monk': 'de monje',
};

/// Weapon and armor categories: the equipment categories of the SRD and the
/// subcategories the items carry ("Martial Melee", "Light").
const glossaryEquipmentCategories = {
  'weapon': 'arma',
  'armor': 'armadura',
  'simple-weapons': 'armas simples',
  'martial-weapons': 'armas marciales',
  'melee-weapons': 'armas cuerpo a cuerpo',
  'ranged-weapons': 'armas a distancia',
  'simple-melee-weapons': 'armas simples cuerpo a cuerpo',
  'simple-ranged-weapons': 'armas simples a distancia',
  'martial-melee-weapons': 'armas marciales cuerpo a cuerpo',
  'martial-ranged-weapons': 'armas marciales a distancia',
  'light-armor': 'armadura ligera',
  'medium-armor': 'armadura intermedia',
  'heavy-armor': 'armadura pesada',
  'shields': 'escudos',
  'simple': 'simple',
  'martial': 'marcial',
  'melee': 'cuerpo a cuerpo',
  'ranged': 'a distancia',
  'simple-melee': 'cuerpo a cuerpo simple',
  'simple-ranged': 'a distancia simple',
  'martial-melee': 'cuerpo a cuerpo marcial',
  'martial-ranged': 'a distancia marcial',
  'light': 'ligera',
  'medium': 'intermedia',
  'heavy': 'pesada',
  'shield': 'escudo',
};

/// The mundane weapons and armor of the SRD, lower case ("espada larga").
const glossaryItems = {
  // Simple melee weapons.
  'club': 'garrote',
  'dagger': 'daga',
  'greatclub': 'gran clava',
  'handaxe': 'hacha de mano',
  'javelin': 'jabalina',
  'light-hammer': 'martillo ligero',
  'mace': 'maza',
  'quarterstaff': 'bastón',
  'sickle': 'hoz',
  'spear': 'lanza',
  // Simple ranged weapons.
  'crossbow-light': 'ballesta ligera',
  'dart': 'dardo',
  'shortbow': 'arco corto',
  'sling': 'honda',
  // Martial melee weapons.
  'battleaxe': 'hacha de batalla',
  'flail': 'mangual',
  'glaive': 'guja',
  'greataxe': 'gran hacha',
  'greatsword': 'espadón',
  'halberd': 'alabarda',
  'lance': 'lanza de caballería',
  'longsword': 'espada larga',
  'maul': 'mazo',
  'morningstar': 'lucero del alba',
  'pike': 'pica',
  'rapier': 'estoque',
  'scimitar': 'cimitarra',
  'shortsword': 'espada corta',
  'trident': 'tridente',
  'war-pick': 'pico de guerra',
  'warhammer': 'martillo de guerra',
  'whip': 'látigo',
  // Martial ranged weapons.
  'blowgun': 'cerbatana',
  'crossbow-hand': 'ballesta de mano',
  'crossbow-heavy': 'ballesta pesada',
  'longbow': 'arco largo',
  'net': 'red',
  // Armor.
  'padded-armor': 'armadura acolchada',
  'leather-armor': 'armadura de cuero',
  'studded-leather-armor': 'armadura de cuero tachonado',
  'hide-armor': 'armadura de pieles',
  'chain-shirt': 'camisa de malla',
  'scale-mail': 'cota de escamas',
  'breastplate': 'coraza',
  'half-plate-armor': 'semiplacas',
  'ring-mail': 'cota de anillas',
  'chain-mail': 'cota de malla',
  'splint-armor': 'armadura de bandas',
  'plate-armor': 'armadura de placas',
  'shield': 'escudo',
};

/// The 15 SRD conditions and the app's own concentration, lower case.
const glossaryConditions = {
  'blinded': 'cegado',
  'charmed': 'hechizado',
  'deafened': 'ensordecido',
  'frightened': 'asustado',
  'grappled': 'agarrado',
  'incapacitated': 'incapacitado',
  'invisible': 'invisible',
  'paralyzed': 'paralizado',
  'petrified': 'petrificado',
  'poisoned': 'envenenado',
  'prone': 'derribado',
  'restrained': 'apresado',
  'stunned': 'aturdido',
  'unconscious': 'inconsciente',
  'exhaustion': 'agotamiento',
  'concentration': 'concentración',
};

/// The 8 schools of magic, lower case.
const glossaryMagicSchools = {
  'abjuration': 'abjuración',
  'conjuration': 'conjuración',
  'divination': 'adivinación',
  'enchantment': 'encantamiento',
  'evocation': 'evocación',
  'illusion': 'ilusionismo',
  'necromancy': 'nigromancia',
  'transmutation': 'transmutación',
};

/// Creature sizes, lower case.
const glossarySizes = {
  'tiny': 'diminuto',
  'small': 'pequeño',
  'medium': 'mediano',
  'large': 'grande',
  'huge': 'enorme',
  'gargantuan': 'gargantuesco',
};

/// The 14 creature types, lower case.
const glossaryCreatureTypes = {
  'aberration': 'aberración',
  'beast': 'bestia',
  'celestial': 'celestial',
  'construct': 'constructo',
  'dragon': 'dragón',
  'elemental': 'elemental',
  'fey': 'feérico',
  'fiend': 'infernal',
  'giant': 'gigante',
  'humanoid': 'humanoide',
  'monstrosity': 'monstruosidad',
  'ooze': 'cieno',
  'plant': 'planta',
  'undead': 'muerto viviente',
};

/// The standard and exotic languages of the SRD.
const glossaryLanguages = {
  'common': 'Común',
  'dwarvish': 'Enano',
  'elvish': 'Élfico',
  'giant': 'Gigante',
  'gnomish': 'Gnomo',
  'goblin': 'Goblin',
  'halfling': 'Mediano',
  'orc': 'Orco',
  'abyssal': 'Abisal',
  'celestial': 'Celestial',
  'draconic': 'Dracónico',
  'deep-speech': 'Habla profunda',
  'infernal': 'Infernal',
  'primordial': 'Primordial',
  'sylvan': 'Silvano',
  'undercommon': 'Infracomún',
};

/// The coins by their SRD abbreviation (the one the API and the content
/// use), with the Spanish abbreviation the interface shows: piezas de cobre,
/// plata, electro, oro y platino. Careful: the SRD "pp" (platinum) is "ppt",
/// and the Spanish "pp" is silver.
const glossaryCoins = {'cp': 'pc', 'sp': 'pp', 'ep': 'pe', 'gp': 'po', 'pp': 'ppt'};

/// The metal of each coin, by its SRD abbreviation.
const glossaryCoinMetals = {
  'cp': 'cobre',
  'sp': 'plata',
  'ep': 'electro',
  'gp': 'oro',
  'pp': 'platino',
};

/// Value of each coin in copper, by its SRD abbreviation, largest first.
const coinValuesCp = {'pp': 1000, 'gp': 100, 'ep': 50, 'sp': 10, 'cp': 1};

/// The Spanish abbreviation of a coin given by its SRD one ("gp" → "po");
/// an unknown one stays as sent.
String coinLabel(String srdCoin) => glossaryCoins[srdCoin.trim().toLowerCase()] ?? srdCoin;

/// The abbreviation of the gold piece, the unit of the money fields ("po").
final goldCoinLabel = coinLabel('gp');

/// An amount in copper broken down into [coins] (SRD abbreviations, any
/// order) with their Spanish abbreviations, largest first: 1550 → "1 ppt 5 po
/// 5 pp". Zero is "0 pc" and negative amounts lead with "-".
String formatCoins(int copper, {Iterable<String> coins = const ['pp', 'gp', 'sp', 'cp']}) {
  if (copper == 0) return '0 ${coinLabel('cp')}';
  final wanted = coins.toSet();
  var rest = copper.abs();
  final parts = <String>[];
  for (final MapEntry(key: coin, value: value) in coinValuesCp.entries) {
    if (!wanted.contains(coin)) continue;
    final amount = rest ~/ value;
    if (amount > 0) parts.add('$amount ${coinLabel(coin)}');
    rest -= amount * value;
  }
  if (parts.isEmpty) return '0 ${coinLabel('cp')}';
  return '${copper < 0 ? '-' : ''}${parts.join(' ')}';
}

/// The terms of [group] by index.
Map<String, String> glossaryOf(GlossaryGroup group) => switch (group) {
  GlossaryGroup.classes => glossaryClasses,
  GlossaryGroup.subclasses => glossarySubclasses,
  GlossaryGroup.races => glossaryRaces,
  GlossaryGroup.subraces => glossarySubraces,
  GlossaryGroup.damageTypes => glossaryDamageTypes,
  GlossaryGroup.weaponProperties => glossaryWeaponProperties,
  GlossaryGroup.equipmentCategories => glossaryEquipmentCategories,
  GlossaryGroup.items => glossaryItems,
  GlossaryGroup.conditions => glossaryConditions,
  GlossaryGroup.magicSchools => glossaryMagicSchools,
  GlossaryGroup.sizes => glossarySizes,
  GlossaryGroup.creatureTypes => glossaryCreatureTypes,
  GlossaryGroup.languages => glossaryLanguages,
  GlossaryGroup.coins => glossaryCoins,
};

/// The SRD-style index of an English [name]: lower case, with spaces and
/// commas turned into hyphens ("Crossbow, light" → "crossbow-light",
/// "Hill Dwarf" → "hill-dwarf").
String glossaryIndexOf(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll("'", '')
    .replaceAll(RegExp(r'[\s,]+'), '-')
    .replaceAll(RegExp('-+'), '-');

/// The Spanish term of [group] for [index] (or, failing that, for the index
/// of [name]); null when the glossary does not know it.
String? glossaryTerm(GlossaryGroup group, {String? index, String? name}) {
  final terms = glossaryOf(group);
  if (index != null && index.isNotEmpty) {
    final term = terms[index] ?? terms[glossaryIndexOf(index)];
    if (term != null) return term;
  }
  if (name != null && name.isNotEmpty) return terms[glossaryIndexOf(name)];
  return null;
}

/// What the interface shows for a term of [group]: the Spanish name of the
/// content pack ([localized]), the glossary term (by [index] or by [name]) or,
/// failing both, [name] as the content gives it. [capitalize] puts the first
/// letter in upper case, as a label starts ("Envenenado", "Espada larga").
String localizedTerm(
  GlossaryGroup group,
  String name, {
  String? index,
  String? localized,
  bool capitalize = false,
}) {
  final term = (localized != null && localized.trim().isNotEmpty)
      ? localized.trim()
      : glossaryTerm(group, index: index, name: name);
  if (term == null) return name.isEmpty ? (index ?? '') : name;
  return capitalize ? capitalizeFirst(term) : term;
}

/// [text] with its first letter in upper case.
String capitalizeFirst(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// The Spanish name a content pack gives in `localizedNames` ({"es": "…"}) of
/// [json]; null when it does not give one.
String? localizedNameOf(Map<String, dynamic>? json, [String language = 'es']) {
  final names = json?['localizedNames'];
  if (names is! Map) return null;
  final value = names[language];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

/// [text] folded for search: lower case and without accents ("Bastón" →
/// "baston").
String foldForSearch(String text) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñç';
  const to = 'aaaaeeeeiiiioooouuuunc';
  final lower = text.toLowerCase();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char : to[i]);
  }
  return buffer.toString();
}

/// Whether [search] is in any of [names], ignoring case and accents.
bool matchesAnyName(Iterable<String> names, String search) {
  final term = foldForSearch(search.trim());
  if (term.isEmpty) return true;
  return names.any((n) => foldForSearch(n).contains(term));
}

/// The indexes of [group] whose Spanish term contains [search] (ignoring case
/// and accents): what the catalog search sends along with the text so that
/// "espada larga" also finds "Longsword".
List<String> glossaryIndexesMatching(GlossaryGroup group, String search) {
  final term = foldForSearch(search.trim());
  if (term.length < 2) return const [];
  return [
    for (final entry in glossaryOf(group).entries)
      if (foldForSearch(entry.value).contains(term)) entry.key,
  ];
}

/// [dice] with spaces around its signs, as the interface shows it
/// ("1d8+3" → "1d8 + 3").
String spacedDice(String dice) =>
    dice.replaceAllMapped(RegExp(r'\s*([+-])\s*(?=\S)'), (m) => ' ${m[1]} ').trim();

/// "1d8 + 3 cortante": [dice] spaced ([spacedDice]) and the damage type in
/// Spanish; types joined with "+" are translated one by one.
String damageWithTypeLabel(String dice, String? type) {
  final text = spacedDice(dice);
  if (type == null || type.trim().isEmpty) return text;
  final types = type
      .split(RegExp(r'\s*\+\s*'))
      .map((t) => localizedTerm(GlossaryGroup.damageTypes, t))
      .join(' + ');
  return '$text $types';
}

/// A language in Spanish ("Common" → "Común"); unknown ones stay as sent.
String languageLabel(String language) => localizedTerm(GlossaryGroup.languages, language);

/// A school of magic in Spanish, as a label ("Evocation" → "Evocación").
String schoolLabel(String school) =>
    localizedTerm(GlossaryGroup.magicSchools, school, capitalize: true);
