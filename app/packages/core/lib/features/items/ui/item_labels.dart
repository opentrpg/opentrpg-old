import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaign_items_repository.dart';
import '../data/models.dart';
import '../domain/items_format.dart';

String transactionTypeLabel(CoreLocalizations l, TransactionType type, CurrencyTerm currency) =>
    switch (type) {
      TransactionType.purchase => l.transactionTypePurchase,
      TransactionType.sale => l.transactionTypeSale,
      TransactionType.stashAdd => l.transactionTypeStashAdd,
      TransactionType.stashRemove => l.transactionTypeStashRemove,
      TransactionType.stashTake => l.transactionTypeStashTake,
      TransactionType.stashReturn => l.transactionTypeStashReturn,
      TransactionType.stashMoneyAdd => l.transactionTypeStashMoneyAdd(
        currency.noun,
        currency.capitalized,
      ),
      TransactionType.stashMoneySplit => l.transactionTypeStashMoneySplit(
        currency.noun,
        currency.capitalized,
      ),
    };

String inventoryGroupLabel(CoreLocalizations l, InventoryGroup group) => switch (group) {
  InventoryGroup.equipped => l.inventoryGroupEquipped,
  InventoryGroup.backpack => l.inventoryGroupBackpack,
  InventoryGroup.consumables => l.inventoryGroupConsumables,
};

String itemSourceLabel(CoreLocalizations l, ItemSource source, GameSystemUi system) =>
    switch (source) {
      ItemSource.all => l.itemSourceAll,
      ItemSource.catalog => system.builtInSourceLabel,
      ItemSource.homebrew => l.itemSourceHomebrew,
    };
