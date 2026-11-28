/// Spanish glossary of the D&D 5e terms the interface shows often (ADR 0013):
/// classes, subclasses, races, damage types, weapon properties, weapon and
/// armor categories, mundane weapons and armor, conditions, schools of magic,
/// sizes, creature types, languages and coins; the magic items
/// ([glossaryMagicItems], in their own file); the units of the spell fields
/// (casting time, range, duration); and the SRD class features the combat
/// panels name, with their original name.
///
/// Each group is keyed by the SRD `index` ("longsword", "two-handed",
/// "hill-dwarf"). The terms are loose vocabulary in the usual translation of
/// the Spanish-speaking community, never text taken from a book. Rules texts
/// and the proper names of content (spells, features, feats) stay as the SRD
/// or the content pack gives them; the magic items, by decision of the
/// project, show in Spanish too.
///
/// A term the glossary does not know shows the original name: never a blank
/// or the key.
library;

import 'magic_items_glossary.dart';
import 'spanish_phrases.dart';

export 'magic_items_glossary.dart';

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
  magicItems,
  conditions,
  magicSchools,
  sizes,
  creatureTypes,
  creatureSubtypes,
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
  // The kinds of magic item ("Wondrous Items" → "objeto maravilloso").
  'wondrous-items': 'objeto maravilloso',
  'wondrous-item': 'objeto maravilloso',
  'potion': 'poción',
  'ring': 'anillo',
  'rod': 'vara',
  'scroll': 'pergamino',
  'staff': 'bastón',
  'wand': 'varita',
  'ammunition': 'munición',
  // The categories a starting kit picks from ("Any musical instrument").
  'musical-instruments': 'instrumentos musicales',
  'holy-symbols': 'símbolos sagrados',
  'arcane-foci': 'canalizadores arcanos',
  'druidic-foci': 'canalizadores druídicos',
};

/// The singular of the equipment categories a starting kit picks from, to
/// count them ("un arma marcial", "dos armas marciales"; the plural is the
/// term of [glossaryEquipmentCategories]).
const glossaryCategorySingulars = {
  'weapon': 'arma',
  'armor': 'armadura',
  'simple-weapons': 'arma simple',
  'martial-weapons': 'arma marcial',
  'melee-weapons': 'arma cuerpo a cuerpo',
  'ranged-weapons': 'arma a distancia',
  'simple-melee-weapons': 'arma simple cuerpo a cuerpo',
  'simple-ranged-weapons': 'arma simple a distancia',
  'martial-melee-weapons': 'arma marcial cuerpo a cuerpo',
  'martial-ranged-weapons': 'arma marcial a distancia',
  'light-armor': 'armadura ligera',
  'medium-armor': 'armadura intermedia',
  'heavy-armor': 'armadura pesada',
  'shields': 'escudo',
  'musical-instruments': 'instrumento musical',
  'holy-symbols': 'símbolo sagrado',
  'arcane-foci': 'canalizador arcano',
  'druidic-foci': 'canalizador druídico',
};

