import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_support.dart';

class PanelFact extends StatelessWidget {
  const PanelFact({super.key, required this.label, required this.value, this.detail});

  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
          if (detail != null)
            Text(
              detail!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class FeatureReminder extends StatelessWidget {
  const FeatureReminder({
    super.key,
    required this.icon,
    required this.title,
    this.original,
    required this.text,
    this.actionKind,
    this.featureIndex,
    this.children = const [],
  });

  final AppIcons icon;
  final String title;
  final String? original;
  final String text;
  final String? featureIndex;
  final ActionKind? actionKind;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CombatActionRow(
    icon: icon,
    title: title,
    original: original,
    actionKind: actionKind,
    subtitle: text,
    info: featureIndex == null ? null : FeatureInfoButton(index: featureIndex!),
    details: children,
  );
}
