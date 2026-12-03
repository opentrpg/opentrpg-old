import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'sheet_editor_form.dart';
import 'sheet_editor_rows.dart';

mixin SheetEditorFields on ConsumerState<SheetEditorForm> {
  final formKey = GlobalKey<FormState>();
  late final CharacterDetail initial = widget.character;

  late final nameController = TextEditingController(text: initial.name);
  late final notesController = TextEditingController(text: initial.notes);
  late final backstoryController = TextEditingController(text: initial.backstory);
  late final traitsController = TextEditingController(text: initial.personalityTraits);
  late final idealsController = TextEditingController(text: initial.ideals);
  late final bondsController = TextEditingController(text: initial.bonds);
  late final flawsController = TextEditingController(text: initial.flaws);
  late final backgroundDetailController = TextEditingController(text: initial.backgroundDetail);
  late final goldController = TextEditingController(text: copperToGoldText(initial.copperPieces));
  late final Map<String, TextEditingController> baseControllers = {
    for (final k in abilityKeys)
      k: TextEditingController(text: '${initial.baseAbilities[k] ?? 10}'),
  };

  late String? raceIndex = initial.raceIndex;
  late String? subraceIndex = initial.subraceIndex;
  late String? backgroundIndex = initial.backgroundIndex;
  late String? alignment = initial.alignment;
  late bool applyRacial = initial.applyRacialBonuses;
  late HpMode hpMode = initial.hpMode;

  late String heightText = initial.heightInches?.toString() ?? '';
  late String weightText = initial.weightPounds?.toString() ?? '';

  late final List<EditorClassRow> classes = [
    for (final c in initial.classes)
      EditorClassRow(classIndex: c.classIndex, subclassIndex: c.subclassIndex, level: c.level),
  ];

  late final Set<String> skillProf = {
    for (final p in initial.proficiencies)
      if (p.type == ProficiencyType.skill) p.key,
  };
  late final Set<String> skillExpertise = {
    for (final p in initial.proficiencies)
      if (p.type == ProficiencyType.skill && p.expertise) p.key,
  };
  late final Set<String> saveProf = {
    for (final p in initial.proficiencies)
      if (p.type == ProficiencyType.savingThrow) p.key,
  };

  late final List<CharacterProficiency> otherProficiencies = [
    for (final p in initial.proficiencies)
      if (p.type != ProficiencyType.skill && p.type != ProficiencyType.savingThrow) p,
  ];

  late final List<CharacterSpell> spells = [...initial.spells];

  late final List<EditorOverrideRow> overrides = [
    for (final o in initial.overrides)
      EditorOverrideRow(field: o.field, value: o.value, note: o.note),
  ];

  late final List<String> overrideFieldList = {
    ...overrideFields,
    ...spellcastingAbilityFields(initial.sheet.spellcasting.map((s) => s.classIndex)),
    for (final o in initial.overrides) o.field,
  }.toList();

  bool saving = false;

  EditorOverrideRow? get hpMaxRow => overrides.where((o) => o.field == 'hitPointsMax').firstOrNull;

  void ensureHpMaxRow() {
    if (hpMaxRow == null) {
      overrides.add(EditorOverrideRow(field: 'hitPointsMax', value: initial.sheet.hitPointsMax));
    }
  }

  int get totalLevel => classes.fold(0, (sum, c) => sum + c.level);

  List<({String index, String label, String ability})> get skills {
    final l = context.l5e;
    final fromSheet = initial.sheet.skills;
    if (fromSheet.isNotEmpty) {
      return [
        for (final s in fromSheet)
          (index: s.index, label: skillLabel(l, s.index, s.name), ability: s.ability),
      ];
    }
    return [for (final i in skillIndexes) (index: i, label: skillLabel(l, i), ability: '')];
  }

  void disposeEditor() {
    nameController.dispose();
    notesController.dispose();
    backstoryController.dispose();
    traitsController.dispose();
    idealsController.dispose();
    bondsController.dispose();
    flawsController.dispose();
    backgroundDetailController.dispose();
    goldController.dispose();
    for (final c in baseControllers.values) {
      c.dispose();
    }
    for (final o in overrides) {
      o.dispose();
    }
  }
}
