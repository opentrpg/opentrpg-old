import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../requirements/requirement.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'stat_value.dart';

class TriggerLine extends StatelessWidget {
  const TriggerLine(this.trigger, {super.key});

  final String trigger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final base = theme.textTheme.bodySmall;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: context.l10n.triggerLinePrefix,
            style: base?.copyWith(color: tokens.arcaneText, fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: trigger,
            style: base?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ],
      ),
      softWrap: true,
    );
  }
}

class ElementUsesLine extends StatelessWidget {
  const ElementUsesLine({
    super.key,
    required this.uses,
    required this.title,
    this.rechargeLabel,
    this.statKey = 'uses',
  });

  final ElementUses uses;

  final String title;
  final String Function(String recharge)? rechargeLabel;
  final String statKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.merge(AppTypography.numeric);
    final recharge = rechargeLabel?.call(uses.recharge) ?? uses.recharge;
    final max = '${uses.max}';
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: context.l10n.elementUsesPrefix(uses.current)),
          if (uses.maxBreakdown == null)
            TextSpan(text: max)
          else
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: MediaQuery.withNoTextScaling(
                child: StatValue(
                  statKey: statKey,
                  text: max,
                  title: context.l10n.elementUsesTitle(title),
                  breakdown: uses.maxBreakdown,
                  style: style,
                  inline: true,
                ),
              ),
            ),
          if (recharge.isNotEmpty) TextSpan(text: ' · $recharge'),
        ],
      ),
      key: Key('$statKey-line'),
      style: style,
    );
  }
}

class AvailableNowFilter extends StatelessWidget {
  const AvailableNowFilter({
    super.key = const Key('available-now'),
    required this.selected,
    required this.onChanged,
  });

  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(context.l10n.availableNowFilter),
    selected: selected,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    onSelected: onChanged,
  );
}
