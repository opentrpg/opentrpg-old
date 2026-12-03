import 'package:material_ui/material_ui.dart';

import '../../../../l10n/core_l10n.dart';

class PlayerErrorView extends StatelessWidget {
  const PlayerErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.sessionRetry),
          ),
        ],
      ),
    ),
  );
}
