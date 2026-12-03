import '../../../../l10n/core_l10n.dart';
import '../../../../l10n/device_locale.dart';
import 'campaign_section_page.dart';

extension CampaignSectionLabel on CampaignSection {
  String get label => labelIn(lookupCoreLocalizations(deviceLocale()));

  String labelIn(CoreLocalizations l10n) => switch (this) {
    CampaignSection.characters => l10n.campaignSectionCharacters,
    CampaignSection.lore => l10n.campaignSectionLore,
    CampaignSection.maps => l10n.campaignSectionMaps,
    CampaignSection.sessions => l10n.campaignSectionSessions,
    CampaignSection.journal => l10n.campaignSectionJournal,
    CampaignSection.members => l10n.campaignSectionMembers,
    CampaignSection.shops => l10n.campaignSectionShops,
    CampaignSection.library => l10n.campaignSectionLibrary,
    CampaignSection.content => l10n.campaignSectionContent,
    CampaignSection.settings => l10n.campaignSectionSettings,
  };
}
