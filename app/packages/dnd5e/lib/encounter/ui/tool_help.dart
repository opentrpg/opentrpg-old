import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'tool_rail.dart';

export 'tool_help_content.dart';

Future<void> showToolHelp(BuildContext context, TableTool tool) {
  final l = context.l5e;
  final help = toolHelp(l, tool);
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      final tokens = context.tokens;
      Widget line(ToolHelpLine entry, {bool key = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: key ? entry.what : '${entry.what}: ',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: key ? tokens.emberText : tokens.bone,
                ),
              ),
              if (key) const TextSpan(text: '  '),
              TextSpan(text: entry.does),
            ],
          ),
        ),
      );
      return AlertDialog(
        key: Key('tool-help-${tool.name}'),
        title: Row(
          children: [
            AppIcon(tool.icon, size: 22, color: tokens.boneMuted),
            const SizedBox(width: 10),
            Expanded(child: Text(toolLabel(l, tool))),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(help.purpose),
                const SizedBox(height: 12),
                for (final b in help.buttons) line(b),
                const SizedBox(height: 4),
                line((what: l.toolRailHelpPin, does: l.toolRailHelpPinDoes)),
                line((what: l.toolRailHelpWindow, does: l.toolRailHelpWindowDoes)),
                const SizedBox(height: 12),
                Text(l.toolRailHelpShortcuts, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                for (final k in help.keys) line(k, key: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.toolRailHelpClose),
          ),
        ],
      );
    },
  );
}