/// The mundane weapons, armor and adventuring gear of the SRD, lower case
/// ("espada larga", "cuerda de cáñamo (50 pies)").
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
  // Adventuring gear (vocabulary only; the magic items keep the SRD name).
  'abacus': 'ábaco',
  'acid-vial': 'vial de ácido',
  'alchemists-fire-flask': 'frasco de fuego de alquimista',
  'alms-box': 'caja de limosnas',
  'antitoxin-vial': 'vial de antitoxina',
  'backpack': 'mochila',
  'ball-bearings-bag-of-1000': 'bolsa de 1000 bolas de metal',
  'barrel': 'barril',
  'basket': 'cesta',
  'bedroll': 'saco de dormir',
  'bell': 'campana',
  'blanket': 'manta',
  'block-and-tackle': 'aparejo de poleas',
  'block-of-incense': 'bloque de incienso',
  'book': 'libro',
  'bottle-glass': 'botella de cristal',
  'bucket': 'cubo',
  'caltrops': 'bolsa de abrojos',
  'candle': 'vela',
  'case-crossbow-bolt': 'estuche de virotes',
  'case-map-or-scroll': 'estuche para mapas o pergaminos',
  'censer': 'incensario',
  'chain-10-feet': 'cadena (10 pies)',
  'chalk-1-piece': 'trozo de tiza',
  'chest': 'cofre',
  'clothes-common': 'ropa común',
  'clothes-costume': 'disfraz',
  'clothes-fine': 'ropa fina',
  'clothes-travelers': 'ropa de viaje',
  'component-pouch': 'bolsa de componentes',
  'crowbar': 'palanca',
  'fishing-tackle': 'equipo de pesca',
  'flask-or-tankard': 'petaca o jarra',
  'grappling-hook': 'garfio',
  'hammer': 'martillo',
  'hammer-sledge': 'almádena',
  'holy-water-flask': 'frasco de agua bendita',
  'hourglass': 'reloj de arena',
  'hunting-trap': 'trampa de caza',
  'ink-1-ounce-bottle': 'frasco de tinta (1 onza)',
  'ink-pen': 'pluma',
  'jug-or-pitcher': 'cántaro o jarra',
  'ladder-10-foot': 'escalera (10 pies)',
  'lamp': 'lámpara',
  'lantern-bullseye': 'linterna sorda',
  'lantern-hooded': 'linterna de capucha',
  'little-bag-of-sand': 'bolsita de arena',
  'lock': 'cerradura',
  'magnifying-glass': 'lupa',
  'manacles': 'grilletes',
  'mirror-steel': 'espejo de acero',
  'oil-flask': 'frasco de aceite',
  'paper-one-sheet': 'hoja de papel',
  'parchment-one-sheet': 'hoja de pergamino',
  'perfume-vial': 'vial de perfume',
  'pick-miners': 'pico de minero',
  'piton': 'pitón',
  'poison-basic-vial': 'vial de veneno básico',
  'pole-10-foot': 'pértiga (10 pies)',
  'pot-iron': 'olla de hierro',
  'pouch': 'bolsa',
  'quiver': 'carcaj',
  'ram-portable': 'ariete portátil',
  'rations-1-day': 'ración (1 día)',
  'robes': 'túnica',
  'rope-hempen-50-feet': 'cuerda de cáñamo (50 pies)',
  'rope-silk-50-feet': 'cuerda de seda (50 pies)',
  'sack': 'saco',
  'scale-merchants': 'balanza de mercader',
  'sealing-wax': 'lacre',
  'shovel': 'pala',
  'signal-whistle': 'silbato',
  'signet-ring': 'anillo de sello',
  'small-knife': 'cuchillo pequeño',
  'soap': 'jabón',
  'spellbook': 'libro de conjuros',
  'spike-iron': 'clavo de hierro',
  'spyglass': 'catalejo',
  'string-10-feet': 'cordel (10 pies)',
  'tent-two-person': 'tienda para dos',
  'tinderbox': 'yesquero',
  'torch': 'antorcha',
  'vestments': 'vestiduras',
  'vial': 'vial',
  'waterskin': 'odre',
  'whetstone': 'piedra de afilar',
  // Ammunition.
  'arrow': 'flecha',
  'blowgun-needle': 'aguja de cerbatana',
  'crossbow-bolt': 'virote de ballesta',
  'sling-bullet': 'bala de honda',
  // Arcane, druidic and holy foci.
  'crystal': 'cristal',
  'orb': 'orbe',
  'rod': 'vara',
  'staff': 'bastón',
  'wand': 'varita',
  'sprig-of-mistletoe': 'ramita de muérdago',
  'totem': 'tótem',
  'wooden-staff': 'bastón de madera',
  'yew-wand': 'varita de tejo',
  'amulet': 'amuleto',
  'emblem': 'emblema',
  'reliquary': 'relicario',
  // Kits and tools.
  'thieves-tools': 'herramientas de ladrón',
  'climbers-kit': 'equipo de escalada',
  'disguise-kit': 'equipo de disfraz',
  'forgery-kit': 'equipo de falsificación',
  'healers-kit': 'equipo de sanador',
  'herbalism-kit': 'equipo de herborista',
  'mess-kit': 'equipo de cocina',
  'poisoners-kit': 'equipo de envenenador',
  // Equipment packs.
  'burglars-pack': 'paquete de ladrón',
  'diplomats-pack': 'paquete de diplomático',
  'dungeoneers-pack': 'paquete de explorador de mazmorras',
  'entertainers-pack': 'paquete de artista',
  'explorers-pack': 'paquete de explorador',
  'priests-pack': 'paquete de sacerdote',
  'scholars-pack': 'paquete de erudito',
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

