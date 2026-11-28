import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

/// The `seed/srd` folder of the server in this repository.
Directory _srdSeed() {
  var dir = Directory.current.absolute;
  while (true) {
    final server = Directory('${dir.path}/server');
    if (server.existsSync()) {
      final found = server
          .listSync(recursive: true, followLinks: false)
          .whereType<Directory>()
          .where((d) => d.path.replaceAll('\\', '/').endsWith('seed/srd'))
          .firstOrNull;
      if (found != null) return found;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('seed/srd not found');
    dir = parent;
  }
}

List<Map<String, dynamic>> _seed(String name) {
  final file = File('${_srdSeed().path}/5e-SRD-$name.json');
  return (jsonDecode(file.readAsStringSync()) as List).cast<Map<String, dynamic>>();
}

List<String> _indexes(String name) => [for (final e in _seed(name)) e['index'] as String];

void _expectCovered(GlossaryGroup group, Iterable<String> indexes) {
  final terms = glossaryOf(group);
  final missing = [
    for (final i in indexes)
      if (!terms.containsKey(i)) i,
  ];
  expect(missing, isEmpty, reason: '$group sin traducción');
  for (final i in indexes) {
    expect(terms[i]!.trim(), isNotEmpty, reason: '$group: $i');
  }
}

void main() {
  group('cobertura del SRD', () {
    test('clases y subclases', () {
      _expectCovered(GlossaryGroup.classes, _indexes('Classes'));
      _expectCovered(GlossaryGroup.subclasses, _indexes('Subclasses'));
    });

    test('razas y subrazas', () {
      _expectCovered(GlossaryGroup.races, _indexes('Races'));
      _expectCovered(GlossaryGroup.subraces, _indexes('Subraces'));
    });

    test('tipos de daño, propiedades, condiciones, escuelas e idiomas', () {
      expect(_indexes('Damage-Types'), hasLength(13));
      _expectCovered(GlossaryGroup.damageTypes, _indexes('Damage-Types'));
      _expectCovered(GlossaryGroup.weaponProperties, _indexes('Weapon-Properties'));
      expect(_indexes('Conditions'), hasLength(15));
      _expectCovered(GlossaryGroup.conditions, _indexes('Conditions'));
      expect(_indexes('Magic-Schools'), hasLength(8));
      _expectCovered(GlossaryGroup.magicSchools, _indexes('Magic-Schools'));
      _expectCovered(GlossaryGroup.languages, _indexes('Languages'));
    });

    test('armas y armaduras mundanas y sus categorías', () {
      final gear = [
        for (final e in _seed('Equipment'))
          if (const ['weapon', 'armor'].contains((e['equipment_category'] as Map)['index'])) e,
      ];
      expect(gear, hasLength(50));
      _expectCovered(GlossaryGroup.items, [for (final e in gear) e['index'] as String]);
      // Also by the name the server sends ("Crossbow, light").
      for (final e in gear) {
        expect(
          glossaryTerm(GlossaryGroup.items, name: e['name'] as String),
          isNotNull,
          reason: e['name'] as String,
        );
      }
      final categories = {
        for (final e in gear) ...[
          if (e['category_range'] != null) glossaryIndexOf(e['category_range'] as String),
          if (e['armor_category'] != null) glossaryIndexOf(e['armor_category'] as String),
          if (e['weapon_category'] != null) glossaryIndexOf(e['weapon_category'] as String),
          if (e['weapon_range'] != null) glossaryIndexOf(e['weapon_range'] as String),
        ],
        for (final c in _seed('Equipment-Categories'))
          if (RegExp(r'weapon|armor|shield').hasMatch(c['index'] as String)) c['index'] as String,
      };
      _expectCovered(GlossaryGroup.equipmentCategories, categories);
    });

    test('el equipo de aventura mundano', () {
      final gear = [
        for (final e in _seed('Equipment'))
          if ((e['equipment_category'] as Map)['index'] == 'adventuring-gear') e,
      ];
      expect(gear.length, greaterThan(100));
      _expectCovered(GlossaryGroup.items, [for (final e in gear) e['index'] as String]);
      // Also by the name the server sends ("Rope, hempen (50 feet)").
      for (final e in gear) {
        expect(
          glossaryTerm(GlossaryGroup.items, name: e['name'] as String),
          isNotNull,
          reason: e['name'] as String,
        );
      }
      expect(
        localizedTerm(GlossaryGroup.items, 'Rope, hempen (50 feet)', capitalize: true),
        'Cuerda de cáñamo (50 pies)',
      );
      expect(glossaryIndexOf('Ball bearings (bag of 1,000)'), 'ball-bearings-bag-of-1000');
      // A magic item keeps its SRD name.
      expect(localizedTerm(GlossaryGroup.items, 'Rope of Climbing'), 'Rope of Climbing');
    });

    test('las competencias de armas, armaduras y herramientas de las clases', () {
      final names = {
        for (final c in _seed('Classes'))
          for (final p in (c['proficiencies'] as List).cast<Map<String, dynamic>>())
            if (!(p['index'] as String).startsWith('saving-throw') &&
                !(p['index'] as String).startsWith('skill-'))
              p['name'] as String,
      };
      expect(names, isNotEmpty);
      for (final name in names) {
        expect(proficiencyLabel(name), isNot(name), reason: name);
      }
      expect(proficiencyLabel('Daggers'), 'dagas');
      expect(proficiencyLabel('Crossbows, light'), 'ballestas ligeras');
      expect(proficiencyLabel('Hand crossbows'), 'ballestas de mano');
      expect(proficiencyLabel('Quarterstaffs'), 'bastones');
      expect(proficiencyLabel('Sickles'), 'hoces');
      expect(proficiencyLabel('All armor'), 'todas las armaduras');
      expect(proficiencyLabel('Martial Weapons'), 'armas marciales');
      expect(proficiencyLabel('Shields'), 'escudos');
      expect(proficiencyLabel('Herbalism Kit'), 'equipo de herborista');
      expect(proficiencyLabel('Silver Gauntlets'), 'Silver Gauntlets');
      expect(proficienciesLabel(['Light Armor', 'Shields']), 'Armadura ligera, escudos');
    });

    test('tamaños y tipos de criatura', () {
      final beasts = _seed('Beasts');
      _expectCovered(GlossaryGroup.sizes, {
        for (final b in beasts) glossaryIndexOf(b['size'] as String),
      });
      _expectCovered(GlossaryGroup.creatureTypes, {
        for (final b in beasts) glossaryIndexOf(b['type'] as String),
      });
      expect(glossarySizes, hasLength(6));
      expect(glossaryCreatureTypes, hasLength(14));
    });

    test('tiempo de lanzamiento, alcance y duración de los hechizos', () {
      final spells = _seed('Spells');
      expect(spells, isNotEmpty);
      final english = RegExp(
        r'\b(action|bonus|reaction|round|minutes?|hours?|days?|feet|foot|miles?|self|touch|'
        r'sight|unlimited|special|instantaneous|until|dispelled|up to)\b',
        caseSensitive: false,
      );
      for (final field in ['casting_time', 'range', 'duration']) {
        for (final value in {for (final s in spells) s[field] as String}) {
          final label = spellMeasureLabel(value);
          expect(label, isNot(contains(english)), reason: '$field: "$value" → "$label"');
        }
      }
      expect(spellMeasureLabel('1 action'), '1 acción');
      expect(spellMeasureLabel('1 bonus action'), '1 acción adicional');
      expect(spellMeasureLabel('150 feet'), '150 pies');
      expect(spellMeasureLabel('1 mile'), '1 milla');
      expect(spellMeasureLabel('Up to 1 minute'), 'Hasta 1 minuto');
      expect(spellMeasureLabel('Concentration, up to 1 hour'), 'Concentración, hasta 1 hora');
      expect(spellMeasureLabel('Instantaneous'), 'Instantánea');
      expect(spellMeasureLabel('Self (15-foot cone)'), 'Personal (cono de 15 pies)');
      expect(spellMeasureLabel('Self (30-foot radius)'), 'Personal (radio de 30 pies)');
      // What the glossary does not know stays as the content gives it.
      expect(
        spellMeasureLabel('1 reaction, which you take when you fall'),
        '1 reaction, which you take when you fall',
      );
    });

    test('los tipos de objeto mágico', () {
      _expectCovered(GlossaryGroup.equipmentCategories, {
        for (final i in _seed('Magic-Items'))
          glossaryIndexOf((i['equipment_category'] as Map)['name'] as String),
      });
      expect(
        localizedTerm(GlossaryGroup.equipmentCategories, 'Wondrous Item', capitalize: true),
        'Objeto maravilloso',
      );
    });

    test('los objetos mágicos, en español y encontrables por los dos nombres', () {
      _expectCovered(GlossaryGroup.magicItems, {for (final i in _seed('Magic-Items')) i['index'] as String});
      expect(localizedTerm(GlossaryGroup.magicItems, 'Bag of Holding', capitalize: true), 'Bolsa de contención');
      expect(glossaryIndexesMatching(GlossaryGroup.magicItems, 'bolsa de contencion'), contains('bag-of-holding'));
    });

    test('los temas de clase usan el glosario', () {
      for (final index in _indexes('Classes')) {
        expect(classThemes[index]!.labelEs, glossaryClasses[index]);
      }
    });
  });

  group('consulta', () {
    test('sin huecos: un índice desconocido devuelve el original', () {
      expect(
        localizedTerm(GlossaryGroup.items, 'Vorpal Blade', index: 'vorpal-blade'),
        'Vorpal Blade',
      );
      expect(localizedTerm(GlossaryGroup.damageTypes, 'Sonic'), 'Sonic');
      expect(localizedTerm(GlossaryGroup.classes, '', index: 'artificer'), 'artificer');
      expect(classLabelOf('artificer', 'Artificer'), 'Artificer');
    });

    test('por índice o por nombre, con mayúscula de etiqueta', () {
      expect(localizedTerm(GlossaryGroup.items, 'Longsword'), 'espada larga');
      expect(localizedTerm(GlossaryGroup.items, 'Longsword', capitalize: true), 'Espada larga');
      expect(localizedTerm(GlossaryGroup.items, 'Crossbow, light'), 'ballesta ligera');
      expect(
        localizedTerm(GlossaryGroup.subraces, 'Hill Dwarf', capitalize: true),
        'Enano de las colinas',
      );
      expect(localizedTerm(GlossaryGroup.weaponProperties, 'Two-Handed'), 'a dos manos');
      expect(
        localizedTerm(GlossaryGroup.conditions, 'Poisoned', index: 'poisoned', capitalize: true),
        'Envenenado',
      );
      expect(classLabelOf('fighter', 'Fighter'), 'Guerrero');
    });

    test('localizedNames.es de un paquete sustituye al nombre', () {
      final json = {
        'index': 'gloomblade',
        'name': 'Gloomblade',
        'localizedNames': {'es': 'Hoja lúgubre'},
      };
      final localized = localizedNameOf(json);
      expect(localized, 'Hoja lúgubre');
      expect(
        localizedTerm(GlossaryGroup.items, 'Gloomblade', index: 'gloomblade', localized: localized),
        'Hoja lúgubre',
      );
      expect(classLabelOf('fighter', 'Fighter', localized: 'Luchador'), 'Luchador');
      expect(
        localizedNameOf({
          'localizedNames': {'en': 'x'},
        }),
        isNull,
      );
    });

    test('búsqueda por los dos nombres, sin acentos', () {
      expect(glossaryIndexesMatching(GlossaryGroup.items, 'espada larga'), ['longsword']);
      // The weapon and the arcane foci of the adventuring gear.
      expect(
        glossaryIndexesMatching(GlossaryGroup.items, 'BASTON'),
        ['quarterstaff', 'staff', 'wooden-staff'],
      );
      expect(matchesAnyName(['Longsword', 'espada larga'], 'longsword'), isTrue);
      expect(matchesAnyName(['Longsword', 'espada larga'], 'Espada'), isTrue);
      expect(matchesAnyName(['Longsword', 'espada larga'], 'hacha'), isFalse);
    });
  });

  group('monedas', () {
    test('las cinco monedas del SRD en español: pc, pp, pe, po y ppt', () {
      expect(glossaryCoins, {'cp': 'pc', 'sp': 'pp', 'ep': 'pe', 'gp': 'po', 'pp': 'ppt'});
      expect(glossaryCoinMetals.values, ['cobre', 'plata', 'electro', 'oro', 'platino']);
      expect(coinLabel('gp'), 'po');
      expect(coinLabel('GP'), 'po');
      expect(coinLabel('pp'), 'ppt');
      expect(coinLabel('zz'), 'zz');
      expect(goldCoinLabel, 'po');
    });

    test('formatea en cobre con las monedas pedidas, de mayor a menor', () {
      expect(formatCoins(0), '0 pc');
      expect(formatCoins(1550), '1 ppt 5 po 5 pp');
      expect(formatCoins(1234), '1 ppt 2 po 3 pp 4 pc');
      expect(formatCoins(-250), '-2 po 5 pp');
      expect(formatCoins(150, coins: coinValuesCp.keys), '1 po 1 pe');
      expect(formatCoins(150000, coins: const ['gp', 'sp', 'cp']), '1500 po');
    });
  });
}
