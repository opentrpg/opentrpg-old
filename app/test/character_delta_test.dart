import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/character_delta.dart';
import 'package:opentrpg_dnd5e/session/dnd5e_delta_patch.dart';

final _fixture = jsonDecode(
  File('test/fixtures/character_delta.json').readAsStringSync(),
) as Map<String, dynamic>;

Map<String, dynamic> _state(String name) => copyJson(_fixture[name] as Map<String, dynamic>);

CharacterDelta _delta(int index) => CharacterDelta.tryParse((_fixture['deltas'] as List)[index])!;

const _patch = Dnd5eDeltaPatch();

void main() {
  group('CharacterDelta', () {
    test('parses a full delta and a shared one', () {
      final full = _delta(1);
      final shared = CharacterDelta.tryParse({'version': 5, 'base': 4})!;

      expect((full.version, full.base, full.isFull), (5, 4, true));
      expect(shared.isFull, isFalse);
      expect(shared.follows(4), isTrue);
      expect(shared.follows(3), isFalse);
      expect(shared.held(5), isTrue);
    });

    test('an unknown field, a bad resource or a version not after its base is refused', () {
      expect(CharacterDelta.tryParse({'version': 5, 'base': 4, 'conditions': []}), isNull);
      expect(
        CharacterDelta.tryParse({
          'version': 5,
          'base': 4,
          'resources': [
            {'id': 'res1', 'used': 1, 'max': 2},
          ],
        }),
        isNull,
      );
      expect(CharacterDelta.tryParse({'version': 4, 'base': 4}), isNull);
      expect(CharacterDelta.tryParse({'version': '5', 'base': 4}), isNull);
      expect(CharacterDelta.tryParse(null), isNull);
    });
  });

  group('Dnd5eDeltaPatch', () {
    test('hit points patch the sheet into what the server answers next', () {
      expect(_patch.detail(_state('before'), _delta(0)), _state('mid'));
    });

    test('a resource use patches every use computed from it', () {
      final patched = _patch.detail(_state('mid'), _delta(1))!;

      expect(patched, _state('after'));
      expect((patched['features'] as List)[1]['uses']['current'], 0);
      expect((patched['combat'] as Map)['panels'][0]['rows'][0]['available'], isFalse);
    });

    test('the held sheet is left untouched', () {
      final held = _state('before');
      _patch.detail(held, _delta(0));

      expect(held, _state('before'));
    });

    test('a shared delta patches no sheet and no party line', () {
      final shared = CharacterDelta.tryParse({'version': 4, 'base': 3})!;

      expect(_patch.detail(_state('before'), shared), isNull);
      expect(_patch.partyMember({'version': 3, 'hitPointsCurrent': 9}, shared), isNull);
    });

    test('a list line takes hit points only where it shows them', () {
      final full = _delta(0);
      final shared = CharacterDelta.tryParse({'version': 4, 'base': 3})!;

      expect(_patch.line({'version': 3, 'hitPointsCurrent': 28}, full), {
        'version': 4,
        'hitPointsCurrent': 17,
      });
      expect(_patch.line({'version': 3, 'hitPointsCurrent': null}, shared), {
        'version': 4,
        'hitPointsCurrent': null,
      });
      expect(_patch.line({'version': 3, 'hitPointsCurrent': 28}, shared), isNull);
    });

    test('a party member takes hit points and temporary hit points', () {
      expect(
        _patch.partyMember({
          'version': 3,
          'hitPointsCurrent': 28,
          'temporaryHitPoints': 0,
        }, _delta(0)),
        {'version': 4, 'hitPointsCurrent': 17, 'temporaryHitPoints': 2},
      );
    });
  });
}
