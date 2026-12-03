import 'dart:async';

import '../../../catalog/data/models.dart' show EquipmentCategoryItem, Trinket;
import 'wizard_controller_base.dart';
import 'wizard_enums.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_equipment.dart';

mixin WizardEquipmentActions on WizardControllerBase {
  void setEquipmentMode(EquipmentMode mode) {
    if (mode == EquipmentMode.gold && state.startingGold == null) return;
    state = state.copyWith(equipmentMode: mode);
  }

  void selectEquipmentOption(int choice, int option) {
    final all = state.allEquipmentChoices;
    if (choice < 0 || choice >= all.length) return;
    if (option < 0 || option >= all[choice].options.length) return;
    if (!state.isEquipmentOptionOffered(all[choice].options[option])) return;
    final choose = all[choice].choose;
    final current = {...?state.equipmentOptions[choice]};
    if (choose <= 1) {
      current
        ..clear()
        ..add(option);
    } else if (!current.remove(option)) {
      if (current.length >= choose) return;
      current.add(option);
    }
    state = state.copyWith(equipmentOptions: {...state.equipmentOptions, choice: current});
    pruneAnswers();
  }

  void toggleCategoryItem(String key, int limit, EquipmentCategoryItem item) {
    final picks = [...?state.categoryPicks[key]];
    final i = picks.indexWhere((e) => e.templateId == item.templateId);
    if (i >= 0) {
      picks.removeAt(i);
    } else if (picks.length < limit) {
      picks.add(item);
    } else if (limit == 1) {
      picks
        ..clear()
        ..add(item);
    } else {
      return;
    }
    state = state.copyWith(categoryPicks: {...state.categoryPicks, key: picks});
    pruneAnswers();
  }

  void setGoldRoll(int? roll) => state = state.copyWith(goldRoll: roll);

  void setKeepBackgroundEquipment(bool value) =>
      state = state.copyWith(keepBackgroundEquipment: value);

  void addEquipment(String templateId, String name) {
    final lines = [...state.equipment];
    final i = lines.indexWhere((e) => e.templateId == templateId);
    if (i >= 0) {
      lines[i] = (templateId: templateId, name: name, qty: lines[i].qty + 1);
    } else {
      lines.add((templateId: templateId, name: name, qty: 1));
    }
    state = state.copyWith(equipment: lines);
  }

  void setEquipmentQuantity(String templateId, int qty) {
    state = state.copyWith(
      equipment: [
        for (final e in state.equipment)
          if (e.templateId != templateId)
            e
          else if (qty > 0)
            (templateId: e.templateId, name: e.name, qty: qty),
      ],
    );
  }

  void removeEquipment(String templateId) => setEquipmentQuantity(templateId, 0);

  @override
  Future<void> loadTrinkets() async {
    List<Trinket> table;
    try {
      table = await catalog.trinkets(campaignId: campaignId);
    } catch (_) {
      table = const [];
    }
    if (!ref.mounted) return;
    state = state.copyWith(trinketTable: table);
  }

  void setTrinketRoll(int? roll) => state = state.copyWith(trinketRoll: roll);

  void setTrinketText(String text) => state = state.copyWith(trinketText: text);

  void clearTrinket() => state = state.copyWith(trinketRoll: null, trinketText: '');
}
