import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/core_l10n.dart';
import 'campaign_content_packs_section.dart';

class CampaignContentSetupPage extends StatelessWidget {
  const CampaignContentSetupPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.contentSetupTitle)),
      body: ListView(
        key: const Key('campaign-content-setup'),
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.contentSetupIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          CampaignContentPacksSection(campaignId: campaignId, editable: true),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const Key('campaign-content-setup-continue'),
              onPressed: () => context.pushReplacement(AppRoutes.campaign(campaignId)),
              icon: const Icon(Icons.arrow_forward),
              label: Text(l.contentSetupContinue),
            ),
          ),
        ],
      ),
    );
  }
}
