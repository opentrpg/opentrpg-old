import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../l10n/dnd5e_l10n.dart';
import 'campaign_rules.dart';

class CampaignRulesSection extends ConsumerStatefulWidget {
  const CampaignRulesSection({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<CampaignRulesSection> createState() => _CampaignRulesSectionState();
}

class _CampaignRulesSectionState extends ConsumerState<CampaignRulesSection> {
  bool _saving = false;

  Future<void> _set(bool enabled) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l5e;
    setState(() => _saving = true);
    try {
      await ref
          .read(campaignRulesControllerProvider(widget.campaignId).notifier)
          .setStarterFeats(enabled);
      showAppMessageWith(
        messenger,
        enabled ? l.campaignRulesStarterFeatsOn : l.campaignRulesStarterFeatsOff,
      );
    } catch (error) {
      showAppMessageWith(
        messenger,
        describeApiError(error, byStatus: {403: l.campaignRulesForbidden}),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(campaignRulesControllerProvider(widget.campaignId)).value;
    if (rules == null || !rules.starterFeatsAvailable) return const SizedBox.shrink();
    return OfflineAware(
      builder: (context, canWrite) => SwitchListTile(
        key: const Key('campaign-rules-starter-feats'),
        value: rules.starterFeatsEnabled,
        onChanged: canWrite && !_saving ? _set : null,
        title: Text(context.l5e.campaignRulesStarterFeats),
        subtitle: Text(context.l5e.campaignRulesStarterFeatsHint),
      ),
    );
  }
}
