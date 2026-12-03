import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_l10n.dart';
import '../systems/system_registry.dart';
import '../theme/app_icon.dart';
import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'breakdown.dart';

Widget breakdownSourceIcon(
  BreakdownPart part, {
  double size = 20,
  Color? color,
  AppIcons? systemIcon,
}) {
  if (systemIcon != null) return AppIcon(systemIcon, size: size, color: color);
  switch (part.source) {
    case 'race':
    case 'subrace':
      return AppIcon(AppIcons.users, size: size, color: color);
    case 'item':
      return AppIcon(AppIcons.treasure, size: size, color: color);
    case 'proficiency':
    case 'expertise':
      return AppIcon(AppIcons.d20, size: size, color: color);
    case 'armor':
    case 'shield':
      return AppIcon(AppIcons.shield, size: size, color: color);
    case 'override':
      return Icon(Icons.edit, size: size, color: color);
    case 'class':
    case 'feature':
      return AppIcon(AppIcons.book, size: size, color: color);
    case 'ability':
      return Icon(Icons.bolt, size: size, color: color);
    case 'base':
      return Icon(Icons.tag, size: size, color: color);
    default:
      return AppIcon(AppIcons.book, size: size, color: color);
  }
}

Future<void> showBreakdownSheet(
  BuildContext context, {
  required String title,
  required ValueBreakdown breakdown,
  String? totalText,
  List<String> lines = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        BreakdownSheet(title: title, breakdown: breakdown, totalText: totalText, lines: lines),
  );
}

class BreakdownSheet extends StatelessWidget {
  const BreakdownSheet({
    super.key,
    required this.title,
    required this.breakdown,
    this.totalText,
    this.lines = const [],
  });

  final String title;
  final ValueBreakdown breakdown;
  final String? totalText;

  final List<String> lines;

  static String partText(BreakdownPart part, {required bool first}) =>
      first && part.source == 'base' && part.value >= 0
      ? '${part.value}'
      : formatModifier(part.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final system = context
        .findAncestorWidgetOfExactType<UncontrolledProviderScope>()
        ?.container
        .read(defaultGameSystemUiProvider);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: SingleChildScrollView(
          key: const Key('breakdown-sheet'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, key: const Key('breakdown-title'), style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    lines[i],
                    key: Key('breakdown-line-$i'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              if (breakdown.parts.isEmpty && lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(context.l10n.breakdownEmpty, style: theme.textTheme.bodyMedium),
                ),
              for (var i = 0; i < breakdown.parts.length; i++)
                Padding(
                  key: Key('breakdown-part-$i'),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      breakdownSourceIcon(
                        breakdown.parts[i],
                        systemIcon: system?.breakdownIcon(breakdown.parts[i]),
                        color:
                            breakdown.parts[i].source == 'item' ||
                                breakdown.parts[i].source == 'override'
                            ? tokens.emberText
                            : tokens.inkMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(breakdown.parts[i].label)),
                      Text(
                        partText(breakdown.parts[i], first: i == 0),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              Divider(color: tokens.rune),
              Row(
                children: [
                  Expanded(
                    child: Text(context.l10n.breakdownTotal, style: theme.textTheme.titleMedium),
                  ),
                  Text(
                    totalText ?? '${breakdown.total}',
                    key: const Key('breakdown-total'),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
