import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../l10n/core_l10n.dart';
import '../../activity/activity_scope.dart';
import '../data/characters_controller.dart';
import 'character_page_body.dart';

export 'dice_widgets.dart';

class CharacterPage extends ConsumerWidget {
  const CharacterPage({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(characterControllerProvider(characterId));
    return detail.when(
      skipLoadingOnReload: true,
      loading: () => Scaffold(
        appBar: AppBar(title: Text(context.l10n.characterPageTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.characterPageTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCharacterError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(characterControllerProvider(characterId)),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.characterPageRetry),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (character) => ActivityScope(
        campaignId: character.campaignId,
        characterId: character.id,
        child: CharacterPageBody(character: character),
      ),
    );
  }
}
