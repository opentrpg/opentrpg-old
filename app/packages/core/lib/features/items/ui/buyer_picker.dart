import 'package:material_ui/material_ui.dart';

import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/theme/components.dart';
import '../../../l10n/core_l10n.dart';

class BuyerPicker extends StatelessWidget {
  const BuyerPicker({super.key, required this.mine, required this.buyer, required this.onChanged});

  final List<CharacterSummary> mine;
  final CharacterSummary buyer;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text('${context.l10n.shopBuyerWith} ', style: theme.textTheme.bodyMedium),
        Flexible(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('shop-buyer'),
              value: buyer.id,
              isExpanded: true,
              style: controlTextStyle(context),
              items: [
                for (final c in mine)
                  DropdownMenuItem(
                    key: Key('shop-buyer-${c.id}'),
                    value: c.id,
                    child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) {
                if (id != null && id != buyer.id) onChanged(id);
              },
            ),
          ),
        ),
      ],
    );
  }
}
