import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/characters/models.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/character_permissions.dart';
import 'character_avatar.dart';

class CharacterHeader extends StatelessWidget {
  const CharacterHeader({
    super.key,
    required this.system,
    required this.character,
    required this.permissions,
    required this.onSubmit,
    required this.onActivate,
    this.showHeadline = true,
  });

  final GameSystemUi system;
  final CharacterDetail character;
  final CharacterPermissions permissions;

  final bool showHeadline;
  final VoidCallback onSubmit;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final pending = c.pendingChangeRequests.where((r) => r.isPending).length;

    return system.characterAccent(
      c,
      child: Builder(builder: (context) => _buildHeader(context, pending)),
    );
  }

  Widget _buildHeader(BuildContext context, int pending) {
    final c = character;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final headline = showHeadline ? system.characterHeadline(c) : null;
    final l10n = context.l10n;
    final owner = c.ownerUserId == null
        ? l10n.characterHeaderNpc
        : c.ownerDisplayName ?? l10n.characterHeaderPlayer;
    final identity = Column(
      key: const Key('character-identity'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?headline,
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              owner,
              key: const Key('character-owner'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
            Chip(
              key: const Key('character-status'),
              label: Text(c.status.label),
              labelStyle: theme.textTheme.labelSmall,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
            ),
            ...system.characterBadges(c),
            if (pending > 0)
              ActionChip(
                key: const Key('character-pending'),
                avatar: const Icon(Icons.hourglass_top, size: 16),
                label: Text(l10n.characterHeaderPending(pending)),
                visualDensity: VisualDensity.compact,
                onPressed: () => context.push(AppRoutes.changeRequests(c.campaignId)),
              ),
          ],
        ),
      ],
    );
    final actions = Wrap(
      key: const Key('character-actions'),
      spacing: 8,
      runSpacing: 8,
      children: [
        ...system.characterActions(context, c, isDm: permissions.isDm),
        if (permissions.canEdit)
          OfflineAware(
            builder: (context, canWrite) => FilledButton.tonalIcon(
              key: const Key('character-edit'),
              style: tonalButtonStyle(context),
              onPressed: !canWrite ? null : () => context.push(AppRoutes.characterEdit(c.id)),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.characterHeaderEdit),
            ),
          ),
        if (permissions.canSubmit)
          FilledButton.icon(
            key: const Key('character-submit'),
            onPressed: onSubmit,
            icon: const Icon(Icons.send_outlined),
            label: Text(l10n.characterHeaderSubmit(system.gameMasterTerm(context).short)),
          ),
        if (permissions.canActivate)
          FilledButton.icon(
            key: const Key('character-activate'),
            onPressed: onActivate,
            icon: const Icon(Icons.check_circle_outline),
            label: Text(l10n.characterHeaderActivate),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        key: const Key('character-header'),
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CharacterAvatar(character: c, canEdit: permissions.canEdit),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [identity, actions],
            ),
          ),
        ],
      ),
    );
  }
}
