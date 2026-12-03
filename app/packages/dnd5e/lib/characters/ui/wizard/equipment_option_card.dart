import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/textures.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;

import '../../../catalog/data/models.dart' hide Page;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import 'equipment_phrases.dart';

class EquipmentOptionCard extends StatelessWidget {
  const EquipmentOptionCard({
    super.key,
    required this.keyPrefix,
    required this.option,
    required this.selected,
    required this.picks,
    required this.onTap,
    required this.onPick,
  });

  final String keyPrefix;
  final StartingEquipmentOption option;
  final bool selected;
  final List<List<EquipmentCategoryItem>> picks;
  final VoidCallback onTap;
  final void Function(int category) onPick;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final title = equipmentOptionTitle(l, option);
    final only = option.items.length == 1 && option.categories.isEmpty ? option.items.single : null;
    final single =
        only != null &&
            only.templateId != null &&
            only.quantity == 1 &&
            foldForSearch(equipmentItemName(only)) == foldForSearch(title)
        ? only
        : null;
    return RuneCard(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      borderColor: selected ? tokens.ember : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: single != null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: selected ? tokens.ember : tokens.boneMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (single != null)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          key: Key('equipment-option-title-$keyPrefix'),
                          style: optionTitleStyle(context),
                        ),
                      ),
                      DetailInfoButton(
                        key: Key('detail-item-${single.templateId}'),
                        onPressed: () => openItemDetail(context, single.templateId!),
                      ),
                    ],
                  )
                else
                  Text(
                    title,
                    key: Key('equipment-option-title-$keyPrefix'),
                    style: optionTitleStyle(context),
                  ),
                if (equipmentOptionIsComposed(l, option) && title != option.label)
                  Text(
                    option.label,
                    key: Key('equipment-option-original-$keyPrefix'),
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                  ),
                for (final item in single == null ? option.items : const <StartingItem>[])
                  if (item.templateId == null)
                    NameWithOriginal(
                      equipmentQtyName(item),
                      original: item.originalName,
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: NameWithOriginal(
                            equipmentQtyName(item),
                            original: item.originalName,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        DetailInfoButton(
                          key: Key('detail-item-${item.templateId}'),
                          onPressed: () => openItemDetail(context, item.templateId!),
                        ),
                      ],
                    ),
                for (var k = 0; k < option.categories.length; k++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: selected
                        ? OutlinedButton(
                            key: Key('equipment-pick-$keyPrefix-$k'),
                            onPressed: () => onPick(k),
                            child: Text(
                              picks[k].isEmpty
                                  ? l.wizardEquipmentPick(
                                      option.categories[k].choose,
                                      equipmentCategoryName(option.categories[k]),
                                    )
                                  : l.wizardEquipmentPicked(
                                      picks[k]
                                          .map(
                                            (e) => localizedTerm(
                                              GlossaryGroup.items,
                                              e.name,
                                              index: e.index,
                                              capitalize: true,
                                            ),
                                          )
                                          .join(', '),
                                      picks[k].length,
                                      option.categories[k].choose,
                                    ),
                            ),
                          )
                        : Text(
                            l.wizardEquipmentPick(
                              option.categories[k].choose,
                              equipmentCategoryName(option.categories[k]),
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
