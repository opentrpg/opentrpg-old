import '../l10n/dnd5e_l10n.dart';
import 'item_modes.dart';

String switchCostLabel(Dnd5eLocalizations l, SwitchCost cost, String? text) => switch (cost) {
  SwitchCost.none => l.itemModeCostNone,
  SwitchCost.objectInteraction => l.itemModeCostObjectInteraction,
  SwitchCost.bonusAction => l.itemModeCostBonusAction,
  SwitchCost.action => l.itemModeCostAction,
  SwitchCost.custom => text ?? l.itemModeCostCustom,
};
