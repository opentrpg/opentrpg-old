import '../../../l10n/core_l10n.dart';
import 'campaign_models.dart';

extension CampaignRoleLabel on CampaignRole {
  String labelIn(CoreLocalizations l10n, String gm) => switch (this) {
    CampaignRole.owner => l10n.campaignRoleOwner,
    CampaignRole.dm => l10n.campaignRoleDm(gm),
    CampaignRole.player => l10n.campaignRolePlayer,
  };
}
