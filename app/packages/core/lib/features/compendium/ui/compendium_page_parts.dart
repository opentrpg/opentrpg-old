import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';

class CompendiumKeepAlive extends StatefulWidget {
  const CompendiumKeepAlive({super.key, required this.child});

  final Widget child;

  @override
  State<CompendiumKeepAlive> createState() => CompendiumKeepAliveState();
}

class CompendiumKeepAliveState extends State<CompendiumKeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class CompendiumAttributionFooter extends ConsumerWidget {
  const CompendiumAttributionFooter({super.key, required this.credit});

  final SystemAttribution credit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serverText = credit.serverText;
    final text = serverText == null ? null : ref.watch(serverText).value;
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 96),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SingleChildScrollView(
            child: Text(
              text == null || text.isEmpty ? credit.text : text,
              key: const Key('compendium-attribution'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}
