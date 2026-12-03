import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/characters/models.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/systems/system_ui_types.dart' show characterOptionLabel;
import '../../../../core/theme/components.dart';
import '../../../../core/theme/typography.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../campaigns/data/campaigns_controller.dart';
import '../../../characters/data/characters_controller.dart';
import '../../../characters/data/last_character_controller.dart';
import 'player_character_session.dart';
import 'player_error_view.dart';
import 'player_no_character.dart';
import 'player_subview.dart';
import 'todo_tray.dart';

export 'player_subview.dart';

const _iconsOnlyBelow = 320.0;

class PlayerSessionPage extends ConsumerStatefulWidget {
  const PlayerSessionPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<PlayerSessionPage> createState() => _PlayerSessionPageState();
}

class _PlayerSessionPageState extends ConsumerState<PlayerSessionPage> {
  PlayerSubview _subview = PlayerSubview.combat;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final campaign = ref.watch(campaignDetailControllerProvider(widget.campaignId)).value;
    if (campaign == null) return const Center(child: CircularProgressIndicator());
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final characters = ref.watch(campaignCharactersControllerProvider(widget.campaignId));
    final lastId = ref.watch(lastCharacterProvider(widget.campaignId));

    return characters.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => PlayerErrorView(
        message: describeCharacterError(error),
        onRetry: () => ref.invalidate(campaignCharactersControllerProvider(widget.campaignId)),
      ),
      data: (list) {
        final mine = [
          for (final c in list)
            if (c.ownerUserId != null && c.ownerUserId == myUserId) c,
        ];
        final active = [
          for (final c in mine)
            if (c.status == CharacterStatus.active) c,
        ];
        if (active.isEmpty) {
          return PlayerNoCharacter(campaign: campaign, drafts: mine);
        }
        final selected = active.firstWhere((c) => c.id == lastId, orElse: () => active.first);
        final theme = Theme.of(context);
        final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    Expanded(
                      child: active.length > 1
                          ? DropdownButtonFormField<String>(
                              style: controlTextStyle(context),
                              key: const Key('player-character-select'),
                              initialValue: selected.id,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: strings.sessionPlayerCharacter,
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                for (final c in active)
                                  DropdownMenuItem(
                                    value: c.id,
                                    child: Text(
                                      characterOptionLabel(c.name, system.characterClassLevel(c)),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (id) {
                                if (id == null) return;
                                ref
                                    .read(lastCharacterProvider(widget.campaignId).notifier)
                                    .select(id);
                              },
                            )
                          : Text(
                              selected.name,
                              style: AppTypography.name(theme.textTheme.titleMedium),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                    const SizedBox(width: 8),
                    SegmentedButton<PlayerSubview>(
                      key: const Key('player-subview'),
                      showSelectedIcon: false,
                      style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      segments: [
                        for (final v in PlayerSubview.values)
                          if (constraints.maxWidth < _iconsOnlyBelow)
                            ButtonSegment(
                              value: v,
                              tooltip: v.label(strings),
                              icon: Icon(v.icon, key: Key('player-subview-${v.name}')),
                            )
                          else
                            ButtonSegment(
                              value: v,
                              label: Text(v.label(strings), key: Key('player-subview-${v.name}')),
                            ),
                      ],
                      selected: {_subview},
                      onSelectionChanged: (s) => setState(() => _subview = s.first),
                    ),
                  ],
                ),
              ),
            ),
            TodoTray(campaignId: widget.campaignId),
            Expanded(
              child: PlayerCharacterSession(
                key: ValueKey(selected.id),
                campaign: campaign,
                characterId: selected.id,
                subview: _subview,
              ),
            ),
          ],
        );
      },
    );
  }
}
