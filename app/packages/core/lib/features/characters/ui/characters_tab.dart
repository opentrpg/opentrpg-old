import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/characters_controller.dart';
import '../../../core/systems/system_registry.dart';
import 'character_card.dart';
import 'new_character_dialog.dart';

export 'character_card.dart';

class CharactersTab extends ConsumerWidget {
  const CharactersTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  void _openWizard(BuildContext context, WidgetRef ref) =>
      ref.read(campaignSystemUiProvider(campaign.id)).openCreationWizard(context, campaign.id);

  Future<void> _createQuick(BuildContext context, WidgetRef ref, String myUserId) async {
    final data = await showDialog<NewCharacterData>(
      context: context,
      builder: (_) => NewCharacterDialog(
        members: campaign.members,
        myUserId: myUserId,
        canChooseOwner: campaign.myRole.isAtLeastDm,
      ),
    );
    if (data == null || !context.mounted) return;
    await runAction(
      context,
      () async {
        await ref
            .read(campaignCharactersControllerProvider(campaign.id).notifier)
            .create(data.name, owner: data.owner);
      },
      success: context.l10n.charactersTabCreated,
      describe: describeCharacterError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final characters = ref.watch(campaignCharactersControllerProvider(campaign.id));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (campaign.myRole.isAtLeastDm) ...[
            _QuickCreateMenu(onSelected: () => _createQuick(context, ref, myUserId)),
            const SizedBox(width: 12),
          ],
          OfflineAwareFab(
            fabKey: const Key('characters-new'),
            onPressed: () => _openWizard(context, ref),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(context.l10n.charactersTabNew),
          ),
        ],
      ),
      body: characters.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCharacterError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () =>
                      ref.invalidate(campaignCharactersControllerProvider(campaign.id)),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.charactersTabRetry),
                ),
              ],
            ),
          ),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () =>
              ref.read(campaignCharactersControllerProvider(campaign.id).notifier).reload(),
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 64),
                    EmptyState(
                      key: const Key('characters-empty'),
                      icon: AppIcons.hood,
                      title: context.l10n.charactersTabEmptyTitle,
                      message: context.l10n.charactersTabEmptyMessage,
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 96),
                  children: [
                    for (final c in list)
                      CharacterCard(
                        character: c,
                        canOpen: campaign.myRole.isAtLeastDm || c.ownerUserId == myUserId,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _QuickCreateMenu extends ConsumerWidget {
  const _QuickCreateMenu({required this.onSelected});

  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canWrite = ref.watch(canWriteProvider);
    return PopupMenuButton<String>(
      key: const Key('characters-more'),
      enabled: canWrite,
      tooltip: canWrite ? context.l10n.charactersTabMore : needsConnectionMessage,
      onSelected: (_) => onSelected(),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          key: const Key('characters-quick'),
          value: 'quick',
          child: Text(context.l10n.charactersTabQuick),
        ),
      ],
    );
  }
}
