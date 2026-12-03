import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../l10n/dnd5e_l10n.dart';
import 'action_type.dart';

class ActionTypeChip extends StatelessWidget {
  const ActionTypeChip(this.kind, {super.key, this.label, this.compact = false, this.castingTime});

  factory ActionTypeChip.castingTime(String? castingTime, {Key? key, bool compact = false}) {
    final timing = ActionKind.fromCastingTime(castingTime);
    return ActionTypeChip(timing.kind, key: key, compact: compact, castingTime: castingTime);
  }

  static const backgroundAlpha = 0.16;

  final ActionKind kind;
  final String? label;
  final bool compact;
  final String? castingTime;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final l = context.l5e;
    final color = kind.color(tokens);
    final text = kind.textColor(tokens);
    final style = (compact ? theme.textTheme.labelSmall : theme.textTheme.labelMedium)?.copyWith(
      color: text,
    );
    final timing = castingTime == null ? null : ActionKind.fromCastingTime(castingTime, l: l);
    final name = label ?? timing?.labelOf(l) ?? kind.labelOf(l);
    return Semantics(
      label: l.actionTypeSemantics(name),
      excludeSemantics: true,
      child: Container(
        key: Key('action-kind-${kind.name}'),
        padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 1 : 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: backgroundAlpha),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(timing?.icon ?? kind.icon, size: compact ? 12 : 14, color: text),
            SizedBox(width: compact ? 3 : 4),
            Flexible(child: Text(name, style: style)),
          ],
        ),
      ),
    );
  }
}

class CastingTimeSubtitle extends StatelessWidget {
  const CastingTimeSubtitle({super.key, required this.castingTime, required this.text});

  final String? castingTime;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (castingTime == null) return Text(text);
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [ActionTypeChip.castingTime(castingTime, compact: true), Text(text)],
    );
  }
}
