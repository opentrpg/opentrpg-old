import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;
import 'package:opentrpg_core/features/items/domain/items_format.dart';

import '../../catalog/domain/catalog_format.dart' show rarityLabel;
import '../../i18n/glossary.dart' show goldCoinLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_item.dart';
import 'item_form_inputs.dart';
import 'item_form_model.dart';

const _decimal = TextInputType.numberWithOptions(decimal: true);

List<Widget> itemFormBasicsFields(
  BuildContext context,
  ItemFormModel model, {
  required bool templateMode,
  required void Function(VoidCallback change) update,
}) {
  final l = context.l5e;
  return [
    ItemFormTextField(
      fieldKey: 'item-form-name',
      controller: model.name,
      label: l.itemFormName,
      validator: (v) => (v ?? '').trim().isEmpty ? l.itemFormNameRequired : null,
    ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        style: controlTextStyle(context),
        key: const Key('item-form-category'),
        initialValue: model.category,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l.itemFormCategory,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final e in itemCategories.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (value) => update(() => model.category = value ?? model.category),
      ),
    ),
    if (templateMode)
      ItemFormTextField(
        fieldKey: 'item-form-subcategory',
        controller: model.subcategory,
        label: l.itemFormSubcategory,
      ),
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String?>(
        style: controlTextStyle(context),
        key: const Key('item-form-rarity'),
        initialValue: model.rarity,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l.itemFormRarity,
          border: const OutlineInputBorder(),
        ),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(l.itemFormNoRarity)),
          for (final r in itemRarities)
            DropdownMenuItem<String?>(value: r, child: Text(rarityLabel(l, r))),
        ],
        onChanged: (value) => update(() => model.rarity = value),
      ),
    ),
    SwitchListTile(
      key: const Key('item-form-attunement'),
      contentPadding: EdgeInsets.zero,
      title: Text(l.itemFormRequiresAttunement),
      value: model.attunement,
      onChanged: (value) => update(() => model.attunement = value),
    ),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ItemFormTextField(
            fieldKey: 'item-form-weight',
            controller: model.weight,
            label: l.itemFormWeight,
            keyboardType: _decimal,
            validator: (v) => validateOptionalDecimal(l, v),
          ),
        ),
        if (templateMode) ...[
          const SizedBox(width: 12),
          Expanded(
            child: ItemFormTextField(
              fieldKey: 'item-form-cost',
              controller: model.cost,
              label: l.itemFormCost(goldCoinLabel),
              keyboardType: _decimal,
              validator: (v) => validateOptionalDecimal(l, v),
            ),
          ),
        ],
      ],
    ),
  ];
}
