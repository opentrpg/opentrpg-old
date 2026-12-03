import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'characters/character_header.dart';
import 'characters/domain/class_theme.dart';
import 'characters/height_weight_roller.dart';
import 'characters/models.dart';
import 'characters/ui/character_tabs.dart';
import 'characters/ui/combat/combat_view.dart';
import 'characters/ui/combat/rest_section.dart';
import 'characters/ui/sheet_editor_form.dart';
import 'dnd5e_routes.dart';
import 'l10n/dnd5e_l10n.dart';
import 'session/level_up_card.dart';
import 'session/player_combat.dart';

mixin Dnd5eSheetUi on GameSystemUi {
  @override
  Widget combatView(
    BuildContext context,
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
    bool inSession = false,
    Widget? scrollingHeader,
  }) => inSession
      ? Dnd5ePlayerCombat(character: character)
      : CombatView(
          character: character,
          canEdit: canEdit,
          isDm: isDm,
          scrollingHeader: scrollingHeader,
        );

  @override
  List<SheetTab> detailTabs(CharacterDetail character, {required bool canEdit, bool isDm = false}) {
    final l = lookupDnd5eLocalizations(deviceLocale());
    return [
      SheetTab(
        id: 'summary',
        label: l.dnd5eTabSummary,
        builder: (_) => SummaryTab(character: character, canEdit: canEdit, isDm: isDm),
      ),
      SheetTab(
        id: 'skills',
        label: l.dnd5eTabSkills,
        builder: (_) => SkillsTab(character: character),
      ),
      SheetTab(
        id: 'traits',
        label: l.dnd5eTabTraits,
        builder: (_) => TraitsTab(character: character),
      ),
      SheetTab(
        id: 'spells',
        label: l.dnd5eTabSpells,
        builder: (_) => SpellsTab(character: character),
      ),
    ];
  }

  @override
  Widget? pendingActionsCard(BuildContext context, CharacterDetail character) =>
      character.pendingLevelUpTo == null ? null : LevelUpCard(character: character);

  @override
  String? pendingActionRoute(CharacterDetail character) {
    if (character.pendingLevelUpTo != null) return Dnd5eRoutes.levelUp(character.id);
    if (character.invalidChoices.isNotEmpty) return Dnd5eRoutes.invalidChoices(character.id);
    if (character.spellPreparationPending) return Dnd5eRoutes.prepareSpells(character.id);
    if (character.restRollsPending) return Dnd5eRoutes.restRolls(character.id);
    return null;
  }

  @override
  List<Widget> sessionCards(BuildContext context, CharacterDetail character) => [
    if (character.pendingLevelUpTo != null) LevelUpCard(character: character),
    RestSection(character: character, canEdit: true),
  ];

  @override
  bool isDown(CharacterDetail character) => character.hitPointsCurrent == 0;

  @override
  Widget characterAccent(CharacterDetail character, {required Widget child}) =>
      ClassAccent(classIndex: mainClassIndex(character), child: child);

  @override
  Widget? characterHeadline(CharacterDetail character, {bool compact = false}) {
    if (!compact) return Dnd5eCharacterHeadline(character: character);
    return character.classes.isEmpty ? null : Dnd5eCompactHeadline(character: character);
  }

  @override
  List<Widget> characterBadges(CharacterDetail character) => [
    if (character.missingContent.isNotEmpty) CatalogMissingBadge(character: character),
  ];

  @override
  List<Widget> characterActions(
    BuildContext context,
    CharacterDetail character, {
    required bool isDm,
  }) => [
    if (isDm &&
        character.ownerUserId == null &&
        character.pendingLevelUpTo == null &&
        character.totalLevel >= 1 &&
        character.totalLevel < 20)
      OfflineAware(
        builder: (context, canWrite) => FilledButton.icon(
          key: const Key('character-level-up'),
          onPressed: !canWrite ? null : () => context.push(Dnd5eRoutes.levelUp(character.id)),
          icon: const AppIcon(AppIcons.levelUp, size: 18),
          label: Text(context.l5e.dnd5eLevelUpAction(character.totalLevel + 1)),
        ),
      ),
  ];

  @override
  Widget? notesFacts(CharacterDetail character) => Dnd5eNotesFacts(character: character);

  @override
  Widget? sheetEditorSection(SheetEditorScope scope) => SheetEditorForm(character: scope.character);

  @override
  Widget? heightWeightRoller(HeightWeightScope scope) => Dnd5eHeightWeightRoller(scope: scope);
}
