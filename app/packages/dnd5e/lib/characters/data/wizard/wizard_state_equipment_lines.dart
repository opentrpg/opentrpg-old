import '../../../catalog/data/models.dart' show StartingItem;
import '../../domain/device_l10n.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_equipment.dart';
import 'wizard_support.dart';

extension WizardStateEquipmentLines on WizardState {
  ({int min, int max})? get goldRange {
    final dice = startingGold?.parsed;
    return dice == null ? null : (min: dice.count, max: dice.count * dice.sides);
  }

  String? get equipmentError {
    if (!hasStructuredEquipment) return null;
    final l = deviceDnd5eL10n();
    if (equipmentMode == EquipmentMode.gold && startingGold != null) {
      final range = goldRange;
      final roll = goldRoll;
      if (roll == null) return l.wizardControllerEnterGoldRoll;
      if (range != null && (roll < range.min || roll > range.max)) {
        return l.wizardControllerGoldRange(range.min, range.max);
      }
    }
    if (completedChoices != activeChoiceIndexes.length) {
      return l.wizardControllerCompleteEquipment;
    }
    return null;
  }

  int get rolledCopper {
    final gold = startingGold;
    if (equipmentMode != EquipmentMode.gold || gold == null || goldRoll == null) return 0;
    return (goldRoll! * gold.multiplier * 100).toInt();
  }

  int get startingCopper => backgroundCopper + rolledCopper;

  int get backgroundCopper => usesBackgroundEquipment ? backgroundEquipment?.fixedGoldCp ?? 0 : 0;

  List<WizardEquipment> get startingLines => _startingLines(null);

  List<WizardEquipment> startingLinesFrom(EquipmentOrigin origin) => _startingLines(origin);

  List<WizardEquipment> _startingLines(EquipmentOrigin? only) {
    bool from(EquipmentOrigin origin) => only == null || only == origin;
    final lines = <String, WizardEquipment>{};
    void add(String? templateId, String name, int qty) {
      if (templateId == null || qty <= 0) return;
      final old = lines[templateId];
      lines[templateId] = (templateId: templateId, name: name, qty: (old?.qty ?? 0) + qty);
    }

    void addItem(StartingItem i) {
      final contents = i.contents;
      if (contents != null && contents.isNotEmpty && contents.every((c) => c.templateId != null)) {
        for (final c in contents) {
          add(c.templateId, c.name, c.quantity * i.quantity);
        }
        return;
      }
      add(i.templateId, i.name, i.quantity);
    }

    if (equipmentMode == EquipmentMode.kit && from(EquipmentOrigin.characterClass)) {
      classEquipment?.fixed.forEach(addItem);
    }
    if (usesBackgroundEquipment && from(EquipmentOrigin.background)) {
      backgroundEquipment?.fixed.forEach(addItem);
    }
    final all = allEquipmentChoices;
    final picks = prunedCategoryPicks;
    for (final c in activeChoiceIndexes) {
      if (!from(equipmentChoiceOrigin(c))) continue;
      for (final o in [...?equipmentOptions[c]]..sort()) {
        if (o >= all[c].options.length) continue;
        final option = all[c].options[o];
        option.items.forEach(addItem);
        for (var k = 0; k < option.categories.length; k++) {
          for (final i in picks[categoryPickKey(c, o, k)] ?? const []) {
            add(i.templateId, i.name, 1);
          }
        }
      }
    }
    return lines.values.toList();
  }

  List<WizardEquipment> get allEquipment {
    final merged = <String, WizardEquipment>{};
    for (final line in [...startingLines, ...equipment]) {
      final old = merged[line.templateId];
      merged[line.templateId] = (
        templateId: line.templateId,
        name: line.name,
        qty: (old?.qty ?? 0) + line.qty,
      );
    }
    return merged.values.toList();
  }
}
