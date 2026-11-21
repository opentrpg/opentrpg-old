import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/adaptive_scaffold.dart';
import '../../characters/ui/character_page.dart';
import '../../characters/ui/characters_tab.dart';
import '../data/campaigns_controller.dart';

/// "Personajes" view of a campaign: the character list of the campaign as its
/// own branch of the campaign bar (the shell draws the app bar). From 1200 dp,
/// with the sheet of the chosen character beside it ([ListDetailLayout]).
class CampaignCharactersPage extends ConsumerWidget {
  const CampaignCharactersPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId)).value;
    if (campaign == null) return const Center(child: CircularProgressIndicator());
    // From 1200 dp the sheet opens beside the list.
    return KeyedSubtree(
      key: const Key('campaign-characters'),
      child: ListDetailLayout(
        list: CharactersTab(campaign: campaign),
        placeholder: 'Elige un personaje para ver su hoja.',
        detailBuilder: (context, id) => CharacterPage(characterId: id),
      ),
    );
  }
}
