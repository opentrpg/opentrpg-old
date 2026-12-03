import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'class_panel_context.dart';
import 'panel_data.dart';
import 'panel_resource_actions.dart';

Widget? _resourceProblem(
  BuildContext context,
  ClassPanelContext panel,
  CharacterResource? resource,
  String keyPrefix,
  String label,
  int minLevel,
) {
  final theme = Theme.of(context);
  final l = context.l5e;
  final style = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
  if (panel.level < minLevel) {
    return Text(
      l.combatPanelResourceLocked(label, minLevel),
      key: Key('$keyPrefix-locked'),
      style: style,
    );
  }
  if (resource == null || resource.max <= 0) {
    return Row(
      key: Key('$keyPrefix-unavailable'),
      children: [
        Icon(Icons.info_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(child: Text(l.combatPanelResourceUnavailable(label), style: style)),
      ],
    );
  }
  return null;
}

class ClassResourceCountRow extends StatelessWidget {
  const ClassResourceCountRow({
    super.key,
    required this.panel,
    required this.resource,
    required this.keyPrefix,
    required this.title,
    this.original,
    required this.icon,
    this.label,
    this.minLevel = 1,
    this.subtitle,
    this.info,
    this.trailing,
  });

  final ClassPanelContext panel;
  final CharacterResource? resource;
  final String keyPrefix;
  final String title;
  final String? original;
  final AppIcons icon;
  final String? label;
  final int minLevel;
  final String? subtitle;
  final Widget? info;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final r = resource;
    final problem = _resourceProblem(
      context,
      panel,
      r,
      keyPrefix,
      label ?? context.l5e.combatPanelUses,
      minLevel,
    );
    return CombatActionRow(
      title: title,
      original: original,
      icon: icon,
      cost: problem == null ? usesText(r!) : null,
      costKey: Key('$keyPrefix-uses'),
      subtitle: problem == null ? subtitle : null,
      info: info,
      action: trailing,
      details: [?problem],
    );
  }
}

class ClassResourceActionRow extends ConsumerWidget {
  const ClassResourceActionRow({
    super.key,
    required this.panel,
    required this.resourceKey,
    required this.title,
    this.original,
    required this.actionKey,
    required this.buttonLabel,
    required this.icon,
    this.minLevel = 1,
    this.success,
    this.description,
    this.onUse,
    this.extra = const [],
    this.actionKind,
    this.featureIndex,
  });

  final ClassPanelContext panel;
  final String resourceKey;
  final String title;
  final String? original;
  final String actionKey;
  final String buttonLabel;
  final AppIcons icon;
  final int minLevel;
  final String? success;
  final String? description;
  final Future<void> Function(BuildContext context, WidgetRef ref, CharacterResource resource)?
  onUse;
  final List<Widget> extra;
  final ActionKind? actionKind;
  final String? featureIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resource = findResource(panel.character, resourceKey);
    final unlocked = panel.level >= minLevel;
    final problem = _resourceProblem(
      context,
      panel,
      resource,
      actionKey,
      context.l5e.combatPanelUses,
      minLevel,
    );
    final usable =
        resource != null &&
        resource.max > 0 &&
        (resource.max >= unlimitedUses || remainingOf(resource) > 0);
    return CombatActionRow(
      title: title,
      original: original,
      icon: icon,
      actionKind: unlocked ? actionKind : null,
      cost: problem == null ? usesText(resource!) : null,
      costKey: Key('$actionKey-uses'),
      subtitle: description,
      info: featureIndex == null ? null : FeatureInfoButton(index: featureIndex!),
      action: unlocked
          ? FilledButton.tonalIcon(
              key: Key(actionKey),
              style: tonalButtonStyle(context),
              onPressed: panel.canEdit && usable
                  ? () => onUse != null
                        ? onUse!(context, ref, resource)
                        : spendClassResource(
                            context,
                            ref,
                            panel.character,
                            resource,
                            success: success,
                          )
                  : null,
              icon: AppIcon(icon, size: 18),
              label: Text(buttonLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
            )
          : null,
      details: [?problem, ...extra],
    );
  }
}
