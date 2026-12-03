import 'package:material_ui/material_ui.dart';

import '../../../core/characters/models.dart' show CharacterSummary;
import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';

class BuyerPicker extends StatelessWidget {
  const BuyerPicker({
    super.key,
    required this.system,
    required this.mine,
    required this.buyer,
    required this.onChanged,
  });

  final GameSystemUi system;
  final List<CharacterSummary> mine;
  final CharacterSummary buyer;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = controlTextStyle(context);
    return Row(
      children: [
        Text('${context.l10n.shopBuyerWith} ', style: theme.textTheme.bodyMedium),
        Flexible(
          child: mine.length < 2
              ? Text(
                  buyer.name,
                  key: const Key('shop-buyer-name'),
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('shop-buyer'),
                    value: buyer.id,
                    isExpanded: true,
                    itemHeight: null,
                    style: style,
                    selectedItemBuilder: (_) => [
                      for (final c in mine)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                    ],
                    items: [
                      for (final c in mine)
                        DropdownMenuItem(
                          key: Key('shop-buyer-${c.id}'),
                          value: c.id,
                          child: _BuyerOption(name: c.name, line: system.rosterSubtitle(c)),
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

class _BuyerOption extends StatelessWidget {
  const _BuyerOption({required this.name, required this.line});

  final String name;
  final String line;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        if (line.isNotEmpty)
          Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.tokens.boneMuted),
          ),
      ],
    ),
  );
}
