import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/styled_card.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../characters/data/characters_controller.dart';
import '../../characters/data/characters_repository.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import '../../../l10n/core_l10n.dart';
import 'general/campaign_section_page.dart';
export 'unassigned_characters_banner.dart';

const _npc = '__npc__';

class AssignCharactersPage extends ConsumerStatefulWidget {
  const AssignCharactersPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<AssignCharactersPage> createState() => _AssignCharactersPageState();
}

class _AssignCharactersPageState extends ConsumerState<AssignCharactersPage> {
  final Set<String> _saving = {};

  Future<void> _assign(CharacterSummary character, String? userId) async {
    setState(() => _saving.add(character.id));
    try {
      await ref.read(charactersRepositoryProvider).setOwner(character.id, userId);
      await ref.read(campaignCharactersControllerProvider(widget.campaignId).notifier).reload();
      if (mounted) {
        showAppMessage(
          context,
          userId == null
              ? context.l10n.assignCharactersNpc(character.name)
              : context.l10n.assignCharactersAssigned(character.name),
        );
      }
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          describeApiError(error, byStatus: {400: context.l10n.assignCharactersOnlyPlayers}),
        );
      }
    } finally {
      if (mounted) setState(() => _saving.remove(character.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final campaign = ref.watch(campaignDetailControllerProvider(widget.campaignId)).value;
    final characters = ref.watch(campaignCharactersControllerProvider(widget.campaignId));
    final canWrite = ref.watch(canWriteProvider);
    final players = [
      for (final m in campaign?.members ?? const <Member>[])
        if (m.role == CampaignRole.player) m,
    ];
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assignCharactersTitle)),
      body: characters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(describeApiError(error))),
        data: (list) {
          final pending = list.where((c) => c.isAwaitingAssignment).toList();
          return ListView(
            key: const Key('assign-characters-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.assignCharactersIntro, style: theme.textTheme.bodyMedium),
              if (players.isEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.assignCharactersNoPlayers,
                  key: const Key('assign-no-players'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: tokens.arcaneText),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    key: const Key('assign-open-members'),
                    style: tonalButtonStyle(context),
                    onPressed: () => context.push(
                      AppRoutes.campaignSection(widget.campaignId, CampaignSection.members),
                    ),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(l10n.assignCharactersInvite),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (pending.isEmpty)
                Text(
                  l10n.assignCharactersAllAssigned,
                  key: const Key('assign-done'),
                  style: theme.textTheme.titleMedium,
                ),
              for (final character in pending)
                StyledCard(
                  key: Key('assign-${character.id}'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(character.name, style: AppTypography.name(theme.textTheme.titleMedium)),
                      Text(
                        l10n.assignCharactersPrevious('${character.previousOwnerName}'),
                        style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                      ),
                      const SizedBox(height: 8),
                      Tooltip(
                        message: canWrite ? '' : needsConnectionMessage,
                        child: DropdownButtonFormField<String>(
                          style: controlTextStyle(context),
                          key: Key('assign-select-${character.id}'),
                          isExpanded: true,
                          decoration: InputDecoration(labelText: l10n.assignCharactersPlayerLabel),
                          items: [
                            for (final m in players)
                              DropdownMenuItem(value: m.userId, child: Text(m.displayName)),
                            DropdownMenuItem(
                              value: _npc,
                              child: Text(l10n.assignCharactersLeaveNpc),
                            ),
                          ],
                          onChanged: !canWrite || _saving.contains(character.id)
                              ? null
                              : (value) => _assign(character, value == _npc ? null : value),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const Key('assign-finish'),
                  onPressed: () => context.go(AppRoutes.campaign(widget.campaignId)),
                  child: Text(l10n.assignCharactersFinish),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
