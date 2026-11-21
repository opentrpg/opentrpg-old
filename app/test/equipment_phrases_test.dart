import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/step_equipment.dart';
import 'package:opentrpg_dnd5e/i18n/spanish_phrases.dart';

/// The SRD content pack of the server in this repository.
Map<String, dynamic> _srdPack() {
  var dir = Directory.current.absolute;
  while (true) {
    final file = File('${dir.path}/server/src/Systems/Dnd5e/seed/srd-5.1.pack.json');
    if (file.existsSync()) return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('srd-5.1.pack.json not found');
    dir = parent;
  }
}

StartingEquipment _kitOf(String classIndex) {
  final classes = (_srdPack()['classes'] as List).cast<Map<String, dynamic>>();
  final json = classes.firstWhere((c) => c['index'] == classIndex);
  return StartingEquipment.fromJson(json['startingEquipment'] as Map<String, dynamic>);
}

void main() {
  group('gramática', () {
    test('plural, artículo y número', () {
      expect(spanishPlural('espada larga'), 'espadas largas');
      expect(spanishPlural('hacha de mano'), 'hachas de mano');
      expect(spanishPlural('bastón'), 'bastones');
      expect(spanishPlural('hoz'), 'hoces');
      expect(spanishPlural('gran hacha'), 'grandes hachas');
      expect(spanishPlural('arma marcial cuerpo a cuerpo'), 'armas marciales cuerpo a cuerpo');
      expect(spanishCount(1, 'escudo'), 'un escudo');
      expect(spanishCount(1, 'cota de malla'), 'una cota de malla');
      expect(spanishCount(1, 'arma marcial'), 'un arma marcial');
      expect(spanishCount(1, 'hacha de mano'), 'un hacha de mano');
      expect(spanishCount(2, 'arma marcial', plural: 'armas marciales'), 'dos armas marciales');
      expect(spanishCount(20, 'flecha'), '20 flechas');
      expect(spanishList(['a', 'b', 'c']), 'a, b y c');
    });
  });

  group('equipo inicial del SRD', () {
    test('el guerrero', () {
      final choices = _kitOf('fighter').choices;
      final weapons = choices[1];
      expect(equipmentOptionTitle(weapons.options[0]), 'Un arma marcial y un escudo');
      expect(equipmentOptionTitle(weapons.options[1]), 'Dos armas marciales');
      expect(
        equipmentChoiceHeading(weapons),
        '(a) un arma marcial y un escudo o (b) dos armas marciales',
      );
      // A label the glossary knows is the item's name.
      expect(equipmentOptionTitle(choices[0].options[0]), 'Cota de malla');
      expect(equipmentOptionTitle(choices[2].options[1]), 'Dos hachas de mano');
    });

    test('el clérigo conserva "si eres competente"', () {
      final choices = _kitOf('cleric').choices;
      final warhammer = choices
          .expand((c) => c.options)
          .firstWhere((o) => o.label.startsWith('Warhammer'));
      expect(equipmentOptionTitle(warhammer), 'Un martillo de guerra (si eres competente)');
    });

    test('lo que el glosario no conoce se queda como viene', () {
      const option = StartingEquipmentOption(
        label: 'A vorpal teacup and a shield',
        items: [
          StartingItem(item: 'vorpal-teacup', name: 'Vorpal teacup'),
          StartingItem(item: 'shield', name: 'Shield'),
        ],
      );
      expect(composedEquipmentOption(option), isNull);
      expect(equipmentOptionTitle(option), 'A vorpal teacup and a shield');
      const choice = StartingEquipmentChoice(
        description: '(a) a vorpal teacup and a shield or (b) two martial weapons',
        options: [
          option,
          StartingEquipmentOption(
            label: 'Two martial weapons',
            categories: [StartingCategoryPick(category: 'martial-weapons', name: 'Martial', choose: 2)],
          ),
        ],
      );
      expect(equipmentChoiceHeading(choice), choice.description);
      // Without structured data, the label as given.
      expect(
        equipmentOptionTitle(const StartingEquipmentOption(label: 'Anything you like')),
        'Anything you like',
      );
    });
  });
}
