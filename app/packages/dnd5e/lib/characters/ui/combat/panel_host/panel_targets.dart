import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import '../resources_data.dart';
import 'lay_on_hands_target_sheet.dart';
import 'panel_support.dart';

CharacterResource? panelResourceOf(CharacterDetail character, String key) =>
    resourcesOf(character).where((r) => r.isAuto && r.key == key).firstOrNull;

Future<void> Function(BuildContext context)? restorePanelResource(
  WidgetRef ref,
  CharacterDetail character,
  String key, {
  required bool canEdit,
  required bool isDm,
}) {
  final resource = panelResourceOf(character, key);
  if (!canEdit || resource == null || !canRestoreResource(resource, isDm: isDm)) return null;
  return (context) => restoreClassResource(context, ref, character, resource);
}

Future<String?> pickPanelTarget(BuildContext context, CharacterDetail character, String title) {
  final l = context.l5e;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => LayOnHandsTargetSheet(
      campaignId: character.campaignId,
      ownId: character.id,
      title: l.panelTargetTitle(title),
      freeLabel: l.panelTargetFree,
      confirmLabel: l.panelTargetConfirm,
      names: [for (final c in character.companions) c.name],
    ),
  );
}
