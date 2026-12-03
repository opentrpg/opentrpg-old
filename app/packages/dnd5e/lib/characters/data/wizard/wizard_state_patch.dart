import '../../domain/character_format.dart';
import '../../models.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_equipment_lines.dart';
import 'wizard_state_languages.dart';
import 'wizard_state_origin.dart';
import 'wizard_state_personality.dart';
import 'wizard_state_scores.dart';
import 'wizard_state_spells.dart';
import 'wizard_support.dart';

extension WizardStatePatch on WizardState {
  List<CharacterProficiency> get sheetProficiencies {
    final bgSkills = backgroundSkills;
    return [
      for (final a
          in (classDetail?.savingThrows ?? const <String>[])
              .map(abilityKeyOf)
              .where(abilityKeys.contains))
        CharacterProficiency(
          type: ProficiencyType.savingThrow,
          key: a,
          source: ProficiencySource.classSource,
        ),
      for (final s in skills)
        CharacterProficiency(
          type: ProficiencyType.skill,
          key: s,
          source: ProficiencySource.classSource,
        ),
      for (final s in bgSkills)
        if (!skills.contains(s))
          CharacterProficiency(
            type: ProficiencyType.skill,
            key: s,
            source: ProficiencySource.background,
          ),
      for (final l in fixedLanguages)
        CharacterProficiency(
          type: ProficiencyType.language,
          key: l,
          source: ProficiencySource.race,
        ),
    ];
  }

  SheetPatch toPatch() {
    final classKey = classIndex!;
    return SheetPatch(
      name: name.trim(),
      raceIndex: raceIndex,
      subraceIndex: subraceIndex,
      backgroundIndex: backgroundIndex,
      alignment: alignment,
      applyRacialBonuses: applyRacialBonuses,
      baseAbilities: {for (final k in abilityKeys) k: abilities[k] ?? 10},
      abilityScoreMethod: abilityMethod?.index,
      classes: [SheetPatchClass(classIndex: classKey, subclassIndex: subclassIndex, level: 1)],
      proficiencies: sheetProficiencies,
      spells: [
        for (final s in cantrips)
          CharacterSpell(spellIndex: s.spellIndex, classIndex: classKey, isPrepared: true),
        for (final s in leveledSpells)
          CharacterSpell(
            spellIndex: s.spellIndex,
            classIndex: classKey,
            isPrepared: !hasSpellbook || preparedSpells.contains(s.spellIndex),
          ),
      ],
      overrides: const [],
      notes: notes.trim().isEmpty ? null : notes.trim(),
      personalityTraits: personalityText(PersonalityKind.traits),
      ideals: personalityText(PersonalityKind.ideal),
      bonds: personalityText(PersonalityKind.bond),
      flaws: personalityText(PersonalityKind.flaw),
      backgroundDetail: backgroundDetail.trim().isEmpty ? null : backgroundDetail.trim(),
      copperPieces: startingCopper > 0 ? startingCopper : null,
      heightInches: heightInches,
      weightPounds: weightPounds,
      clear: {
        if (subraceIndex == null) 'subraceIndex',
        if (backgroundIndex == null) 'backgroundIndex',
        if (heightInches == null) 'heightInches',
        if (weightPounds == null) 'weightPounds',
      },
    );
  }

  List<LevelUpChoiceAnswer> toOriginAnswers() {
    final answers = <LevelUpChoiceAnswer>[];
    final pruned = prunedOriginAnswers;
    for (final choice in originChoices) {
      final answer = pruned[choice.key] ?? const OriginAnswer();
      if (choice.kind == OriginChoiceKind.feat) {
        final feat = answer.feat;
        if (feat == null) {
          answers.add(LevelUpChoiceAnswer.picks(choice.key, const []));
        } else {
          final increase = choice.option(feat)?.abilityIncrease;
          final remove = choice.option(feat)?.removeSavingThrows;
          answers.add(
            LevelUpChoiceAnswer.feat(
              choice.key,
              feat,
              ability: increase == null
                  ? null
                  : answer.ability ?? (increase.needsPick ? null : increase.options.first),
              removedSavingThrows: remove != null && remove.asks
                  ? answer.removedSavingThrows
                  : const [],
            ),
          );
        }
        continue;
      }
      answers.add(
        LevelUpChoiceAnswer.picks(choice.key, [
          for (final p in answer.picks)
            if (p.trim().isNotEmpty) choice.freeText ? p.trim() : p,
        ]),
      );
    }
    final distribution = distributeLanguages(languages.toList()) ?? const {};
    for (final slot in languageSlots) {
      answers.add(LevelUpChoiceAnswer.picks(slot.key, distribution[slot.key] ?? const []));
    }
    return answers;
  }
}
