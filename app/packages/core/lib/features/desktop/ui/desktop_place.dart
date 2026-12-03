import '../../campaigns/ui/general/campaign_section_page.dart';

enum DesktopPlace {
  campaigns,
  compendium,
  dice,
  library,
  profile,
  role,
  table,
  characters,
  lore,
  maps,
  sessions,
  journal,
  members,
  shops,
  documents,
  content,
  settings,
  none,
}

DesktopPlace placeOfSection(CampaignSection section) => switch (section) {
  CampaignSection.characters => DesktopPlace.characters,
  CampaignSection.lore => DesktopPlace.lore,
  CampaignSection.maps => DesktopPlace.maps,
  CampaignSection.sessions => DesktopPlace.sessions,
  CampaignSection.journal => DesktopPlace.journal,
  CampaignSection.members => DesktopPlace.members,
  CampaignSection.shops => DesktopPlace.shops,
  CampaignSection.library => DesktopPlace.documents,
  CampaignSection.content => DesktopPlace.content,
  CampaignSection.settings => DesktopPlace.settings,
};
