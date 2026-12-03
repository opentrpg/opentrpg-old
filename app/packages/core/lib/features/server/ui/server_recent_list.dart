import 'package:flutter/material.dart';

import '../../../l10n/core_localizations.dart';

class ServerRecentList extends StatelessWidget {
  const ServerRecentList({
    super.key,
    required this.urls,
    required this.current,
    required this.onSelect,
    required this.onRemove,
  });

  final List<String> urls;
  final String current;
  final void Function(String url) onSelect;
  final void Function(String url) onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = CoreLocalizations.of(context);
    Widget background(Alignment alignment) => Container(
      color: theme.colorScheme.errorContainer,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Icon(Icons.delete_outline),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        Text(l10n.serverPageRecentTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(l10n.serverPageRecentHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        for (final url in urls)
          Dismissible(
            key: ValueKey('recent-$url'),
            direction: DismissDirection.horizontal,
            background: background(Alignment.centerLeft),
            secondaryBackground: background(Alignment.centerRight),
            onDismissed: (_) => onRemove(url),
            child: ListTile(
              key: Key('server-recent-$url'),
              leading: Icon(url == current ? Icons.check_circle : Icons.history),
              title: Text(url),
              onTap: () => onSelect(url),
            ),
          ),
      ],
    );
  }
}
