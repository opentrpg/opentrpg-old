import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import 'campaign_models.dart';

extension CampaignRoleLabel on CampaignRole {
  String get label => labelIn(lookupCoreLocalizations(deviceLocale()));

  String labelIn(CoreLocalizations l10n) => switch (this) {
    CampaignRole.owner => l10n.campaignRoleOwner,
    CampaignRole.dm => l10n.campaignRoleDm,
    CampaignRole.player => l10n.campaignRolePlayer,
  };
}
