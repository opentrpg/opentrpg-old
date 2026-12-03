import '../../../catalog/data/models.dart'
    show
        EquipmentCategoryItem,
        StartingCategoryPick,
        StartingEquipment,
        StartingEquipmentChoice,
        StartingEquipmentOption,
        StartingGold,
        Subclass;
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_origin.dart';
import 'wizard_state_scores.dart';
import 'wizard_support.dart';

extension WizardStateEquipment on WizardState {
  StartingEquipment? get classEquipment => classDetail?.startingEquipment;

  StartingEquipment? get backgroundEquipment => background?.startingEquipment;

  bool get hasStructuredEquipment => classEquipment != null || backgroundEquipment != null;

  StartingGold? get startingGold => classEquipment?.gold;

  int get _classChoiceCount => classEquipment?.choices.length ?? 0;

  List<StartingEquipmentChoice> get allEquipmentChoices => [
    ...?classEquipment?.choices,
    ...?backgroundEquipment?.choices,
  ];

  EquipmentOrigin equipmentChoiceOrigin(int choice) =>
      choice < _classChoiceCount ? EquipmentOrigin.characterClass : EquipmentOrigin.background;

  bool get usesBackgroundEquipment => equipmentMode == EquipmentMode.kit || keepBackgroundEquipment;

  List<int> get activeChoiceIndexes {
    final classCount = _classChoiceCount;
    final total = allEquipmentChoices.length;
    return [
      for (var i = 0; i < total; i++)
        if (i < classCount ? equipmentMode == EquipmentMode.kit : usesBackgroundEquipment) i,
    ];
  }

  Set<String> get armorAndWeaponProficiencyKeys => {
    for (final name in classDetail?.proficiencies ?? const <String>[]) proficiencyKeyOf(name),
    ...?race?.grantedProficiencies,
    ...?subrace?.grantedProficiencies,
    for (final subclass in classDetail?.subclasses ?? const <Subclass>[])
      if (subclass.index == subclassIndex)
        for (final e in subclass.grantedProficiencies.entries)
          if (e.key <= 1) ...e.value,
  };

  bool isEquipmentOptionOffered(StartingEquipmentOption option) =>
      option.proficiencies.isEmpty ||
      option.proficiencies.any(armorAndWeaponProficiencyKeys.contains);

  Set<int> offeredEquipmentOptions(int choice) {
    final all = allEquipmentChoices;
    if (choice < 0 || choice >= all.length) return const {};
    final options = all[choice].options;
    return {
      for (final o in equipmentOptions[choice] ?? const <int>{})
        if (o < options.length && isEquipmentOptionOffered(options[o])) o,
    };
  }

  StartingCategoryPick? categoryPickAt(int choice, int option, int category) {
    final all = allEquipmentChoices;
    if (choice < 0 || choice >= all.length) return null;
    final options = all[choice].options;
    if (option < 0 || option >= options.length) return null;
    final categories = options[option].categories;
    return category < 0 || category >= categories.length ? null : categories[category];
  }

  List<EquipmentCategoryItem> offeredCategoryItems(
    StartingCategoryPick pick,
    List<EquipmentCategoryItem> items,
  ) {
    if (!pick.proficientOnly) return items;
    final proficient = toolProficiencyIndexes;
    return [
      for (final i in items)
        if (proficient.contains(i.index)) i,
    ];
  }

  Map<String, List<EquipmentCategoryItem>> get prunedCategoryPicks {
    final pruned = <String, List<EquipmentCategoryItem>>{};
    Set<String>? proficient;
    for (final e in categoryPicks.entries) {
      final parts = e.key.split('-').map(int.tryParse).toList();
      if (parts.length != 3 || parts.any((p) => p == null)) continue;
      final pick = categoryPickAt(parts[0]!, parts[1]!, parts[2]!);
      if (pick == null) continue;
      if (!pick.proficientOnly) {
        pruned[e.key] = e.value;
        continue;
      }
      proficient ??= toolProficiencyIndexes;
      final kept = [
        for (final i in e.value)
          if (proficient.contains(i.index)) i,
      ];
      if (kept.length == e.value.length) {
        pruned[e.key] = e.value;
      } else if (kept.isNotEmpty) {
        pruned[e.key] = kept;
      }
    }
    return pruned;
  }

  bool isChoiceComplete(int choice) {
    final all = allEquipmentChoices;
    if (choice < 0 || choice >= all.length) return false;
    final def = all[choice];
    final selected = offeredEquipmentOptions(choice);
    if (selected.length != def.choose) return false;
    final picks = prunedCategoryPicks;
    for (final o in selected) {
      final categories = o < def.options.length ? def.options[o].categories : const [];
      for (var k = 0; k < categories.length; k++) {
        if ((picks[categoryPickKey(choice, o, k)]?.length ?? 0) != categories[k].choose) {
          return false;
        }
      }
    }
    return true;
  }

  int get completedChoices => activeChoiceIndexes.where(isChoiceComplete).length;
}

String proficiencyKeyOf(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