/// The subtypes of the SRD creatures ("Humanoide (goblinoide)"), lower case.
/// One missing here shows as the content gives it.
const glossaryCreatureSubtypes = {
  'any-race': 'cualquier raza',
  'demon': 'demonio',
  'devil': 'diablo',
  'dwarf': 'enano',
  'elf': 'elfo',
  'gnoll': 'gnoll',
  'gnome': 'gnomo',
  'goblinoid': 'goblinoide',
  'grimlock': 'grimlock',
  'human': 'humano',
  'kobold': 'kobold',
  'lizardfolk': 'hombre lagarto',
  'orc': 'orco',
  'sahuagin': 'sahuagin',
  'shapechanger': 'cambiaformas',
  'titan': 'titán',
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
  GlossaryGroup.magicItems => glossaryMagicItems,
  GlossaryGroup.conditions => glossaryConditions,
  GlossaryGroup.magicSchools => glossaryMagicSchools,
  GlossaryGroup.sizes => glossarySizes,
  GlossaryGroup.creatureTypes => glossaryCreatureTypes,
  GlossaryGroup.creatureSubtypes => glossaryCreatureSubtypes,
  GlossaryGroup.languages => glossaryLanguages,
  GlossaryGroup.coins => glossaryCoins,
};

/// The SRD-style index of an English [name]: lower case, without
/// apostrophes or parentheses, with spaces and commas turned into hyphens
/// ("Crossbow, light" → "crossbow-light", "Hill Dwarf" → "hill-dwarf",
/// "Rope, hempen (50 feet)" → "rope-hempen-50-feet", "1,000" → "1000").
String glossaryIndexOf(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll(RegExp("['’()]"), '')
    .replaceAll(RegExp(r'(?<=\d),(?=\d)'), '')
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

/// Proficiencies of the SRD that name a whole group of equipment.
const _proficiencyGroups = {'all-armor': 'todas las armaduras'};

/// A weapon proficiency in the plural with its qualifier first ("Hand
/// crossbows"): the index of the weapon ("crossbow-hand").
final _qualifiedPlural = RegExp(r'^(hand|light|heavy)-crossbows$');

/// A proficiency of a class or race as the SRD names it, in Spanish: an
/// equipment category ("Simple Weapons" → "armas simples", "Shields" →
/// "escudos"), "All armor" → "todas las armaduras", a tool ("Herbalism Kit"
/// → "equipo de herborista") or a weapon in the plural ("Daggers" →
/// "dagas", "Crossbows, light" → "ballestas ligeras", "Hand crossbows" →
/// "ballestas de mano"), lower case. Anything else (a skill, a pack's own
/// proficiency) stays as the content gives it.
String proficiencyLabel(String name) {
  final index = glossaryIndexOf(name);
  final group =
      _proficiencyGroups[index] ?? glossaryTerm(GlossaryGroup.equipmentCategories, index: index);
  if (group != null) return group;
  final item = glossaryItems[index];
  if (item != null) return item;
  final qualified = _qualifiedPlural.firstMatch(index);
  final singular = qualified != null
      ? 'crossbow-${qualified[1]}'
      : index.replaceFirstMapped(RegExp(r'^([a-z]+)s(?=-|$)'), (m) => m[1]!);
  final weapon = glossaryItems[singular];
  return weapon == null ? name : spanishPlural(weapon);
}

/// [names] of proficiencies in Spanish, joined as a label ("Armadura
/// ligera, escudos, dagas").
String proficienciesLabel(Iterable<String> names) =>
    capitalizeFirst(names.map(proficiencyLabel).join(', '));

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

// -- Units of the spell fields -------------------------------------------------

/// The units of the casting time, range and duration of the SRD spells, with
/// their singular and plural in Spanish ("1 action" → "1 acción", "150 feet"
/// → "150 pies").
const glossaryUnits = <String, ({String one, String many})>{
  'action': (one: 'acción', many: 'acciones'),
  'bonus action': (one: 'acción adicional', many: 'acciones adicionales'),
  'reaction': (one: 'reacción', many: 'reacciones'),
  'round': (one: 'asalto', many: 'asaltos'),
  'minute': (one: 'minuto', many: 'minutos'),
  'hour': (one: 'hora', many: 'horas'),
  'day': (one: 'día', many: 'días'),
  'week': (one: 'semana', many: 'semanas'),
  'year': (one: 'año', many: 'años'),
  'foot': (one: 'pie', many: 'pies'),
  'mile': (one: 'milla', many: 'millas'),
};

/// The whole values of those fields that are a word, not an amount, as a
/// label ("Touch" → "Toque", "Instantaneous" → "Instantánea").
const glossarySpellMeasures = {
  'instantaneous': 'Instantánea',
  'self': 'Personal',
  'touch': 'Toque',
  'sight': 'Vista',
  'unlimited': 'Ilimitado',
  'special': 'Especial',
  'until dispelled': 'Hasta que se disipe',
  'until dispelled or triggered': 'Hasta que se disipe o se active',
};

/// The shapes of an area ("Self (15-foot cone)" → "Personal (cono de 15 pies)").
const glossaryAreaShapes = {
  'cone': 'cono',
  'cube': 'cubo',
  'cylinder': 'cilindro',
  'line': 'línea',
  'radius': 'radio',
  'sphere': 'esfera',
  'hemisphere': 'semiesfera',
};

/// "N unit(s)" in Spanish, or null when [amount] and [unit] are not that.
String? _amountOf(String amount, String unit) {
  final singular = unit == 'feet'
      ? 'foot'
      : unit.endsWith('s')
      ? unit.substring(0, unit.length - 1)
      : unit;
  final term = glossaryUnits[singular];
  if (term == null) return null;
  return '$amount ${amount == '1' ? term.one : term.many}';
}

/// A casting time, range or duration in Spanish when the glossary knows its
/// words: "1 action" → "1 acción", "150 feet" → "150 pies", "Up to 1 minute"
/// → "Hasta 1 minuto", "Concentration, up to 1 hour" → "Concentración, hasta
/// 1 hora", "Self (15-foot cone)" → "Personal (cono de 15 pies)". Anything
/// else (the conditions of a reaction, a content pack's own text) stays as
/// the content gives it.
String spellMeasureLabel(String text) {
  final value = text.trim();
  final lower = value.toLowerCase();
  if (glossarySpellMeasures[lower] case final word?) return word;

  final amount = RegExp(r'^(\d+) ([a-z ]+?)$').firstMatch(lower);
  if (amount != null) return _amountOf(amount[1]!, amount[2]!) ?? value;

  final upTo = RegExp(r'^(concentration, )?up to (\d+) ([a-z ]+?)$').firstMatch(lower);
  if (upTo != null) {
    final measure = _amountOf(upTo[2]!, upTo[3]!);
    if (measure == null) return value;
    return upTo[1] == null ? 'Hasta $measure' : 'Concentración, hasta $measure';
  }

  final area = RegExp(r'^self \((\d+)-(foot|mile)(?:-radius)? ([a-z]+)\)$').firstMatch(lower);
  if (area != null) {
    final shape = glossaryAreaShapes[area[3]!];
    final measure = _amountOf(area[1]!, area[2]!);
    if (shape == null || measure == null) return value;
    return 'Personal ($shape de $measure)';
  }
  return value;
}

// -- Class features ------------------------------------------------------------

/// The Spanish name of an SRD class feature and the name the SRD gives it.
typedef FeatureTerm = ({String original, String es});

/// The SRD class features the combat panels name in Spanish, keyed by the
/// index of their base name: what comes before a parenthesis ("Action Surge
/// (1 use)" → `action-surge`). The original is the SRD name, shown attenuated
/// next to the Spanish one ("Segundo aliento · *Second Wind*", ADR 0013).
/// Only SRD features: the features of a content pack keep their name.
const glossaryFeatures = <String, FeatureTerm>{
  'rage': (original: 'Rage', es: 'Furia'),
  'unarmored-defense': (original: 'Unarmored Defense', es: 'Defensa sin armadura'),
  'reckless-attack': (original: 'Reckless Attack', es: 'Ataque temerario'),
  'brutal-critical': (original: 'Brutal Critical', es: 'Crítico brutal'),
  'bardic-inspiration': (original: 'Bardic Inspiration', es: 'Inspiración bárdica'),
  'song-of-rest': (original: 'Song of Rest', es: 'Canción de descanso'),
  'channel-divinity': (original: 'Channel Divinity', es: 'Canalizar divinidad'),
  'divine-intervention': (original: 'Divine Intervention', es: 'Intervención divina'),
  'wild-shape': (original: 'Wild Shape', es: 'Forma salvaje'),
  'natural-recovery': (original: 'Natural Recovery', es: 'Recuperación natural'),
  'second-wind': (original: 'Second Wind', es: 'Segundo aliento'),
  'action-surge': (original: 'Action Surge', es: 'Oleada de acción'),
  'indomitable': (original: 'Indomitable', es: 'Indomable'),
  'extra-attack': (original: 'Extra Attack', es: 'Ataque adicional'),
  'martial-arts': (original: 'Martial Arts', es: 'Artes marciales'),
  'ki': (original: 'Ki', es: 'Ki'),
  'flurry-of-blows': (original: 'Flurry of Blows', es: 'Ráfaga de golpes'),
  'patient-defense': (original: 'Patient Defense', es: 'Defensa paciente'),
  'step-of-the-wind': (original: 'Step of the Wind', es: 'Paso del viento'),
  'stunning-strike': (original: 'Stunning Strike', es: 'Golpe aturdidor'),
  'deflect-missiles': (original: 'Deflect Missiles', es: 'Desviar proyectiles'),
  'slow-fall': (original: 'Slow Fall', es: 'Caída lenta'),
  'unarmored-movement': (original: 'Unarmored Movement', es: 'Movimiento sin armadura'),
  'divine-sense': (original: 'Divine Sense', es: 'Sentido divino'),
  'aura-of-protection': (original: 'Aura of Protection', es: 'Aura de protección'),
  'lay-on-hands': (original: 'Lay on Hands', es: 'Imposición de manos'),
  'divine-smite': (original: 'Divine Smite', es: 'Castigo divino'),
  'favored-enemy': (original: 'Favored Enemy', es: 'Enemigo predilecto'),
  'natural-explorer': (original: 'Natural Explorer', es: 'Explorador natural'),
  'sneak-attack': (original: 'Sneak Attack', es: 'Ataque furtivo'),
  'cunning-action': (original: 'Cunning Action', es: 'Acción astuta'),
  'uncanny-dodge': (original: 'Uncanny Dodge', es: 'Esquiva asombrosa'),
  'evasion': (original: 'Evasion', es: 'Evasión'),
  'flexible-casting': (original: 'Flexible Casting', es: 'Magia flexible'),
  'eldritch-invocations': (original: 'Eldritch Invocations', es: 'Invocaciones sobrenaturales'),
  'mystic-arcanum': (original: 'Mystic Arcanum', es: 'Arcano místico'),
  'arcane-recovery': (original: 'Arcane Recovery', es: 'Recuperación arcana'),
};

/// The Spanish name of the SRD feature [key] of [glossaryFeatures], as a
/// panel titles it ("Segundo aliento"); [key] itself if it is not there.
String featureLabel(String key) => glossaryFeatures[key]?.es ?? key;

/// The SRD name of the feature [key] ("Second Wind"), shown attenuated next
/// to [featureLabel]; null when it is not in the glossary.
String? featureOriginal(String key) => glossaryFeatures[key]?.original;

/// The Spanish name of a class feature as the content names it ([name]:
/// "Action Surge (2 uses)" → "Oleada de acción (2 usos)"); null when the
/// glossary does not know it, and then the interface shows [name]. A name
/// with a colon ("Channel Divinity: Turn Undead") names an option of its own
/// and stays as it is, as does one whose parenthesis is not one of the usual
/// SRD forms.
String? featureTerm(String name) {
  final trimmed = name.trim();
  if (trimmed.contains(':')) return null;
  final match = RegExp(r'^(.*?)\s*(?:\((.*)\))?$').firstMatch(trimmed);
  if (match == null) return null;
  final term = glossaryFeatures[glossaryIndexOf(match[1]!)];
  if (term == null) return null;
  final suffix = match[2];
  if (suffix == null) return term.es;
  final spanish = _featureSuffix(suffix.trim());
  return spanish == null ? null : '${term.es} ($spanish)';
}

/// The parenthesis of an SRD feature name in Spanish ("2 uses" → "2 usos",
/// "1/rest" → "1/descanso", "6th level" → "nivel 6"); null for any other.
String? _featureSuffix(String suffix) {
  String count(String n, String one, String many) => n == '1' ? '1 $one' : '$n $many';
  const flight = {
    ', no flying or swim speed': ', sin velocidad de vuelo ni de nado',
    ', no flying speed': ', sin velocidad de vuelo',
  };
  final rules = <(RegExp, String Function(RegExpMatch m))>[
    (RegExp(r'^(d\d+|\d+)$'), (m) => m[1]!),
    (RegExp(r'^(\d+) uses?$'), (m) => count(m[1]!, 'uso', 'usos')),
    (RegExp(r'^(\d+) (?:die|dice)$'), (m) => count(m[1]!, 'dado', 'dados')),
    (RegExp(r'^(\d+)/rest$'), (m) => '${m[1]}/descanso'),
    (RegExp(r'^(\d+) terrain types?$'), (m) => count(m[1]!, 'tipo de terreno', 'tipos de terreno')),
    (RegExp(r'^(\d+) types?$'), (m) => count(m[1]!, 'tipo', 'tipos')),
    (RegExp(r'^(\d+) enem(?:y|ies)$'), (m) => count(m[1]!, 'enemigo', 'enemigos')),
    (RegExp(r'^(\d+)(?:st|nd|rd|th) level$'), (m) => 'nivel ${m[1]}'),
    (
      RegExp(r'^CR ([\d/]+) or below(, no flying or swim speed|, no flying speed)?$'),
      (m) => 'VD ${m[1]} o menos${flight[m[2]] ?? ''}',
    ),
  ];
  for (final (pattern, translate) in rules) {
    final m = pattern.firstMatch(suffix);
    if (m != null) return translate(m);
  }
  return null;
}
