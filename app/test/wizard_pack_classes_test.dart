import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

const _noSlots = [0, 0, 0, 0, 0, 0, 0, 0, 0];
const _twoSlots = [2, 0, 0, 0, 0, 0, 0, 0, 0];

ClassDetail _class({
  int subclassLevel = 3,
  int? cantrips,
  int? spellsKnown,
  List<int> slots = _noSlots,
  ({int base, List<String> abilities})? prepared,
  int? spellbook,
}) => ClassDetail(
  index: 'warden',
  name: 'Warden',
  isSpellcaster: true,
  spellcastingAbility: 'wis',
  subclassLevel: subclassLevel,
  subclasses: const [Subclass(index: 'oath-of-stone', name: 'Oath of Stone')],
  preparedAtLevelOne: prepared,
  spellbookStartingSpells: spellbook,
  levels: [
    ClassLevel(level: 1, cantripsKnown: cantrips, spellsKnown: spellsKnown, spellSlots: slots),
    const ClassLevel(level: 2, spellSlots: _twoSlots),
  ],
);

WizardState _state(ClassDetail detail) =>
    WizardState(classIndex: detail.index, classDetail: detail, manualScores: const {'wis': 16});

void main() {
  group('pack classes in the creation wizard', () {
    test('a class whose subclass level is 1 asks for the subclass and sends it', () {
      var state = _state(_class(subclassLevel: 1));
      final step = state.steps.indexOf(WizardStep.classChoice);

      expect(state.needsSubclass, isTrue);
      expect(state.validate(step), 'Choose a subclass');

      state = state.copyWith(subclassIndex: 'oath-of-stone');
      expect(state.validate(step), isNull);
      expect(state.toPatch().classes!.single.subclassIndex, 'oath-of-stone');
      expect(_state(_class()).needsSubclass, isFalse);
    });

    test('a class that casts from level 2 has no spells step', () {
      final state = _state(_class(prepared: (base: 0, abilities: ['wis'])));

      expect(state.steps, isNot(contains(WizardStep.spells)));
      expect((state.maxCantrips, state.maxSpells, state.maxPrepared), (0, 0, 0));
    });

    test('a pack class that prepares picks as many spells as it prepares', () {
      final state = _state(_class(slots: _twoSlots, prepared: (base: 1, abilities: ['wis'])));

      expect(state.steps, contains(WizardStep.spells));
      expect((state.maxCantrips, state.maxSpells, state.maxPrepared), (0, 4, 4));
      expect(state.hasSpellbook, isFalse);
    });

    test('a pack class with a spellbook fills its book and prepares from it', () {
      final state = _state(
        _class(cantrips: 2, slots: _twoSlots, prepared: (base: 1, abilities: ['wis']), spellbook: 4),
      );

      expect(state.hasSpellbook, isTrue);
      expect((state.maxCantrips, state.maxSpells, state.maxPrepared), (2, 4, 4));
    });

    test('a class with slots but nothing to pick at level 1 has no spells step', () {
      final state = _state(_class(slots: _twoSlots, spellsKnown: 0));

      expect(state.steps, isNot(contains(WizardStep.spells)));
    });
  });
}
