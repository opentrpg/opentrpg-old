import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show OriginalNameSuffix;
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'class_panel_renderer_fixtures.dart' show fighterJson;
import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

Object? _srdSeed(String name) {
  var dir = Directory.current.absolute;
  while (!Directory('${dir.path}/server').existsSync()) {
    dir = dir.parent;
  }
  final file = Directory('${dir.path}/server')
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .firstWhere((f) => f.path.replaceAll('\\', '/').endsWith('seed/srd/$name'));
  return jsonDecode(file.readAsStringSync());
}

List<Map<String, dynamic>> _srdFeatures() =>
    (_srdSeed('5e-SRD-Features.json')! as List).cast<Map<String, dynamic>>();

Iterable<String> _names(Object? node) sync* {
  if (node is Map) {
    if (node['name'] case final String name) yield name;
    for (final value in node.values) {
      yield* _names(value);
    }
  } else if (node is List) {
    for (final value in node) {
      yield* _names(value);
    }
  }
}

String _base(String name) => name.split(RegExp(r' \(|:')).first.trim();

Map<String, dynamic> _fighter() =>
    makeCharacterJson(
        status: 'Active',
        classes: [
          {'classIndex': 'fighter', 'className': 'Fighter', 'level': 3},
        ],
        combat: {
          ...makeCombatJson(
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
          'panels': [fighterJson(level: 3)],
        },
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
  group('feature glossary', () {
    test('every entry is an SRD class feature or level choice with its original name', () {
      final bases = {
        for (final f in _srdFeatures()) _base(f['name'] as String),
        for (final n in _names(_srdSeed('level-choices.json'))) _base(n),
      };
      for (final MapEntry(:key, :value) in glossaryFeatures.entries) {
        expect(bases, contains(value.original), reason: key);
        expect(glossaryIndexOf(value.original), key);
        expect(value.es.trim(), isNotEmpty, reason: key);
      }
    });

    test('every SRD feature with a translated name is translated whole', () {
      final missing = <String>[];
      for (final f in _srdFeatures()) {
        final name = f['name'] as String;
        if (name.contains(':')) continue;
        if (!glossaryFeatures.containsKey(glossaryIndexOf(_base(name)))) continue;
        if (featureTerm(name, language: 'es') == null) missing.add(name);
      }
      expect(missing, isEmpty);
    });

    test('names with variant, options and unknown features', () {
      expect(featureTerm('Second Wind', language: 'es'), 'Segundo aliento');
      expect(featureTerm('Action Surge (2 uses)', language: 'es'), 'Oleada de acción (2 usos)');
      expect(featureTerm('Indomitable (1 use)', language: 'es'), 'Indomable (1 uso)');
      expect(featureTerm('Brutal Critical (3 dice)', language: 'es'), 'Crítico brutal (3 dados)');
      expect(featureTerm('Bardic Inspiration (d8)', language: 'es'), 'Inspiración bárdica (d8)');
      expect(
        featureTerm('Channel Divinity (2/rest)', language: 'es'),
        'Canalizar divinidad (2/descanso)',
      );
      expect(featureTerm('Extra Attack (2)', language: 'es'), 'Ataque adicional (2)');
      expect(featureTerm('Mystic Arcanum (7th level)', language: 'es'), 'Arcano místico (nivel 7)');
      expect(
        featureTerm('Natural Explorer (2 terrain types)', language: 'es'),
        'Explorador natural (2 tipos de terreno)',
      );
      expect(
        featureTerm('Favored Enemy (3 enemies)', language: 'es'),
        'Enemigo predilecto (3 enemigos)',
      );
      expect(
        featureTerm('Wild Shape (CR 1/2 or below, no flying speed)', language: 'es'),
        'Forma salvaje (VD 1/2 o menos, sin velocidad de vuelo)',
      );
      expect(featureTerm('Channel Divinity: Turn Undead', language: 'es'), isNull);
      expect(featureTerm('Example Strike', language: 'es'), isNull);
      expect(featureTerm('Second Wind (some variant)', language: 'es'), isNull);
    });

    test('the panels take the name from the glossary', () {
      expect(featureLabel('second-wind', language: 'es'), 'Segundo aliento');
      expect(featureOriginal('second-wind'), 'Second Wind');
      expect(featureOriginal('no-such-feature'), isNull);
    });
  });

  testWidgets('the panel and Features name alike: Spanish and the original dimmed', (tester) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(800, 4000),
      fakes: AppFakes(characters: FakeCharactersRepository(characters: [_fighter()])),
    );

    await tester.tap(find.byKey(const Key('tab-combat')));
    await tester.pumpAndSettle();
    await openCombatSection(tester, 'actions');
    final panel = find.byKey(const Key('class-panel-fighter'));
    expect(find.descendant(of: panel, matching: find.text('Second Wind')), findsWidgets);
    expect(find.descendant(of: panel, matching: find.byType(OriginalNameSuffix)), findsNothing);

    await openDetailTab(tester, 'tab-traits');
    final second = find.byKey(const Key('sheet-feature-second-wind'));
    expect(find.descendant(of: second, matching: find.text('Second Wind')), findsOneWidget);
    final surge = find.byKey(const Key('sheet-feature-action-surge-1-use'));
    expect(find.descendant(of: surge, matching: find.text('Action Surge (1 use)')), findsOneWidget);
    final unknown = find.byKey(const Key('sheet-feature-ejemplo-golpe'));
    expect(find.descendant(of: unknown, matching: find.text('Example Strike')), findsOneWidget);
    expect(find.descendant(of: unknown, matching: find.byType(OriginalNameSuffix)), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
