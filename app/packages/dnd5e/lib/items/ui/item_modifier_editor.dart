import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../catalog/data/models.dart' show itemModifierKinds;
import '../../catalog/domain/catalog_format.dart';
import '../../catalog/domain/item_modifier_format.dart';
import '../../characters/domain/character_format.dart' show skillLabel;
import '../../characters/models.dart' show abilityKeys;
import '../../l10n/dnd5e_l10n.dart';
import 'item_form_model.dart';

class ItemModifierCard extends StatelessWidget {
  const ItemModifierCard({
    super.key,
    required this.index,
    required this.row,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final ItemFormModifier row;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  String? _validateValue(Dnd5eLocalizations l, String kind, String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    final min = kind == 'AbilitySet' ? 1 : -10;
    if (parsed == null || parsed < min || parsed > 30) return l.itemFormValueRange(min);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final isScore = row.kind == 'AbilitySet';
    final targetItems = <DropdownMenuItem<String?>>[
      if (!modifierTargetsAbility(row.kind))
        DropdownMenuItem<String?>(
          value: null,
          child: Text(modifierTargetsSkill(row.kind) ? l.itemFormAllSkills : l.itemFormAll),
        ),
      if (modifierTargetsSkill(row.kind))
        for (final skill in modifierSkillIndexes)
          DropdownMenuItem<String?>(value: skill, child: Text(skillLabel(l, skill)))
      else
        for (final ability in abilityKeys)
          DropdownMenuItem<String?>(value: ability, child: Text(abilityLabel(l, ability))),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 4),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      style: controlTextStyle(context),
                      key: Key('modifier-kind-$index'),
                      initialValue: row.kind,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l.itemFormModifierType,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final kind in itemModifierKinds)
                          DropdownMenuItem(
                            value: kind,
                            child: Text(itemModifierKindLabel(l, kind)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        row.setKind(value);
                        onChanged();
                      },
                    ),
                  ),
                ),
                IconButton(
                  key: Key('modifier-remove-$index'),
                  tooltip: l.itemFormRemoveModifier,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (modifierHasTarget(row.kind)) ...[
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: KeyedSubtree(
                          key: ValueKey('${row.kind}-target'),
                          child: DropdownButtonFormField<String?>(
                            style: controlTextStyle(context),
                            key: Key('modifier-target-$index'),
                            initialValue: row.target,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: modifierTargetsSkill(row.kind)
                                  ? l.itemFormTargetSkill
                                  : modifierTargetsSave(row.kind)
                                  ? l.itemFormTargetSave
                                  : l.itemFormTargetAbility,
                              border: const OutlineInputBorder(),
                            ),
                            items: targetItems,
                            onChanged: (value) {
                              row.target = value;
                              onChanged();
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        key: Key('modifier-value-$index'),
                        onChanged: (_) => onChanged(),
                        controller: row.value,
                        keyboardType: const TextInputType.numberWithOptions(signed: true),
                        validator: (v) => _validateValue(l, row.kind, v),
                        decoration: InputDecoration(
                          labelText: isScore ? l.itemFormScore : l.itemFormValue,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  describeItemModifier(l, row.read()),
                  key: Key('modifier-summary-$index'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
