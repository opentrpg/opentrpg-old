import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_support.dart';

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
