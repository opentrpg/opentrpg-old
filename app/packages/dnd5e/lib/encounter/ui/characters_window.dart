import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../session/party_controller.dart';
import '../../session/party_models.dart';
import 'character_row.dart';

class CampaignCharactersList extends ConsumerWidget {
  const CampaignCharactersList({
    super.key,
    required this.campaignId,
    required this.inFight,
    required this.onAddToFight,
  });

  final String campaignId;

  final Set<String> inFight;
  final ValueChanged<PartyMember> onAddToFight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final party = ref.watch(partyControllerProvider(campaignId));
    return party.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(partyControllerProvider(campaignId)),
          child: Text(context.l5e.charactersWindowLoadError),
        ),
      ),
      data: (members) {
        if (members.isEmpty) {
          return EmptyState(
            title: context.l5e.charactersWindowEmptyTitle,
            icon: AppIcons.users,
            message: context.l5e.charactersWindowEmptyMessage,
          );
        }
        final players = [
          for (final m in members)
            if (m.ownerUserId != null) m,
        ];
        final npcs = [
          for (final m in members)
            if (m.ownerUserId == null) m,
        ];
        return ListView(
          key: const Key('characters-window-list'),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            if (players.isNotEmpty) ...[
              _Heading(context.l5e.charactersWindowPlayers, players.length),
              for (final m in players) _row(m),
            ],
            if (npcs.isNotEmpty) ...[
              _Heading(context.l5e.charactersWindowNpc, npcs.length),
              for (final m in npcs) _row(m),
            ],
          ],
        );
      },
    );
  }

  Widget _row(PartyMember m) =>
      CharacterRow(member: m, fighting: inFight.contains(m.id), onAdd: () => onAddToFight(m));
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.count);

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(
        context.l5e.charactersWindowHeading(title, count),
        style: theme.textTheme.labelLarge?.copyWith(color: context.tokens.boneMuted),
      ),
    );
  }
}
