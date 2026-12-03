import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../characters/data/level_up/level_up_draft.dart';
import '../characters/models.dart';
import '../dnd5e_routes.dart';
import '../l10n/dnd5e_l10n.dart';

abstract final class Dnd5ePendingKinds {
  static const levelUp = 'level-up';
  static const invalidChoices = 'invalid-choices';
  static const prepareSpells = 'prepare-spells';
  static const restRolls = 'rest-rolls';
}

List<PendingItem> dnd5ePendingItems(Ref ref, CharacterDetail c) {
  final l = lookupDnd5eLocalizations(deviceLocale());
  PendingItem item(String kind, AppIcons icon, String title, String route) => PendingItem(
    key: '$kind:${c.id}',
    kind: kind,
    icon: icon,
    title: title,
    characterId: c.id,
    characterName: c.name,
    route: route,
  );
  final level = c.pendingLevelUpTo;
  final draft = level == null ? null : ref.watch(levelUpDraftProvider(c.id));
  final progress = draft != null && draft.targetLevel == level && draft.stepCount > 0
      ? draft
      : null;
  return [
    if (level != null)
      PendingItem(
        key: '${Dnd5ePendingKinds.levelUp}:${c.id}:$level',
        kind: Dnd5ePendingKinds.levelUp,
        icon: AppIcons.levelUp,
        title: l.todoLevelUp(level),
        characterId: c.id,
        characterName: c.name,
        step: progress?.stepNumber,
        steps: progress?.stepCount,
        route: Dnd5eRoutes.levelUp(c.id),
      ),
    if (c.invalidChoices.any((i) => !i.isContentNotice))
      item(
        Dnd5ePendingKinds.invalidChoices,
        AppIcons.rune,
        l.invalidChoicesTitle,
        Dnd5eRoutes.invalidChoices(c.id),
      ),
    if (c.spellPreparationPending)
      item(
        Dnd5ePendingKinds.prepareSpells,
        AppIcons.spellbook,
        l.prepareSpellsTitle,
        Dnd5eRoutes.prepareSpells(c.id),
      ),
    if (c.restRollsPending)
      item(
        Dnd5ePendingKinds.restRolls,
        AppIcons.dice,
        l.restRollsTitle,
        Dnd5eRoutes.restRolls(c.id),
      ),
  ];
}
