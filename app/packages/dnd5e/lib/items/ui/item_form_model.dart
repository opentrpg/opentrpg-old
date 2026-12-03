import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/items/domain/items_format.dart';

import '../../catalog/domain/item_modifier_format.dart';
import '../../characters/domain/character_format.dart' show copperToGoldText;
import '../../characters/models.dart' show abilityKeys;
import '../dnd5e_item.dart';
import '../domain/item_form_data.dart';
import '../money_format.dart';
import '../item_categories.dart';

class ItemFormModifier {
  ItemFormModifier(this.kind, this.target, String value)
    : value = TextEditingController(text: value);

  String kind;
  String? target;
  final TextEditingController value;

  void setKind(String next) {
    kind = next;
    if (modifierTargetsAbility(next)) {
      target = abilityKeys.contains(target) ? target : abilityKeys.first;
    } else if (modifierTargetsSave(next)) {
      target = abilityKeys.contains(target) ? target : null;
    } else if (modifierTargetsSkill(next)) {
      target = modifierSkillIndexes.contains(target) ? target : null;
    } else {
      target = null;
    }
  }

  ItemModifier read() =>
      ItemModifier(kind: kind, target: target, value: int.tryParse(value.text.trim()) ?? 0);

  void dispose() => value.dispose();
}

class ItemFormModel {
  ItemFormModel(ItemFormData d)
    : name = TextEditingController(text: d.name),
      subcategory = TextEditingController(text: d.subcategory),
      cost = TextEditingController(text: d.costCp == null ? '' : copperToGoldText(d.costCp!)),
      weight = TextEditingController(
        text: d.weightLb == null ? '' : formatPlainNumber(d.weightLb!),
      ),
      damageDice = TextEditingController(text: d.damageDice),
      damageType = TextEditingController(text: d.damageType),
      versatile = TextEditingController(text: d.versatileDice),
      properties = TextEditingController(text: d.properties.join(', ')),
      rangeNormal = TextEditingController(text: _text(d.rangeNormal)),
      rangeLong = TextEditingController(text: _text(d.rangeLong)),
      armorClass = TextEditingController(text: _text(d.armorClassBase)),
      maxDex = TextEditingController(text: _text(d.maxDexBonus)),
      strength = TextEditingController(text: _text(d.strengthMinimum)),
      description = TextEditingController(text: d.description.join('\n')),
      effects = TextEditingController(text: d.effects.join('\n')),
      category = itemCategories.containsKey(d.category) ? d.category : 'Other',
      rarity = itemRarities.contains(d.rarity) ? d.rarity : null,
      attunement = d.requiresAttunement,
      addDex = d.addDexModifier,
      stealth = d.stealthDisadvantage,
      modifiers = [for (final m in d.modifiers) ItemFormModifier(m.kind, m.target, '${m.value}')];

  static String _text(num? value) => value == null ? '' : value.toString();

  final TextEditingController name;
  final TextEditingController subcategory;
  final TextEditingController cost;
  final TextEditingController weight;
  final TextEditingController damageDice;
  final TextEditingController damageType;
  final TextEditingController versatile;
  final TextEditingController properties;
  final TextEditingController rangeNormal;
  final TextEditingController rangeLong;
  final TextEditingController armorClass;
  final TextEditingController maxDex;
  final TextEditingController strength;
  final TextEditingController description;
  final TextEditingController effects;
  final List<ItemFormModifier> modifiers;

  String category;
  String? rarity;
  bool attunement;
  bool addDex;
  bool stealth;

  void dispose() {
    for (final c in [
      name,
      subcategory,
      cost,
      weight,
      damageDice,
      damageType,
      versatile,
      properties,
      rangeNormal,
      rangeLong,
      armorClass,
      maxDex,
      strength,
      description,
      effects,
    ]) {
      c.dispose();
    }
    for (final row in modifiers) {
      row.dispose();
    }
  }

  void addModifier() => modifiers.add(ItemFormModifier('AbilityBonus', abilityKeys.first, '1'));

  void removeModifier(int index) => modifiers.removeAt(index).dispose();

  ItemFormData read({required bool templateMode}) {
    int? integer(TextEditingController c) => int.tryParse(c.text.trim());
    return ItemFormData(
      name: name.text.trim(),
      category: category,
      subcategory: templateMode ? subcategory.text.trim() : '',
      rarity: rarity,
      requiresAttunement: attunement,
      costCp: templateMode ? parseGoldToCp(cost.text) : null,
      weightLb: double.tryParse(weight.text.trim().replaceAll(',', '.')),
      damageDice: damageDice.text.trim(),
      damageType: damageType.text.trim(),
      versatileDice: versatile.text.trim(),
      properties: splitCommas(properties.text),
      rangeNormal: integer(rangeNormal),
      rangeLong: integer(rangeLong),
      armorClassBase: integer(armorClass),
      addDexModifier: addDex,
      maxDexBonus: integer(maxDex),
      strengthMinimum: integer(strength),
      stealthDisadvantage: stealth,
      description: splitLines(description.text),
      effects: splitLines(effects.text),
      modifiers: [for (final row in modifiers) row.read()],
    );
  }
}
