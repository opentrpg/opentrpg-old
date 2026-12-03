import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/textures.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../items/data/items_controllers.dart';
import '../../../systems/data/systems_repository.dart';
import '../../../systems/domain/game_system.dart';
import '../../data/campaigns_controller.dart';
import '../../domain/campaign_models.dart';
import 'campaign_section_page.dart';

class CampaignGeneralPage extends ConsumerWidget {
  const CampaignGeneralPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId)).value;
    if (campaign == null) return const Center(child: CircularProgressIndicator());
    final usesMoney = ref.watch(campaignSystemUiProvider(campaignId)).usesMoney;
    final shopOpen =
        usesMoney &&
        !campaign.myRole.isAtLeastDm &&
        (ref.watch(shopsControllerProvider(campaignId)).value ?? const []).any((s) => s.isOpen);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 5);
        return ListView(
          key: const Key('campaign-general'),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _Intro(campaign: campaign),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              crossAxisCount: columns,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.25,
              children: [
                for (final section in CampaignSection.values)
                  if (section != CampaignSection.characters &&
                      (section != CampaignSection.shops || usesMoney))
                    _SectionCard(
                      section: section,
                      dot: section == CampaignSection.shops && shopOpen,
                      onTap: () => context.push(AppRoutes.campaignSection(campaign.id, section)),
                    ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Intro extends ConsumerWidget {
  const _Intro({required this.campaign});

  final CampaignDetail campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final description = campaign.description.trim();
    final systemName = gameSystemName(
      ref.watch(systemsProvider).value,
      campaign.systemId,
      fallback: ref.watch(hostGameSystemsProvider),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.campaignGeneralMeta(
              campaign.ownerDisplayName,
              campaign.myRole.labelIn(l10n, ref.watchGm(context, campaign.id)),
            ),
            key: const Key('general-meta'),
            style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.boneMuted),
          ),
          Text(
            l10n.campaignGeneralSystem(systemName),
            key: const Key('campaign-system'),
            style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.boneMuted),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(description, maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          SectionHeader(
            l10n.campaignGeneralSections,
            padding: const EdgeInsets.only(top: 12, bottom: 4),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.dot, required this.onTap});

  final CampaignSection section;
  final bool dot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return RuneCard(
      key: Key('general-${section.path}'),
      margin: const EdgeInsets.all(4),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ReservedGold(
            reason: GoldReason.pending,
            child: Badge(
              key: Key('general-${section.path}-dot'),
              isLabelVisible: dot,
              child: AppIcon(section.icon, size: 40, color: tokens.boneMuted),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.labelIn(context.l10n),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
