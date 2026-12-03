import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/characters/models.dart';
import '../../../../core/motion/vignette.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/systems/game_system_ui.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../campaigns/domain/campaign_models.dart';
import '../../../characters/data/characters_controller.dart';
import '../../../characters/domain/character_permissions.dart';
import '../../../characters/ui/character_detail_tabs.dart';
import '../stash_card.dart';
import 'messages_inbox.dart';
import 'player_error_view.dart';
import 'player_open_shops_card.dart';
import 'player_subview.dart';

class PlayerCharacterSession extends ConsumerStatefulWidget {
  const PlayerCharacterSession({
    super.key,
    required this.campaign,
    required this.characterId,
    required this.subview,
  });

  final CampaignDetail campaign;
  final String characterId;
  final PlayerSubview subview;

  @override
  ConsumerState<PlayerCharacterSession> createState() => PlayerCharacterSessionState();
}

class PlayerCharacterSessionState extends ConsumerState<PlayerCharacterSession> {
  bool _forcing = false;

  void _force(CharacterDetail character) {
    if (_forcing) return;
    final target = ref
        .read(campaignSystemUiProvider(widget.campaign.id))
        .pendingActionRoute(character);
    if (target == null) return;
    _forcing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _forcing = false;
        return;
      }
      await context.push<void>(target);
      if (!mounted) return;
      try {
        await ref.read(characterControllerProvider(widget.characterId).notifier).reload();
      } catch (_) {
        _forcing = false;
        return;
      }
      if (mounted) setState(() => _forcing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(characterControllerProvider(widget.characterId));
    final system = ref.watch(campaignSystemUiProvider(widget.campaign.id));
    final loaded = detail.value;
    if (loaded != null && loaded.status == CharacterStatus.active) _force(loaded);
    return detail.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => PlayerErrorView(
        message: describeCharacterError(error),
        onRetry: () => ref.invalidate(characterControllerProvider(widget.characterId)),
      ),
      data: (character) => DarkVignette(
        key: const Key('player-vignette'),
        active: system.isDown(character),
        child: switch (widget.subview) {
          PlayerSubview.combat => system.combatView(
            context,
            character,
            canEdit: true,
            inSession: true,
          ),
          PlayerSubview.detail => _DetailSubview(
            system: system,
            campaign: widget.campaign,
            character: character,
          ),
        },
      ),
    );
  }
}

EdgeInsets _listPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(12, 4, 12, 32 + MediaQuery.paddingOf(context).bottom);

class _DetailSubview extends ConsumerWidget {
  const _DetailSubview({required this.system, required this.campaign, required this.character});

  final GameSystemUi system;
  final CampaignDetail campaign;
  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final auth = ref.watch(authControllerProvider);
    final permissions = CharacterPermissions(
      character: c,
      myUserId: auth is AuthSignedIn ? auth.user.id : '',
      myRole: campaign.myRole,
    );
    return Column(
      key: const Key('player-detail'),
      children: [
        Expanded(
          child: CharacterDetailTabs(
            character: c,
            permissions: permissions,
            session: ListView(
              key: const Key('player-session'),
              padding: _listPadding(context),
              children: [
                ...system.sessionCards(context, c),
                if (system.usesMoney) PlayerOpenShopsCard(campaignId: campaign.id),
                PartyStashCard(campaign: campaign, takerCharacterId: c.id),
                MessagesInbox(campaignId: campaign.id),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
