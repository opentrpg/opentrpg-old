import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/campaigns/ui/rules/optional_rules_list.dart';

import '../l10n/dnd5e_l10n.dart';
import '../characters/models.dart' show HpMode;
import 'campaign_rules.dart';
import 'hit_point_modes_section.dart';

class CampaignRulesSection extends ConsumerStatefulWidget {
  const CampaignRulesSection({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<CampaignRulesSection> createState() => _CampaignRulesSectionState();
}

class _CampaignRulesSectionState extends ConsumerState<CampaignRulesSection> {
  bool _saving = false;

  CampaignRulesController get _controller =>
      ref.read(campaignRulesControllerProvider(widget.campaignId).notifier);

  Future<void> _set(bool enabled) {
    final l = context.l5e;
    return _save(
      () => _controller.setStarterFeats(enabled),
      enabled ? l.campaignRulesStarterFeatsOn : l.campaignRulesStarterFeatsOff,
    );
  }

  Future<void> _setOptional(List<OptionalRule> rules) =>
      _save(() => _controller.setOptionalRules(rules), null);

  Future<void> _setHpModes(Set<HpMode> modes) =>
      _save(() => _controller.setHitPointModes(modes), null);

  Future<void> _save(Future<void> Function() save, String? done) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l5e;
    setState(() => _saving = true);
    try {
      await save();
      if (done != null) showAppMessageWith(messenger, done);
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
    if (rules == null || rules.isEmpty) return const SizedBox.shrink();
    return OfflineAware(
      builder: (context, canWrite) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rules.starterFeatsAvailable)
            SwitchListTile(
              key: const Key('campaign-rules-starter-feats'),
              value: rules.starterFeatsEnabled,
              onChanged: canWrite && !_saving ? _set : null,
              title: Text(context.l5e.campaignRulesStarterFeats),
              subtitle: Text(context.l5e.campaignRulesStarterFeatsHint),
            ),
          OptionalRulesList(
            rules: rules.optionalRules,
            enabled: canWrite && !_saving,
            onChanged: _setOptional,
          ),
          if (rules.hitPointModes.isNotEmpty)
            HitPointModesSection(
              modes: rules.hitPointModes,
              enabled: canWrite && !_saving,
              onChanged: _setHpModes,
            ),
        ],
      ),
    );
  }
}
