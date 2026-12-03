import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/row_icon.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart';

import '../../../ui/action_type.dart';
import 'clamped_description.dart';
import 'combat_support.dart';

class CombatActionRow extends StatelessWidget {
  const CombatActionRow({
    super.key,
    required this.title,
    this.original,
    this.icon,
    this.iconColor,
    this.actionKind,
    this.actionLabel,
    this.cost,
    this.costKey,
    this.badge,
    this.subtitle,
    this.subtitleKey,
    this.info,
    this.action,
    this.actions = const [],
    this.details = const [],
  });

  final String title;

  final String? original;
  final AppIcons? icon;

  final Color? iconColor;

  final ActionKind? actionKind;

  final String? actionLabel;

  final String? cost;
  final Key? costKey;

  final Widget? badge;
  final String? subtitle;
  final Key? subtitleKey;

  final Widget? info;

  final Widget? action;

  final List<Widget> actions;
  final List<Widget> details;

  static const actionShare = 0.45;

  static const inlineActionMaxScale = 1.15;

  static const inlineActionMinWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final indent = icon == null ? 0.0 : RowIcon.extentOf(context) + 8;
    final kind = actionKind;
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    final heading = Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        NameWithOriginal(title, original: original, style: titleStyle),
        if (kind != null) ActionTypeChip(kind, label: actionLabel, compact: true),
        if (cost != null)
          Text(cost!, key: costKey, style: numericStyle(theme.textTheme.labelMedium)),
        ?badge,
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final action = this.action;
          final inline =
              action != null &&
              MediaQuery.textScalerOf(context).scale(1) <= inlineActionMaxScale &&
              constraints.maxWidth >= inlineActionMinWidth;
          final below = [if (action != null && !inline) action, ...actions];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RowIcon(icon!, color: iconColor),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heading,
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: ClampedDescription(
                              subtitle!,
                              title: title,
                              textKey: subtitleKey,
                              style: muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?info,
                  if (inline)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth * actionShare),
                        child: action,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(left: indent, top: 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: details),
                ),
              if (below.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: below,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
