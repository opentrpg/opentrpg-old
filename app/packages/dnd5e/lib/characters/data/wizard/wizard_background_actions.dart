import '../../../catalog/data/models.dart' show Background, BackgroundTable;
import 'wizard_controller_base.dart';
import 'wizard_enums.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_equipment.dart';
import 'wizard_state_languages.dart';
import 'wizard_state_origin_errors.dart';
import 'wizard_state_personality.dart';
import 'wizard_support.dart';

mixin WizardBackgroundActions on WizardControllerBase {
  void selectBackground(Background? background) {
    final granted = {
      for (final s in background?.skillProficiencies ?? const <String>[]) skillIndexOf(s),
    };
    final classCount =
        state.allEquipmentChoices.length - (state.backgroundEquipment?.choices.length ?? 0);
    state = state.copyWith(
      backgroundIndex: background?.index,
      background: background,
      originPlan: null,
      originAnswers: const {},
      keepBackgroundEquipment: false,
      equipmentOptions: {
        for (final e in state.equipmentOptions.entries)
          if (e.key < classCount) e.key: e.value,
      },
      categoryPicks: {
        for (final e in state.categoryPicks.entries)
          if (int.parse(e.key.split('-').first) < classCount) e.key: e.value,
      },
      skills: {
        for (final s in state.skills)
          if (!granted.contains(s)) s,
      },
    );
    state = state.copyWith(languages: state.trimmedLanguages);
    pruneAnswers();
  }

  void toggleSkill(String index) {
    final choose = state.classSkillsToChoose;
    final skills = {...state.skills};
    if (!skills.remove(index)) {
      if (state.backgroundSkills.contains(index) || skills.length >= choose) return;
      skills.add(index);
    }
    state = state.copyWith(skills: skills);
  }

  void toggleLanguage(String language) {
    final languages = {...state.languages};
    if (!languages.remove(language)) {
      if (!state.canPickLanguage(language)) return;
      languages.add(language);
    }
    state = state.copyWith(languages: languages);
  }

  void setPersonality(PersonalityKind kind, List<String> values) =>
      state = state.copyWith(personality: {...state.personality, kind: values});

  void setPersonalityText(PersonalityKind kind, int slot, String text) {
    final values = state.personalityOf(kind);
    if (slot < 0 || slot >= values.length) return;
    values[slot] = text;
    setPersonality(kind, values);
  }

  void togglePersonalityEntry(PersonalityKind kind, String entry) {
    final values = state.personalityOf(kind);
    final at = values.indexOf(entry);
    if (at >= 0) {
      values[at] = '';
    } else if (kind.slots == 1) {
      values[0] = entry;
    } else {
      final empty = values.indexWhere((v) => v.trim().isEmpty);
      if (empty < 0) return;
      values[empty] = entry;
    }
    setPersonality(kind, values);
  }

  void rollPersonality(PersonalityKind kind) {
    final entries = state.personalityEntries(kind);
    if (entries.isEmpty) return;
    final random = ref.read(wizardRandomProvider);
    final pool = [...entries];
    final values = <String>[];
    for (var i = 0; i < kind.slots && pool.isNotEmpty; i++) {
      values.add(pool.removeAt(random.nextInt(pool.length)));
    }
    setPersonality(kind, values);
  }

  void setBackgroundDetail(String text) => state = state.copyWith(backgroundDetail: text);

  void toggleBackgroundTableEntry(BackgroundTable table, String entry) {
    final detail = backgroundTableDetail(table, entry);
    setBackgroundDetail(state.backgroundDetail == detail ? '' : detail);
  }

  void rollBackgroundTable(BackgroundTable table) {
    if (table.entries.isEmpty) return;
    final random = ref.read(wizardRandomProvider);
    setBackgroundDetail(
      backgroundTableDetail(table, table.entries[random.nextInt(table.entries.length)].text),
    );
  }
}
