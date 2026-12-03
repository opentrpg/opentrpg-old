import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/adaptive_scaffold.dart';
import '../../../l10n/core_l10n.dart';
import '../../characters/ui/character_page.dart';
import '../../characters/ui/characters_tab.dart';
import '../data/campaigns_controller.dart';

class CampaignCharactersPage extends ConsumerWidget {
  const CampaignCharactersPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId)).value;
    if (campaign == null) return const Center(child: CircularProgressIndicator());
    return KeyedSubtree(
      key: const Key('campaign-characters'),
      child: ListDetailLayout(
        list: CharactersTab(campaign: campaign),
        placeholder: context.l10n.campaignCharactersPlaceholder,
        detailBuilder: (context, id) => CharacterPage(characterId: id),
      ),
    );
  }
}
