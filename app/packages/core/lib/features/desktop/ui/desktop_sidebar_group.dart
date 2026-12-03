import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';

enum DesktopSidebarGroup {
  game,
  world,
  trade,
  reference,
  campaign;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    game => l10n.desktopSidebarGroupGame,
    world => l10n.desktopSidebarGroupWorld,
    trade => l10n.desktopSidebarGroupTrade,
    reference => l10n.desktopSidebarGroupReference,
    campaign => l10n.desktopSidebarGroupCampaign,
  };
}

class DesktopSidebarGroupHeader extends StatelessWidget {
  const DesktopSidebarGroupHeader({super.key, required this.group, required this.folded});

  final DesktopSidebarGroup group;
  final bool folded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (folded) {
      return Padding(
        key: Key('desktop-group-${group.name}'),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Divider(height: 1, color: tokens.rune),
      );
    }
    final label = group.labelIn(context.l10n);
    return Padding(
      key: Key('desktop-group-${group.name}'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Semantics(
        header: true,
        label: label,
        child: ExcludeSemantics(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tokens.boneMuted,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
