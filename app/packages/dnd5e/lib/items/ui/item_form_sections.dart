import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'item_form_inputs.dart';
import 'item_form_model.dart';

List<Widget> itemFormCombatFields(BuildContext context, ItemFormModel model) {
  final l = context.l5e;
  return [
    Text(l.itemFormCombat, style: Theme.of(context).textTheme.titleSmall),
    const SizedBox(height: 8),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ItemFormTextField(
            fieldKey: 'item-form-damage-dice',
            controller: model.damageDice,
            label: l.itemFormDamage,
            hint: '1d8',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ItemFormTextField(
            fieldKey: 'item-form-damage-type',
            controller: model.damageType,
            label: l.itemFormDamageType,
            hint: 'Slashing',
          ),
        ),
      ],
    ),
    ItemFormTextField(
      fieldKey: 'item-form-versatile',
      controller: model.versatile,
      label: l.itemFormVersatile,
      hint: '1d10',
    ),
    ItemFormTextField(
      fieldKey: 'item-form-properties',
      controller: model.properties,
      label: l.itemFormProperties,
      hint: 'Finesse, Light',
    ),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ItemFormNumberField(
          fieldKey: 'item-form-range-normal',
          controller: model.rangeNormal,
          label: l.itemFormRange,
        ),
        const SizedBox(width: 12),
        ItemFormNumberField(
          fieldKey: 'item-form-range-long',
          controller: model.rangeLong,
          label: l.itemFormLongRange,
        ),
      ],
    ),
  ];
}

List<Widget> itemFormArmorFields(
  BuildContext context,
  ItemFormModel model, {
  required void Function(VoidCallback change) update,
}) {
  final l = context.l5e;
  return [
    Text(l.itemFormArmor, style: Theme.of(context).textTheme.titleSmall),
    const SizedBox(height: 8),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ItemFormNumberField(
          fieldKey: 'item-form-ac',
          controller: model.armorClass,
          label: l.itemFormBaseAc,
        ),
        const SizedBox(width: 12),
        ItemFormNumberField(
          fieldKey: 'item-form-max-dex',
          controller: model.maxDex,
          label: l.itemFormMaxDex,
        ),
        const SizedBox(width: 12),
        ItemFormNumberField(
          fieldKey: 'item-form-strength',
          controller: model.strength,
          label: l.itemFormMinStrength,
        ),
      ],
    ),
    SwitchListTile(
      key: const Key('item-form-add-dex'),
      contentPadding: EdgeInsets.zero,
      title: Text(l.itemFormAddsDexterity),
      value: model.addDex,
      onChanged: (value) => update(() => model.addDex = value),
    ),
    SwitchListTile(
      key: const Key('item-form-stealth'),
      contentPadding: EdgeInsets.zero,
      title: Text(l.itemFormStealthDisadvantage),
      value: model.stealth,
      onChanged: (value) => update(() => model.stealth = value),
    ),
  ];
}

List<Widget> itemFormTextFields(BuildContext context, ItemFormModel model) {
  final l = context.l5e;
  return [
    Text(l.itemFormText, style: Theme.of(context).textTheme.titleSmall),
    const SizedBox(height: 8),
    ItemFormTextField(
      fieldKey: 'item-form-effects',
      controller: model.effects,
      label: l.itemFormEffects,
      maxLines: 4,
      hint: l.itemFormEffectsHint,
    ),
    ItemFormTextField(
      fieldKey: 'item-form-description',
      controller: model.description,
      label: l.itemFormDescription,
      maxLines: 6,
    ),
  ];
}
