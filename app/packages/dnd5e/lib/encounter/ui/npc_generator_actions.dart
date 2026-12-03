import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../catalog/data/models.dart' show RaceSummary;
import '../../characters/dnd5e_characters_repository.dart';
import '../../characters/models.dart' show SheetPatch;
import '../../l10n/dnd5e_l10n.dart';
import '../../session/party_controller.dart';
import '../domain/npc_names.dart';
import '../encounter_controller.dart';

mixin NpcGeneratorActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get campaignId;
  NpcNameGenerator get names;

  final nameField = TextEditingController();
  String? raceIndex;
  bool raceLocked = false;
  bool saving = false;

  @override
  void dispose() {
    nameField.dispose();
    super.dispose();
  }

  void generate(List<RaceSummary> races) {
    final keep = raceLocked && races.any((r) => r.index == raceIndex);
    final race = keep ? raceIndex : names.pickOf(races)?.index;
    if (race == null) return;
    setState(() {
      raceIndex = race;
      nameField.text = names.name(race);
    });
  }

  Future<void> save(List<RaceSummary> races, {bool join = false}) async {
    final name = nameField.text.trim();
    final race = raceIndex;
    if (name.isEmpty || race == null || saving) return;
    final l = context.l5e;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => saving = true);
    try {
      final created = await ref
          .read(charactersRepositoryProvider)
          .create(campaignId, name: name, owner: (userId: null));
      try {
        await ref
            .read(dnd5eCharactersRepositoryProvider)
            .patchSheet(created.id, SheetPatch(raceIndex: race));
        await ref.read(charactersRepositoryProvider).activate(created.id);
        if (join) {
          await ref.read(encounterControllerProvider(campaignId).notifier).addCharacter(created.id);
        }
      } finally {
        ref
          ..invalidate(partyControllerProvider(campaignId))
          ..invalidate(campaignCharactersControllerProvider(campaignId))
          ..invalidate(characterControllerProvider);
      }
      showAppMessageWith(
        messenger,
        join ? l.npcGeneratorSavedJoined(name) : l.npcGeneratorSaved(name),
        key: const Key('npc-generator-saved'),
        persist: false,
        action: SnackBarAction(
          label: l.npcGeneratorOpenSheet,
          onPressed: () {
            if (mounted) {
              openLocation(context, AppRoutes.character(created.id), newTab: true);
            }
          },
        ),
      );
      if (!mounted) return;
      setState(() => saving = false);
      generate(races);
    } catch (error) {
      showAppMessageWith(messenger, describeCharacterError(error));
      if (mounted) setState(() => saving = false);
    }
  }
}
