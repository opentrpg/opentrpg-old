import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../requirements/requirement.dart';
import 'detail_widgets.dart';
import 'requirement_chips.dart';

class ConditionedEntry extends StatelessWidget {
  const ConditionedEntry({
    super.key,
    required this.title,
    this.originalTitle,
    this.subtitle,
    this.trigger,
    this.requirements = const [],
    this.uses,
    this.rechargeLabel,
    this.description,
    this.action,
    this.leading,
    this.trailing,
    this.keyPrefix,
    required this.gm,
  });

  final String title;

  final String? originalTitle;
  final String? subtitle;
  final String? trigger;
  final List<Requirement> requirements;
  final ElementUses? uses;
  final String Function(String recharge)? rechargeLabel;
  final Widget? description;

  final Widget? action;
  final Widget? leading;

  final Widget? trailing;

  final String? keyPrefix;

  final String gm;

  static const dimmed = 0.6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = isAvailableNow(requirements);
    final prefix = keyPrefix;
    Widget dim(Widget child) => available ? child : Opacity(opacity: dimmed, child: child);
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    return Semantics(
      container: true,
      hint: available ? null : context.l10n.conditionedEntryUnavailable,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null)
                  Padding(padding: const EdgeInsets.only(right: 8), child: dim(leading!)),
                Expanded(
                  child: dim(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NameWithOriginal(title, original: originalTitle, style: titleStyle),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (trigger != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TriggerLine(trigger!, key: prefix == null ? null : Key('$prefix-trigger')),
              ),
            if (requirements.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: RequirementChips(
                  requirements,
                  keyPrefix: prefix == null ? null : '$prefix-requirement',
                  gm: gm,
                ),
              ),
            if (uses != null && available)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ElementUsesLine(
                  uses: uses!,
                  title: title,
                  rechargeLabel: rechargeLabel,
                  statKey: prefix == null ? 'uses' : '$prefix-uses',
                ),
              ),
            if (description != null)
              Padding(padding: const EdgeInsets.only(top: 4), child: dim(description!)),
            if (action != null && available)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Align(alignment: AlignmentDirectional.centerEnd, child: action),
              ),
          ],
        ),
      ),
    );
  }
}
