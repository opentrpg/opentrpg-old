import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';
import 'package:opentrpg_dnd5e/ui/spell_category.dart';

import 'helpers/character_fakes.dart';
import 'spell_preparation_fixtures.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('models', () {
    test('SpellPreparation reads classes, candidates and reason', () {
      final prep = SpellPreparation.fromJson(
        makePreparationJson(
          reason: 'LevelUp',
          canKeep: false,
          keepProblem: 'Ahora puedes preparar como máximo 1.',
          prepared: ['bless'],
        ),
      );
      expect(prep.pending, isTrue);
      expect(prep.reason, SpellPreparationReason.levelUp);
      expect(prep.reason!.labelOf(l), 'New level');
      expect(prep.canKeep, isFalse);
      expect(prep.keepProblem, 'Ahora puedes preparar como máximo 1.');
      final cleric = prep.classes.single;
      expect(cleric.max, 2);
      expect(cleric.prepared, ['bless']);
      expect(cleric.candidates.map((s) => s.index), contains('cure-wounds'));
      expect(cleric.candidates.first.category, 'Healing');
    });

    test('CharacterDetail reads spellPreparationPending and the spell category', () {
      final c = CharacterDetail.fromJson(
        prepareCleric(
          pending: true,
          spells: [
            {
              'spellIndex': 'bless',
              'classIndex': 'cleric',
              'isPrepared': true,
              'alwaysPrepared': false,
              'category': 'Buff',
            },
          ],
        ),
      );
      expect(c.spellPreparationPending, isTrue);
      expect(c.spellPreparationReason, SpellPreparationReason.longRest);
      expect(c.spells.single.category, 'Buff');
      expect(CharacterDetail.fromJson(prepareCleric()).spellPreparationPending, isFalse);
    });

    test('SpellCategory knows the seven categories', () {
      expect(SpellCategory.values, hasLength(7));
      expect(SpellCategory.fromApi('Summoning'), SpellCategory.summoning);
      expect(SpellCategory.fromApi('Nope'), isNull);
      expect(SpellCategory.healing.label, 'Healing');
    });
  });
}
