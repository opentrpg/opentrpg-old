import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'combat/resources_section.dart' show resourcesOf;
import 'level_up/level_up_widgets.dart' show LevelUpNote;
import 'rest_roll_card.dart';
import 'rest_rolls_actions.dart';
import 'wizard_close_button.dart';

List<CharacterResource> pendingRollResources(CharacterDetail character) => [
  for (final r in resourcesOf(character))
    if (r.rollsPending && r.rollOnRest != null) r,
];

class RestRollsPage extends ConsumerStatefulWidget {
  const RestRollsPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<RestRollsPage> createState() => _RestRollsPageState();
}

class _RestRollsPageState extends ConsumerState<RestRollsPage> with RestRollsActions {
  @override
  void dispose() {
    disposeFields();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final character = ref.watch(characterControllerProvider(widget.characterId)).value;
    final pending = character == null
        ? const <CharacterResource>[]
        : pendingRollResources(character);
    final theme = Theme.of(context);

    return Scaffold(
      key: const Key('rest-rolls'),
      appBar: AppBar(
        leading: WizardCloseButton(characterId: widget.characterId),
        title: Text(l.restRollsTitle),
      ),
      body: character == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    children: [
                      SectionHeader(
                        l.restRollsHeading,
                        padding: LevelUpNote.headingPadding,
                        subtitle: LevelUpNote.of(l.restRollsSubtitle),
                      ),
                      if (pending.isEmpty) Text(l.restRollsNone, style: theme.textTheme.bodyMedium),
                      for (final r in pending)
                        RestRollCard(
                          resource: r,
                          controllerFor: (i) => field('${r.id}-$i'),
                          isInvalid: (i) =>
                              (texts['${r.id}-$i'] ?? '').trim().isNotEmpty &&
                              value(r.id, i, r.rollOnRest!.sides) == null,
                          onTyped: (i, text) => typed(r.id, i, text),
                          onRolled: (i, total) => rolled(r.id, i, total),
                        ),
                    ],
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        error!,
                        key: const Key('rest-rolls-error'),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OfflineAware(
                        builder: (context, canWrite) => FilledButton.icon(
                          key: const Key('rest-rolls-save'),
                          onPressed: canWrite && pending.isNotEmpty && complete(pending) && !busy
                              ? () => save(pending)
                              : null,
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.check),
                          label: Text(l.restRollsSave),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
