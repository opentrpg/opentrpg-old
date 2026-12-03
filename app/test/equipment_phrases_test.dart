import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/wizard/step_equipment.dart';
import 'package:opentrpg_dnd5e/i18n/spanish_phrases.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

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
  late Dnd5eLocalizations l;

  setUpAll(() async {
    l = await Dnd5eLocalizations.delegate.load(const Locale('en'));
  });

  group('grammar', () {
    test('plural, article and number', () {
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

  group('SRD starting equipment', () {
    test('the fighter', () {
      final choices = _kitOf('fighter').choices;
      final weapons = choices[1];
      expect(equipmentOptionTitle(l, weapons.options[0]), 'Un arma marcial y un escudo');
      expect(equipmentOptionTitle(l, weapons.options[1]), 'Dos armas marciales');
      expect(
        equipmentChoiceHeading(l, weapons),
        '(a) un arma marcial y un escudo or (b) dos armas marciales',
      );
      expect(equipmentOptionTitle(l, choices[0].options[0]), 'Cota de malla');
      expect(equipmentOptionTitle(l, choices[2].options[1]), 'Dos hachas de mano');
    });

    test('the cleric keeps "if proficient"', () {
      final choices = _kitOf('cleric').choices;
      final warhammer = choices
          .expand((c) => c.options)
          .firstWhere((o) => o.label.startsWith('Warhammer'));
      expect(equipmentOptionTitle(l, warhammer), 'Un martillo de guerra (if proficient)');
    });

    test('what the glossary does not know stays as it comes', () {
      const option = StartingEquipmentOption(
        label: 'A vorpal teacup and a shield',
        items: [
          StartingItem(item: 'vorpal-teacup', name: 'Vorpal teacup'),
          StartingItem(item: 'shield', name: 'Shield'),
        ],
      );
      expect(composedEquipmentOption(l, option), isNull);
      expect(equipmentOptionTitle(l, option), 'A vorpal teacup and a shield');
      const choice = StartingEquipmentChoice(
        description: '(a) a vorpal teacup and a shield or (b) two martial weapons',
        options: [
          option,
          StartingEquipmentOption(
            label: 'Two martial weapons',
            categories: [
              StartingCategoryPick(category: 'martial-weapons', name: 'Martial', choose: 2),
            ],
          ),
        ],
      );
      expect(equipmentChoiceHeading(l, choice), choice.description);
      expect(
        equipmentOptionTitle(l, const StartingEquipmentOption(label: 'Anything you like')),
        'Anything you like',
      );
    });
  });
}
