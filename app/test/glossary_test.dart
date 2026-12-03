import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'helpers/glossary_helpers.dart';

void main() {
  group('cobertura del SRD', () {
    test('clases y subclases', () {
      expectCovered(GlossaryGroup.classes, srdIndexes('Classes'));
      expectCovered(GlossaryGroup.subclasses, srdIndexes('Subclasses'));
    });

    test('razas y subrazas', () {
      expectCovered(GlossaryGroup.races, srdIndexes('Races'));
      expectCovered(GlossaryGroup.subraces, srdIndexes('Subraces'));
    });

    test('tipos de daño, propiedades, condiciones, escuelas e idiomas', () {
      expect(srdIndexes('Damage-Types'), hasLength(13));
      expectCovered(GlossaryGroup.damageTypes, srdIndexes('Damage-Types'));
      expectCovered(GlossaryGroup.weaponProperties, srdIndexes('Weapon-Properties'));
      expect(srdIndexes('Conditions'), hasLength(15));
      expectCovered(GlossaryGroup.conditions, srdIndexes('Conditions'));
      expect(srdIndexes('Magic-Schools'), hasLength(8));
      expectCovered(GlossaryGroup.magicSchools, srdIndexes('Magic-Schools'));
      expectCovered(GlossaryGroup.languages, srdIndexes('Languages'));
    });

    test('armas y armaduras mundanas y sus categorías', () {
      final gear = [
        for (final e in srdSeedFile('Equipment'))
          if (const ['weapon', 'armor'].contains((e['equipment_category'] as Map)['index'])) e,
      ];
      expect(gear, hasLength(50));
      expectCovered(GlossaryGroup.items, [for (final e in gear) e['index'] as String]);
      for (final e in gear) {
        expect(
          glossaryTerm(GlossaryGroup.items, name: e['name'] as String, language: 'es'),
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
        for (final c in srdSeedFile('Equipment-Categories'))
          if (RegExp(r'weapon|armor|shield').hasMatch(c['index'] as String)) c['index'] as String,
      };
      expectCovered(GlossaryGroup.equipmentCategories, categories);
    });

    test('el equipo de aventura mundano', () {
      final gear = [
        for (final e in srdSeedFile('Equipment'))
          if ((e['equipment_category'] as Map)['index'] == 'adventuring-gear') e,
      ];
      expect(gear.length, greaterThan(100));
      expectCovered(GlossaryGroup.items, [for (final e in gear) e['index'] as String]);
      for (final e in gear) {
        expect(
          glossaryTerm(GlossaryGroup.items, name: e['name'] as String, language: 'es'),
          isNotNull,
          reason: e['name'] as String,
        );
      }
      expect(
        localizedTerm(
          GlossaryGroup.items,
          'Rope, hempen (50 feet)',
          capitalize: true,
          language: 'es',
        ),
        'Cuerda de cáñamo (50 pies)',
      );
      expect(glossaryIndexOf('Ball bearings (bag of 1,000)'), 'ball-bearings-bag-of-1000');
      expect(
        localizedTerm(GlossaryGroup.items, 'Rope of Climbing', language: 'es'),
        'Rope of Climbing',
      );
    });

    test('las competencias de armas, armaduras y herramientas de las clases', () {
      final names = {
        for (final c in srdSeedFile('Classes'))
          for (final p in (c['proficiencies'] as List).cast<Map<String, dynamic>>())
            if (!(p['index'] as String).startsWith('saving-throw') &&
                !(p['index'] as String).startsWith('skill-'))
              p['name'] as String,
      };
      expect(names, isNotEmpty);
      for (final name in names) {
        expect(proficiencyLabel(name, language: 'es'), isNot(name), reason: name);
      }
      String es(String name) => proficiencyLabel(name, language: 'es');
      expect(es('Daggers'), 'dagas');
      expect(es('Crossbows, light'), 'ballestas ligeras');
      expect(es('Hand crossbows'), 'ballestas de mano');
      expect(es('Quarterstaffs'), 'bastones');
      expect(es('Sickles'), 'hoces');
      expect(es('All armor'), 'todas las armaduras');
      expect(es('Martial Weapons'), 'armas marciales');
      expect(es('Shields'), 'escudos');
      expect(es('Herbalism Kit'), 'equipo de herborista');
      expect(es('Silver Gauntlets'), 'Silver Gauntlets');
      expect(
        proficienciesLabel(['Light Armor', 'Shields'], language: 'es'),
        'Armadura ligera, escudos',
      );
    });

    test('tamaños y tipos de criatura', () {
      final monsters = srdSeedFile('Monsters');
      expectCovered(GlossaryGroup.sizes, {
        for (final m in monsters) glossaryIndexOf(m['size'] as String),
      });
      expectCovered(GlossaryGroup.creatureTypes, {
        for (final m in monsters)
          if (!(m['type'] as String).startsWith('swarm of ')) glossaryIndexOf(m['type'] as String),
      });
      expect(glossarySizes, hasLength(6));
      expect(glossaryCreatureTypes, hasLength(14));
    });

    test('tiempo de lanzamiento, alcance y duración de los hechizos', () {
      final spells = srdSeedFile('Spells');
      expect(spells, isNotEmpty);
      final english = RegExp(
        r'\b(action|bonus|reaction|round|minutes?|hours?|days?|feet|foot|miles?|self|touch|'
        r'sight|unlimited|special|instantaneous|until|dispelled|up to)\b',
        caseSensitive: false,
      );
      for (final field in ['casting_time', 'range', 'duration']) {
        for (final value in {for (final s in spells) s[field] as String}) {
          final label = spellMeasureLabel(value, language: 'es');
          expect(label, isNot(contains(english)), reason: '$field: "$value" → "$label"');
        }
      }
      String es(String text) => spellMeasureLabel(text, language: 'es');
      expect(es('1 action'), '1 acción');
      expect(es('1 bonus action'), '1 acción adicional');
      expect(es('150 feet'), '150 pies');
      expect(es('1 mile'), '1 milla');
      expect(es('Up to 1 minute'), 'Hasta 1 minuto');
      expect(es('Concentration, up to 1 hour'), 'Concentración, hasta 1 hora');
      expect(es('Instantaneous'), 'Instantánea');
      expect(es('Self (15-foot cone)'), 'Personal (cono de 15 pies)');
      expect(es('Self (30-foot radius)'), 'Personal (radio de 30 pies)');
      expect(
        es('1 reaction, which you take when you fall'),
        '1 reaction, which you take when you fall',
      );
    });

    test('los tipos de objeto mágico', () {
      expectCovered(GlossaryGroup.equipmentCategories, {
        for (final i in srdSeedFile('Magic-Items'))
          glossaryIndexOf((i['equipment_category'] as Map)['name'] as String),
      });
      expect(
        localizedTerm(
          GlossaryGroup.equipmentCategories,
          'Wondrous Item',
          capitalize: true,
          language: 'es',
        ),
        'Objeto maravilloso',
      );
    });

    test('los objetos mágicos, en español y encontrables por los dos nombres', () {
      expectCovered(GlossaryGroup.magicItems, {
        for (final i in srdSeedFile('Magic-Items')) i['index'] as String,
      });
      expect(
        localizedTerm(GlossaryGroup.magicItems, 'Bag of Holding', capitalize: true, language: 'es'),
        'Bolsa de contención',
      );
      expect(
        glossaryIndexesMatching(GlossaryGroup.magicItems, 'bolsa de contencion', language: 'es'),
        contains('bag-of-holding'),
      );
    });

    test('los temas de clase usan el glosario', () {
      for (final index in srdIndexes('Classes')) {
        expect(classThemes[index]!.labelEs, glossaryClasses[index]);
      }
    });
  });
}
