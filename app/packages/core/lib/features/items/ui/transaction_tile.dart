import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../sessions/domain/session_dates.dart';
import '../data/models.dart';
import 'item_labels.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.system, required this.transaction});

  final GameSystemUi system;
  final Transaction transaction;

  static IconData _icon(TransactionType type) => switch (type) {
    TransactionType.purchase => Icons.shopping_cart_outlined,
    TransactionType.sale => Icons.sell_outlined,
    TransactionType.stashAdd => Icons.add_box_outlined,
    TransactionType.stashRemove => Icons.indeterminate_check_box_outlined,
    TransactionType.stashTake => Icons.move_to_inbox_outlined,
    TransactionType.stashReturn => Icons.outbox_outlined,
    TransactionType.stashMoneyAdd => Icons.savings_outlined,
    TransactionType.stashMoneySplit => Icons.call_split,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = transaction;
    final theme = Theme.of(context);
    final date = t.at == null
        ? null
        : formatNumericDateTime(t.at!.toLocal(), Localizations.localeOf(context));
    final isTrade = t.type == TransactionType.purchase || t.type == TransactionType.sale;
    final isGold =
        t.type == TransactionType.stashMoneyAdd || t.type == TransactionType.stashMoneySplit;

    final String? amount = switch (t.type) {
      TransactionType.purchase => '-${system.formatPrice(t.total)}',
      TransactionType.sale || TransactionType.stashMoneySplit => '+${system.formatPrice(t.total)}',
      TransactionType.stashMoneyAdd => system.formatPrice(t.total),
      _ => null,
    };
    final subtitle = [
      if (!isTrade) transactionTypeLabel(l, t.type, system.currencyTerm(context)),
      t.characterName,
      t.shopName,
      if (!isTrade && t.actorDisplayName.isNotEmpty) l.transactionBy(t.actorDisplayName),
      ?date,
    ].where((e) => e.isNotEmpty).join(' · ');

    return ListTile(
      key: Key('transaction-${t.id}'),
      leading: Icon(_icon(t.type)),
      title: Text(isGold ? t.itemName : '${t.itemName} ×${t.quantity}'),
      subtitle: Text(subtitle),
      trailing: amount == null
          ? null
          : Text(
              amount,
              style: theme.textTheme.titleSmall?.copyWith(
                color: t.type == TransactionType.purchase ? theme.colorScheme.error : null,
              ),
            ),
    );
  }
}
