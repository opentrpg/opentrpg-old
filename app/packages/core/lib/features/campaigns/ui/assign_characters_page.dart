import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../characters/data/characters_controller.dart';
import '../../characters/data/characters_repository.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import 'general/campaign_section_page.dart';

/// Value of the selector that turns the character into an NPC.
const _npc = '__npc__';

/// "Asignar personajes": the characters of an imported campaign that still have
/// no player, each with the player who had it on the other server and a
/// selector of the current players. Assigning is a direct action of the owner
/// or a DM (no change request). The players are invited first, as usual.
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
          userId == null ? '${character.name} queda como PNJ.' : '${character.name} asignado.',
        );
      }
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          describeApiError(
            error,
            byStatus: const {400: 'Solo se puede asignar a un jugador de la campaña.'},
          ),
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

    return Scaffold(
      appBar: AppBar(title: const Text('Asignar personajes')),
      body: characters.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(describeApiError(error))),
        data: (list) {
          final pending = list.where((c) => c.isAwaitingAssignment).toList();
          return ListView(
            key: const Key('assign-characters-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Elige qué jugador lleva cada personaje. Quien lo llevaba en el otro servidor '
                'aparece solo como pista.',
                style: theme.textTheme.bodyMedium,
              ),
              if (players.isEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Aún no hay jugadores en la campaña: invítalos desde Miembros y vuelve aquí.',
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
                    label: const Text('Invitar jugadores'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (pending.isEmpty)
                Text(
                  'Todos los personajes tienen jugador.',
                  key: const Key('assign-done'),
                  style: theme.textTheme.titleMedium,
                ),
              for (final character in pending)
                StoneCard(
                  key: Key('assign-${character.id}'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(character.name, style: theme.textTheme.titleMedium),
                      Text(
                        'Antes lo llevaba ${character.previousOwnerName}',
                        style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                      ),
                      const SizedBox(height: 8),
                      Tooltip(
                        message: canWrite ? '' : needsConnectionMessage,
                        child: DropdownButtonFormField<String>(
                          style: controlTextStyle(context),
                          key: Key('assign-select-${character.id}'),
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Jugador'),
                          items: [
                            for (final m in players)
                              DropdownMenuItem(value: m.userId, child: Text(m.displayName)),
                            const DropdownMenuItem(value: _npc, child: Text('Dejar como PNJ')),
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
                  child: const Text('Ir a la campaña'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Persistent notice of the owner while imported characters wait for a player:
/// "N personajes sin asignar", which opens "Asignar personajes".
class UnassignedCharactersBanner extends ConsumerWidget {
  const UnassignedCharactersBanner({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(campaignDetailControllerProvider(campaignId)).value?.myRole;
    if (role != CampaignRole.owner) return const SizedBox.shrink();
    final count =
        ref
            .watch(campaignCharactersControllerProvider(campaignId))
            .value
            ?.where((c) => c.isAwaitingAssignment)
            .length ??
        0;
    if (count == 0) return const SizedBox.shrink();
    // Characters waiting for the DM to give them to a player.
    return ReservedGold(reason: GoldReason.pending, child: _banner(context, count));
  }

  Widget _banner(BuildContext context, int count) {
    final tokens = context.tokens;
    return Material(
      key: const Key('unassigned-characters-banner'),
      color: Color.alphaBlend(tokens.oldGold.withValues(alpha: 0.18), tokens.stone),
      child: InkWell(
        onTap: () => context.push(AppRoutes.assignCharacters(campaignId)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.person_search_outlined, size: 20, color: tokens.oldGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  count == 1 ? '1 personaje sin asignar' : '$count personajes sin asignar',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: tokens.bone),
                ),
              ),
              Text('Asignar', style: TextStyle(color: tokens.oldGoldText)),
              Icon(Icons.chevron_right, color: tokens.oldGoldText),
            ],
          ),
        ),
      ),
    );
  }
}
