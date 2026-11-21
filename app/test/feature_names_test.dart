import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show OriginalNameSuffix;
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

/// The SRD features of the seed in this repository.
List<Map<String, dynamic>> _srdFeatures() {
  var dir = Directory.current.absolute;
  while (!Directory('${dir.path}/server').existsSync()) {
    dir = dir.parent;
  }
  final file = Directory('${dir.path}/server')
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .firstWhere((f) => f.path.replaceAll('\\', '/').endsWith('seed/srd/5e-SRD-Features.json'));
  return (jsonDecode(file.readAsStringSync()) as List).cast<Map<String, dynamic>>();
}

/// "Action Surge (1 use)" → "Action Surge".
String _base(String name) => name.split(RegExp(r' \(|:')).first.trim();

Map<String, dynamic> _fighter() =>
    makeCharacterJson(
        status: 'Active',
        classes: [
          {'classIndex': 'fighter', 'className': 'Fighter', 'level': 3},
        ],
        combat: makeCombatJson(
          resources: [
            {
              'id': 'f1',
              'key': 'second-wind',
              'name': 'Second Wind',
              'max': 1,
              'used': 0,
              'recharge': 'ShortRest',
              'isAuto': true,
            },
          ],
        ),
      )
      ..['features'] = [
        for (final (index, name, level) in [
          ('second-wind', 'Second Wind', 1),
          ('action-surge-1-use', 'Action Surge (1 use)', 2),
          ('ejemplo-golpe', 'Example Strike', 3),
        ])
          {
            'index': index,
            'name': name,
            'classIndex': 'fighter',
            'className': 'Fighter',
            'level': level,
            'requirements': [
              {'label': 'Nivel $level de Guerrero', 'state': 'met'},
            ],
          },
      ];

void main() {
  group('glosario de rasgos', () {
    test('cada entrada es un rasgo de clase del SRD con su nombre original', () {
      final bases = {for (final f in _srdFeatures()) _base(f['name'] as String)};
      for (final MapEntry(:key, :value) in glossaryFeatures.entries) {
        expect(bases, contains(value.original), reason: key);
        expect(glossaryIndexOf(value.original), key);
        expect(value.es.trim(), isNotEmpty, reason: key);
      }
    });

    test('todo rasgo del SRD con nombre traducido se traduce entero', () {
      final missing = <String>[];
      for (final f in _srdFeatures()) {
        final name = f['name'] as String;
        if (name.contains(':')) continue;
        if (!glossaryFeatures.containsKey(glossaryIndexOf(_base(name)))) continue;
        if (featureTerm(name) == null) missing.add(name);
      }
      expect(missing, isEmpty);
    });

    test('nombres con variante, opciones y rasgos desconocidos', () {
      expect(featureTerm('Second Wind'), 'Segundo aliento');
      expect(featureTerm('Action Surge (2 uses)'), 'Oleada de acción (2 usos)');
      expect(featureTerm('Indomitable (1 use)'), 'Indomable (1 uso)');
      expect(featureTerm('Brutal Critical (3 dice)'), 'Crítico brutal (3 dados)');
      expect(featureTerm('Bardic Inspiration (d8)'), 'Inspiración bárdica (d8)');
      expect(featureTerm('Channel Divinity (2/rest)'), 'Canalizar divinidad (2/descanso)');
      expect(featureTerm('Extra Attack (2)'), 'Ataque adicional (2)');
      expect(featureTerm('Mystic Arcanum (7th level)'), 'Arcano místico (nivel 7)');
      expect(
        featureTerm('Natural Explorer (2 terrain types)'),
        'Explorador natural (2 tipos de terreno)',
      );
      expect(featureTerm('Favored Enemy (3 enemies)'), 'Enemigo predilecto (3 enemigos)');
      expect(
        featureTerm('Wild Shape (CR 1/2 or below, no flying speed)'),
        'Forma salvaje (VD 1/2 o menos, sin velocidad de vuelo)',
      );
      // An option of its own and a feature the glossary does not know keep
      // their name.
      expect(featureTerm('Channel Divinity: Turn Undead'), isNull);
      expect(featureTerm('Example Strike'), isNull);
      expect(featureTerm('Second Wind (some variant)'), isNull);
    });

    test('los paneles toman el nombre del glosario', () {
      expect(featureLabel('second-wind'), 'Segundo aliento');
      expect(featureOriginal('second-wind'), 'Second Wind');
      expect(featureOriginal('no-such-feature'), isNull);
    });
  });

  testWidgets('el panel y Rasgos nombran igual: español y el original atenuado', (tester) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(800, 4000),
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [_fighter()])),
    );

    // Combat: "Segundo aliento · Second Wind" in the fighter's panel.
    await tester.tap(find.byKey(const Key('tab-combat')));
    await tester.pumpAndSettle();
    await openCombatSection(tester, 'actions');
    final panel = find.byKey(const Key('class-panel-fighter'));
    expect(find.descendant(of: panel, matching: find.text('Segundo aliento')), findsOneWidget);
    final original = find.descendant(of: panel, matching: find.text('Second Wind'));
    expect(original, findsOneWidget);
    final style = tester.widget<Text>(original).style!;
    expect(style.fontStyle, FontStyle.italic);
    expect(find.descendant(of: panel, matching: find.byType(OriginalNameSuffix)), findsWidgets);

    // Rasgos: the same name, the original after it; an unknown one as it is.
    await openDetailTab(tester, 'tab-traits');
    final second = find.byKey(const Key('sheet-feature-second-wind'));
    expect(find.descendant(of: second, matching: find.text('Segundo aliento')), findsOneWidget);
    expect(find.descendant(of: second, matching: find.text('Second Wind')), findsOneWidget);
    final surge = find.byKey(const Key('sheet-feature-action-surge-1-use'));
    expect(
      find.descendant(of: surge, matching: find.text('Oleada de acción (1 uso)')),
      findsOneWidget,
    );
    expect(find.descendant(of: surge, matching: find.text('Action Surge (1 use)')), findsOneWidget);
    final unknown = find.byKey(const Key('sheet-feature-ejemplo-golpe'));
    expect(find.descendant(of: unknown, matching: find.text('Example Strike')), findsOneWidget);
    expect(find.descendant(of: unknown, matching: find.byType(OriginalNameSuffix)), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
