import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../domain/height_weight.dart';
import '../models.dart';
import 'sheet_editor_fields.dart';
import 'sheet_editor_form.dart';

Set<String> _proficiencySignature(Iterable<CharacterProficiency> list) => {
  for (final p in list) '${p.type.apiValue}:${p.key}:${p.expertise}',
};

String? _changed(TextEditingController controller, String initial) {
  final text = controller.text.trim();
  return text == initial.trim() ? null : text;
}

bool _sameSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

mixin SheetEditorPatchBuilder on ConsumerState<SheetEditorForm>, SheetEditorFields {
  String? structuralError() {
    final l = context.l5e;
    final indexes = classes.map((c) => c.classIndex).toList();
    if (indexes.contains(null)) return l.sheetEditorErrorClassMissing;
    if (indexes.toSet().length != indexes.length) return l.sheetEditorErrorClassRepeated;
    if (totalLevel > 20) return l.sheetEditorErrorLevel;
    final fields = overrides.map((o) => o.field).toList();
    if (fields.toSet().length != fields.length) return l.sheetEditorErrorOverrideRepeated;
    if (hpMode == HpMode.roll && !fields.contains('hitPointsMax')) {
      return l.sheetEditorErrorManualHp;
    }
    return null;
  }

  List<CharacterProficiency> currentProficiencies() {
    final sources = {
      for (final p in initial.proficiencies) '${p.type.apiValue}:${p.key}': p.source,
    };
    return [
      for (final s in skills)
        if (skillProf.contains(s.index))
          CharacterProficiency(
            type: ProficiencyType.skill,
            key: s.index,
            expertise: skillExpertise.contains(s.index),
            source: sources['Skill:${s.index}'] ?? ProficiencySource.manual,
          ),
      for (final k in abilityKeys)
        if (saveProf.contains(k))
          CharacterProficiency(
            type: ProficiencyType.savingThrow,
            key: k,
            source: sources['SavingThrow:$k'] ?? ProficiencySource.manual,
          ),
      ...otherProficiencies,
    ];
  }

  SheetPatch buildPatch() {
    final c = initial;
    final clear = <String>{};

    T? nullable<T>(String key, T? current, T? initial) {
      if (current == initial) return null;
      if (current == null) clear.add(key);
      return current;
    }

    final name = nameController.text.trim();
    final race = nullable('raceIndex', raceIndex, c.raceIndex);
    final subrace = nullable('subraceIndex', subraceIndex, c.subraceIndex);
    final background = nullable('backgroundIndex', backgroundIndex, c.backgroundIndex);
    final alignmentValue = nullable('alignment', alignment, c.alignment);

    final base = {for (final k in abilityKeys) k: int.parse(baseControllers[k]!.text.trim())};
    final baseChanged = abilityKeys.any((k) => base[k] != c.baseAbilities[k]);

    final patchClasses = [
      for (final r in classes)
        SheetPatchClass(classIndex: r.classIndex!, subclassIndex: r.subclassIndex, level: r.level),
    ];
    final classesChanged =
        patchClasses.length != c.classes.length ||
        [for (var i = 0; i < patchClasses.length; i++) i].any(
          (i) =>
              patchClasses[i].classIndex != c.classes[i].classIndex ||
              patchClasses[i].subclassIndex != c.classes[i].subclassIndex ||
              patchClasses[i].level != c.classes[i].level,
        );

    final proficiencies = currentProficiencies();
    final proficienciesChanged = !_sameSet(
      _proficiencySignature(proficiencies),
      _proficiencySignature(c.proficiencies),
    );

    String spellSig(CharacterSpell s) =>
        '${s.spellIndex}:${s.classIndex}:${s.isPrepared}:${s.alwaysPrepared}';
    final spellsChanged =
        !_sameSet(spells.map(spellSig).toSet(), c.spells.map(spellSig).toSet()) ||
        spells.length != c.spells.length;

    final patchOverrides = [
      for (final o in overrides)
        CharacterOverride(
          field: o.field!,
          value: int.parse(o.valueController.text.trim()),
          note: o.noteController.text.trim().isEmpty ? null : o.noteController.text.trim(),
        ),
    ];
    String overrideSig(CharacterOverride o) => '${o.field}:${o.value}:${o.note ?? ''}';
    final overridesChanged =
        !_sameSet(patchOverrides.map(overrideSig).toSet(), c.overrides.map(overrideSig).toSet()) ||
        patchOverrides.length != c.overrides.length;

    final copper = goldTextToCopper(goldController.text)!;

    final height = parseMeasure(heightText, min: minHeightInches, max: maxHeightInches);
    final weight = parseMeasure(weightText, min: minWeightPounds, max: maxWeightPounds);
    final heightInches = nullable('heightInches', height, c.heightInches);
    final weightPounds = nullable('weightPounds', weight, c.weightPounds);

    return SheetPatch(
      name: name == c.name ? null : name,
      raceIndex: race,
      subraceIndex: subrace,
      backgroundIndex: background,
      alignment: alignmentValue,
      applyRacialBonuses: applyRacial == c.applyRacialBonuses ? null : applyRacial,
      hpMode: hpMode == c.hpMode ? null : hpMode,
      baseAbilities: baseChanged ? base : null,
      classes: classesChanged ? patchClasses : null,
      proficiencies: proficienciesChanged ? proficiencies : null,
      spells: spellsChanged ? spells : null,
      overrides: overridesChanged ? patchOverrides : null,
      notes: notesController.text == c.notes ? null : notesController.text,
      backstory: backstoryController.text == c.backstory ? null : backstoryController.text,
      personalityTraits: _changed(traitsController, c.personalityTraits),
      ideals: _changed(idealsController, c.ideals),
      bonds: _changed(bondsController, c.bonds),
      flaws: _changed(flawsController, c.flaws),
      backgroundDetail: _changed(backgroundDetailController, c.backgroundDetail),
      copperPieces: copper == c.copperPieces ? null : copper,
      heightInches: heightInches,
      weightPounds: weightPounds,
      clear: clear,
    );
  }
}
