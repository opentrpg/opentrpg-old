import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/characters/models.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../campaigns/domain/campaign_models.dart';

class PlayerNoCharacter extends ConsumerWidget {
  const PlayerNoCharacter({super.key, required this.campaign, required this.drafts});

  final CampaignDetail campaign;
  final List<CharacterSummary> drafts;

  void _create(BuildContext context, WidgetRef ref) =>
      ref.read(campaignSystemUiProvider(campaign.id)).openCreationWizard(context, campaign.id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final gm = ref.watchGm(context, campaign.id);
    return ListView(
      key: const Key('player-no-character'),
      padding: const EdgeInsets.all(24),
      children: [
        AppIcon(AppIcons.hood, size: 56, color: context.tokens.boneMuted),
        const SizedBox(height: 12),
        Text(
          strings.sessionPlayerNoCharacter,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          drafts.isEmpty
              ? strings.sessionPlayerCreateHint(gm)
              : strings.sessionPlayerDraftsHint(gm),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Center(
          child: OfflineAware(
            builder: (context, canWrite) => FilledButton.icon(
              key: const Key('player-create-character'),
              onPressed: canWrite ? () => _create(context, ref) : null,
              icon: const AppIcon(AppIcons.hood, size: 20),
              label: Text(strings.sessionPlayerCreate),
            ),
          ),
        ),
        if (drafts.isNotEmpty) ...[
          SectionHeader(strings.sessionPlayerDrafts),
          for (final d in drafts)
            ListTile(
              key: Key('player-draft-${d.id}'),
              title: Text(d.name),
              subtitle: Text(d.status.label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.character(d.id)),
            ),
        ],
      ],
    );
  }
}
