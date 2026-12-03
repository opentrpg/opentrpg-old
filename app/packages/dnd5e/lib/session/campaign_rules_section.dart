import 'package:material_ui/material_ui.dart';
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

  Future<void> _setOptional(List<OptionalRule> rules) =>
      _save(() => _controller.setOptionalRules(rules));

  Future<void> _setHpModes(Set<HpMode> modes) => _save(() => _controller.setHitPointModes(modes));

  Future<void> _save(Future<void> Function() save) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l5e;
    setState(() => _saving = true);
    try {
      await save();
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
