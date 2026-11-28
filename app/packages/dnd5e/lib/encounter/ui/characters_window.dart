import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../characters/domain/class_theme.dart';
import '../../characters/models.dart' show classesLabel;
import '../../session/party_controller.dart';
import '../../session/party_models.dart';
import '../../session/ui/dm/party_roster.dart' show HpBar;

/// "Personajes" of the wheel of the table: the characters of the campaign,
/// the players' first and then the NPCs, with their class, level and hit
/// points. A click opens the sheet in a new tab; the "+" adds one who is not
/// fighting to the fight.
class CampaignCharactersList extends ConsumerWidget {
  const CampaignCharactersList({
    super.key,
    required this.campaignId,
    required this.inFight,
    required this.onAddToFight,
  });

  final String campaignId;

  /// The characters already fighting (no "+").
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
          child: const Text('No se pudo cargar. Reintentar'),
        ),
      ),
      data: (members) {
        if (members.isEmpty) {
          return const EmptyState(
            title: 'Sin personajes',
            icon: AppIcons.users,
            message: 'La campaña no tiene personajes activos.',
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
              _Heading('Jugadores', players.length),
              for (final m in players) _row(m),
            ],
            if (npcs.isNotEmpty) ...[_Heading('PNJ', npcs.length), for (final m in npcs) _row(m)],
          ],
        );
      },
    );
  }

  Widget _row(PartyMember m) =>
      _CharacterRow(member: m, fighting: inFight.contains(m.id), onAdd: () => onAddToFight(m));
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
        '$title · $count',
        style: theme.textTheme.labelLarge?.copyWith(color: context.tokens.boneMuted),
      ),
    );
  }
}

class _CharacterRow extends StatelessWidget {
  const _CharacterRow({required this.member, required this.fighting, required this.onAdd});

  final PartyMember member;
  final bool fighting;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final classIndex = mainClassIndexOf(m.classes);
    final accent = classAccentOf(context, classIndex);
    final classes = m.classes.isEmpty ? 'Sin clase' : classesLabel(m.classes);
    final who = m.ownerUserId == null ? 'PNJ' : (m.ownerDisplayName ?? 'Jugador');
    return InkWell(
      key: Key('characters-window-${m.id}'),
      onTap: () => openLocation(context, AppRoutes.character(m.id), newTab: true),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            _Portrait(member: m, accent: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${m.hitPointsCurrent}/${m.hitPointsMax}',
                        style: theme.textTheme.labelLarge
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: HpBar.isLow(m) ? tokens.bloodText : null),
                      ),
                    ],
                  ),
                  Text(
                    '$who · $classes · Nivel ${m.level}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: accent),
                  ),
                  const SizedBox(height: 4),
                  HpBar(member: m),
                ],
              ),
            ),
            SizedBox(
              width: 44,
              child: fighting
                  ? Tooltip(
                      message: 'Ya está en el combate',
                      child: AppIcon(
                        AppIcons.sword,
                        key: Key('characters-window-fighting-${m.id}'),
                        size: 18,
                        color: tokens.boneMuted,
                      ),
                    )
                  : OfflineAware(
                      builder: (context, canWrite) => IconButton(
                        key: Key('characters-window-add-${m.id}'),
                        tooltip: 'Sumar al combate',
                        onPressed: canWrite ? onAdd : null,
                        icon: const Icon(Icons.add),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.member, required this.accent});

  final PartyMember member;
  final Color accent;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final url = member.portraitUrl;
    final initials = member.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
      child: ClipOval(
        child: url == null
            ? ColoredBox(
                color: tokens.stoneRaised,
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: tokens.bone,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              )
            : AuthenticatedImage(url: url, width: size - 4, height: size - 4, compact: true),
      ),
    );
  }
}
