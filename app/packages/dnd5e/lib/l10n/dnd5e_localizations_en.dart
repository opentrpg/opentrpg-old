// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dnd5e_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class Dnd5eLocalizationsEn extends Dnd5eLocalizations {
  Dnd5eLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get combatItemsTitle => 'Combat items';

  @override
  String get combatItemsLoadError => 'Could not load the inventory. Retry';

  @override
  String get combatItemsEmpty => 'No combat items.';

  @override
  String combatItemsUsed(String name) {
    return 'Used: $name.';
  }

  @override
  String get combatItemsEquipped => 'Equipped';

  @override
  String combatItemsCharges(int charges, int max) {
    return 'Charges $charges/$max';
  }

  @override
  String combatItemsQuantity(int quantity) {
    return 'Quantity $quantity';
  }

  @override
  String get combatItemsUse => 'Use';

  @override
  String get partyRosterEmpty =>
      'There are no active characters in the campaign.';

  @override
  String get partyMemberNoClass => 'No class';

  @override
  String partyMemberHp(int current, int max) {
    return 'HP $current / $max';
  }

  @override
  String partyMemberHpWithTemp(int current, int max, int temp) {
    return 'HP $current / $max (+$temp temp.)';
  }

  @override
  String partyMemberConcentration(String spell) {
    return 'Concentration: $spell';
  }

  @override
  String get partyMemberInspiration => 'Inspiration';

  @override
  String partyMemberClassLevel(String classes, int level) {
    return '$classes · Level $level';
  }

  @override
  String partyMemberStats(int armorClass, String initiative, int perception) {
    return 'AC $armorClass · Init. $initiative · Perc. $perception';
  }

  @override
  String partyMemberDeathSaves(int successes, int failures) {
    return 'Death saves: $successes successes · $failures failures';
  }

  @override
  String partyMemberLevelUpTooltip(int level) {
    return 'Level granted: goes up to level $level';
  }

  @override
  String partyMemberLevelUp(int level) {
    return 'Level $level';
  }

  @override
  String get partyMemberPreparingTooltip => 'Preparing spells';

  @override
  String get partyMemberPreparing => 'Prepares';

  @override
  String partyMemberRestTooltip(String rest) {
    return 'Asks for a $rest';
  }

  @override
  String get partyMemberShortRest => 'Short rest';

  @override
  String get partyMemberLongRest => 'Long rest';

  @override
  String partyMemberExhaustion(int level) {
    return 'Exhaustion $level';
  }

  @override
  String get hpBarLabel => 'HP bar';

  @override
  String hpBarValue(int current, int max) {
    return '$current of $max';
  }

  @override
  String dmSheetDamaged(String name, int amount) {
    return '$name takes $amount damage.';
  }

  @override
  String dmSheetHealed(String name, int amount) {
    return '$name regains $amount HP.';
  }

  @override
  String dmSheetTemporarySet(String name, int amount) {
    return 'Temporary HP of $name: $amount.';
  }

  @override
  String dmSheetMaxTitle(String name) {
    return 'Maximum HP of $name';
  }

  @override
  String get dmSheetMaxLabel => 'Maximum HP (0 = back to the calculation)';

  @override
  String get dmSheetSave => 'Save';

  @override
  String get dmSheetMaxReset => 'Maximum HP calculated again.';

  @override
  String get dmSheetMaxUpdated => 'Maximum HP updated.';

  @override
  String dmSheetConditionAdded(String name) {
    return 'Condition added: $name.';
  }

  @override
  String dmSheetConditionRemoved(String name) {
    return 'Condition removed: $name.';
  }

  @override
  String dmSheetNowNpc(String name) {
    return '$name is now an NPC.';
  }

  @override
  String dmSheetNowOwnedBy(String name, String player) {
    return '$name now belongs to $player.';
  }

  @override
  String get dmSheetGone => 'This character is no longer in the party.';

  @override
  String get dmSheetNpc => 'NPC';

  @override
  String dmSheetPlayer(String name) {
    return 'Player: $name';
  }

  @override
  String get dmSheetUnknownPlayer => 'Unknown';

  @override
  String get dmSheetChangePlayer => 'Change player';

  @override
  String dmSheetTemporarySuffix(int temp) {
    return ' · $temp temporary';
  }

  @override
  String get dmSheetMaxButton => 'Max HP';

  @override
  String get dmSheetAmount => 'Amount';

  @override
  String get dmSheetDamage => 'Damage';

  @override
  String get dmSheetHeal => 'Heal';

  @override
  String get dmSheetSetTemporary => 'Set temporary';

  @override
  String get dmSheetConditions => 'Conditions';

  @override
  String get dmSheetRemove => 'Remove';

  @override
  String get dmSheetNoConditions => 'No conditions.';

  @override
  String get dmSheetAdd => 'Add';

  @override
  String get dmSheetOpenFull => 'View full sheet';

  @override
  String get campaignRulesStarterFeatsOn => 'Starter feats enabled.';

  @override
  String get campaignRulesStarterFeatsOff => 'Starter feats disabled.';

  @override
  String get campaignRulesForbidden =>
      'Only the owner or a DM can change the campaign rules.';

  @override
  String get campaignRulesStarterFeats => 'Starter feats';

  @override
  String get campaignRulesStarterFeatsHint =>
      'When a character is created, offers to choose a starter feat from the active packs (optional, level 1 only).';

  @override
  String levelUpCardTitle(String level) {
    return 'You can go up to level $level!';
  }

  @override
  String get levelUpCardGranted => 'The DM has granted you a level.';

  @override
  String get levelUpCardOpen => 'Level up';

  @override
  String get partyWhoAll => 'the whole party';

  @override
  String partyWhoCount(int count) {
    return '$count characters';
  }

  @override
  String partyRestTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'Short rest',
      'other': 'Long rest',
    });
    return '$_temp0';
  }

  @override
  String partyRestConfirm(String kind, String who) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'short rest',
      'other': 'long rest',
    });
    return 'Declare a $_temp0 for $who?';
  }

  @override
  String get partyRestConfirmButton => 'Rest';

  @override
  String partyRestApplied(String kind, String who) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'Short rest',
      'other': 'Long rest',
    });
    return '$_temp0 applied to $who.';
  }

  @override
  String get partyGrantLevelTitle => 'Grant level';

  @override
  String partyGrantLevelConfirm(String who) {
    return 'Grant the next level to $who? Each player will choose it from their session; anyone who already has a pending level does not get another.';
  }

  @override
  String get partyGrantLevelConfirmButton => 'Grant';

  @override
  String partyGrantLevelDone(String who) {
    return 'Level granted to $who.';
  }

  @override
  String get partyMessageSent => 'Message sent.';

  @override
  String get partyMessagesSent => 'Messages sent.';

  @override
  String get partyTitle => 'Party';

  @override
  String get partyRetry => 'Retry';

  @override
  String get partyActionsTitle => 'Party actions';

  @override
  String get partyActionShortRest => 'Short rest';

  @override
  String get partyActionLongRest => 'Long rest';

  @override
  String get partyActionGrantLevel => 'Grant level';

  @override
  String get partyActionMessage => 'Secret message';

  @override
  String get partyActionCombat => 'Combat';

  @override
  String get partyActionDice => 'Dice';

  @override
  String partyClearSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected · Clear selection',
      one: '1 selected · Clear selection',
    );
    return '$_temp0';
  }

  @override
  String get encounterNoMapsTitle => 'This campaign has no maps';

  @override
  String get encounterNoMapsMessage =>
      'The combat runs on the map table, with the map in the middle and the initiative beside it. Upload a map in Maps to bring it to the table.';

  @override
  String get encounterTitle => 'Combat';

  @override
  String encounterRollMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The initiatives of $count players are missing: write their rolls on their rows.',
      one: 'The initiative of one player is missing: write the roll on their row.',
      zero: 'Everyone has an initiative.',
    );
    return '$_temp0';
  }

  @override
  String encounterRolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Initiative rolled for $count.',
      one: 'Initiative rolled.',
    );
    return '$_temp0';
  }

  @override
  String get encounterRemoveTitle => 'Remove from the combat';

  @override
  String encounterRemoveCreature(String name) {
    return '$name leaves the combat with its hit points and its initiative. To bring it back, add it again.';
  }

  @override
  String encounterRemoveCharacter(String name) {
    return '$name leaves the combat; the hit points stay on the sheet.';
  }

  @override
  String get encounterRemoveConfirm => 'Remove';

  @override
  String encounterRemoved(String name) {
    return '$name left the combat.';
  }

  @override
  String get encounterEnd => 'End combat';

  @override
  String get encounterEndMessage =>
      'Monsters and NPCs that are not allies leave. The party stays, without initiative, ready for the next combat. Nobody loses hit points.';

  @override
  String get encounterEndConfirm => 'End';

  @override
  String get encounterEnded => 'Combat ended.';

  @override
  String get encounterCloseSheet => 'Close the sheet';

  @override
  String encounterCombatantsCount(int count) {
    return '$count combatants';
  }

  @override
  String get encounterHideInitiative => 'Hide the initiative';

  @override
  String get encounterShowInitiative => 'Show the initiative';

  @override
  String get encounterPreviousTurn => 'Previous turn (Shift+T)';

  @override
  String get encounterFirstTurn => 'First turn';

  @override
  String get encounterFirstTurnTooltip => 'First turn (T)';

  @override
  String get encounterNextTurn => 'Next turn';

  @override
  String get encounterNextTurnTooltip => 'Next turn (T)';

  @override
  String get encounterStart => 'Start combat';

  @override
  String encounterRound(int round) {
    return 'Round $round';
  }

  @override
  String get encounterTurnOf => 'Turn of';

  @override
  String encounterTurnPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count initiatives missing',
      one: '1 initiative missing',
      zero: 'Ready for the first turn',
    );
    return '$_temp0';
  }

  @override
  String get encounterInitiativeTitle => 'Initiative';

  @override
  String encounterRollTooltip(String shortcut) {
    return 'Rolls it for monsters and NPCs ($shortcut); the players write theirs on their row';
  }

  @override
  String get encounterRollButton => 'Roll initiative';

  @override
  String get encounterNobodyTitle => 'Nobody in combat';

  @override
  String get encounterNobodyMessage =>
      'Start with the party, then add the monsters.';

  @override
  String get encounterAddParty => 'Add the party';

  @override
  String get encounterAddCreature => '+ Monster';

  @override
  String get encounterAddNpc => '+ NPC';

  @override
  String get encounterAddCharacter => '+ Character';

  @override
  String get encounterShortcutShiftT => 'Shift+T';

  @override
  String get encounterShortcutShiftI => 'Shift+I';

  @override
  String get encounterHintGroupFight => 'Combat';

  @override
  String get encounterHintGroupWindows => 'Table windows';

  @override
  String get encounterHintNext =>
      'Next turn (the first one, if it has not started)';

  @override
  String get encounterHintPrevious => 'Previous turn';

  @override
  String get encounterHintRoll => 'Roll the initiative of monsters and NPCs';

  @override
  String get encounterHintEscWide =>
      'Close the open sheet or the window in front';

  @override
  String get encounterHintEscNarrow => 'Close the open sheet';

  @override
  String encounterHintToggleWindow(String tool) {
    return 'Open or close $tool';
  }

  @override
  String get encounterHintPinKey => 'Pin';

  @override
  String get encounterHintPin =>
      'Pin the window in the panel beside the map, below the others; again, to release it';

  @override
  String get encounterHintDividersKey => 'Dividers';

  @override
  String get encounterHintDividers =>
      'Change the width of the panel and the height of each pinned window';

  @override
  String get encounterHintMemoryKey => 'Memory';

  @override
  String get encounterHintMemory =>
      'Each window remembers where it was left, its size and whether it was open';

  @override
  String get toolRailInitiative => 'Initiative';

  @override
  String get toolRailCharacters => 'Characters';

  @override
  String get toolRailDocuments => 'Documents';

  @override
  String get toolRailNpc => 'Quick NPC';

  @override
  String get toolRailImages => 'Images';

  @override
  String get toolRailRolls => 'Rolls';

  @override
  String toolRailButton(String tool, String shortcut) {
    return '$tool · $shortcut';
  }

  @override
  String get toolRailShow => 'Show the tools';

  @override
  String get toolRailFold => 'Fold the tools';

  @override
  String get toolRailHelpTooltip => 'Table tools · ?';

  @override
  String get toolRailHelpShortcuts => 'Shortcuts';

  @override
  String get toolRailHelpClose => 'Close';

  @override
  String get toolRailHelpToggleKey => 'open or close this window';

  @override
  String get toolRailHelpPin => 'Pin';

  @override
  String get toolRailHelpPinDoes =>
      'pins it in the panel beside the map, below the ones already there (without a panel, it opens on the nearest side); the map shrinks only once to make room. Again, it releases it and it floats where it was.';

  @override
  String get toolRailHelpWindow => 'The window';

  @override
  String get toolRailHelpWindowDoes =>
      'moves by its title and resizes by the corner; pinned, by the dividers of the panel. It always remembers where it was left, its size and whether it was open.';

  @override
  String get toolRailHelpInitiativePurpose =>
      'The order of the combat: who plays and when, with the hit points of each one.';

  @override
  String get toolRailHelpInitiativeNextDoes =>
      'moves to the next one; to the first one, if it has not started.';

  @override
  String get toolRailHelpInitiativeRollDoes =>
      'rolls it for monsters and NPCs; the players write theirs on their row.';

  @override
  String get toolRailHelpInitiativeEndDoes =>
      'removes the monsters and leaves the party ready for the next one.';

  @override
  String get toolRailHelpFilter => 'Filter';

  @override
  String get toolRailHelpFilterDoes =>
      'shows only the allies, the neutrals or the enemies.';

  @override
  String get toolRailHelpRow => 'A row';

  @override
  String get toolRailHelpRowDoes =>
      'opens its sheet on the right; Ctrl+click adds another and Shift+click, a range.';

  @override
  String get toolRailHelpAdd => '+ Monster, + NPC, + Character';

  @override
  String get toolRailHelpAddDoes => 'add combatants.';

  @override
  String get toolRailHelpTurnsKey => 'T / Shift+T';

  @override
  String get toolRailHelpTurnsKeyDoes => 'next turn / previous turn';

  @override
  String get toolRailHelpRollKeyDoes => 'roll the initiative';

  @override
  String get toolRailHelpEscKeyDoes => 'close the open sheet';

  @override
  String get toolRailHelpCharactersPurpose =>
      'The characters of the campaign: the players first, then the NPCs.';

  @override
  String get toolRailHelpCharactersAddDoes =>
      'adds the character to the combat.';

  @override
  String get toolRailHelpInCombat => 'In combat';

  @override
  String get toolRailHelpInCombatDoes =>
      'is already fighting: it is not added twice.';

  @override
  String get toolRailHelpDocumentsPurpose =>
      'The PDFs of the library, with the ones recommended for the campaign first.';

  @override
  String get toolRailHelpSearch => 'Search document';

  @override
  String get toolRailHelpSearchDoes => 'filters the list by title.';

  @override
  String get toolRailHelpDocument => 'A document';

  @override
  String get toolRailHelpDocumentDoes =>
      'opens it here, with its pages, the zoom and \"Go to page\".';

  @override
  String get toolRailHelpMagnifier => 'Magnifier';

  @override
  String get toolRailHelpMagnifierDoes => 'searches for words inside the PDF.';

  @override
  String get toolRailHelpBack => 'Back to the list';

  @override
  String get toolRailHelpBackDoes =>
      'returns to the documents; closing and opening keeps the same one.';

  @override
  String get toolRailHelpFindKeyDoes => 'search in the open PDF';

  @override
  String get toolRailHelpNpcPurpose =>
      'An NPC made up in a moment: name and race, for when the players ask.';

  @override
  String get toolRailHelpAnother => 'Another';

  @override
  String get toolRailHelpAnotherDoes =>
      'makes up another name (and another race, if it is not locked).';

  @override
  String get toolRailHelpPadlock => 'Padlock';

  @override
  String get toolRailHelpPadlockDoes =>
      'locks the race: \"Another\" only changes the name.';

  @override
  String get toolRailHelpSave => 'Save';

  @override
  String get toolRailHelpSaveDoes =>
      'creates the NPC in the campaign; the class and the rest are completed on its sheet.';

  @override
  String get toolRailHelpImagesPurpose =>
      'Images from this computer (portraits, objects, buildings) to show on the projector. The list is kept on this computer for the campaign; it is not uploaded to the server.';

  @override
  String get toolRailHelpImagesAdd => 'Add image from the computer';

  @override
  String get toolRailHelpImagesAddDoes =>
      'picks a file and adds it to the list.';

  @override
  String get toolRailHelpImage => 'An image';

  @override
  String get toolRailHelpImageDoes =>
      'shows it whole on the projector, which has to be on (it is turned on with \"Bring to the table\" on the map). The one on the table has a violet border.';

  @override
  String get toolRailHelpImageOnTable => 'The image on the table';

  @override
  String get toolRailHelpImageOnTableDoes =>
      'another tap takes it off: the previous map comes back, or the waiting screen.';

  @override
  String get toolRailHelpImageRemoveDoes =>
      'removes it from the list (the file is not touched).';

  @override
  String get toolRailHelpBring => 'Bring to the table';

  @override
  String get toolRailHelpBringDoes =>
      'on the map, puts the map back on the projector.';

  @override
  String get toolRailHelpRollsPurpose =>
      'The history of the players rolls, live: who rolled, for what and how much they got, with the time. The server remembers the last ones of the campaign until it restarts.';

  @override
  String get toolRailHelpRollsTotal => 'Number on the right';

  @override
  String get toolRailHelpRollsTotalDoes =>
      'the total; gold if it was a critical hit, red if it was a fumble.';

  @override
  String get toolRailHelpRollsDetail => 'Below the name';

  @override
  String get toolRailHelpRollsDetailDoes =>
      'the time, the expression and the dice that came up.';

  @override
  String get attitudeAlly => 'Ally';

  @override
  String get attitudeNeutral => 'Neutral';

  @override
  String get attitudeEnemy => 'Enemy';

  @override
  String get attitudeAllies => 'Allies';

  @override
  String get attitudeNeutrals => 'Neutrals';

  @override
  String get attitudeEnemies => 'Enemies';

  @override
  String get attitudeAll => 'All';

  @override
  String get attitudeLocked =>
      'The characters of the players are always allies';

  @override
  String attitudeFilterCount(String label, int count) {
    return '$label: $count';
  }

  @override
  String get combatantKindCreature => 'Monster';

  @override
  String get combatantKindNpc => 'NPC';

  @override
  String get combatantKindCharacter => 'Character';

  @override
  String get combatantDownCreature => 'Dead';

  @override
  String get combatantDownCharacter => 'Unconscious';

  @override
  String get combatantInitiativeChange => 'Change initiative';

  @override
  String combatantInitiativeLabel(String value) {
    return 'Initiative $value';
  }

  @override
  String get combatantInitiativeUnrolled => 'not rolled';

  @override
  String combatantHpLabel(int current, int max) {
    return 'HP $current of $max';
  }

  @override
  String get combatantActive => 'It is their turn';

  @override
  String combatantTemporary(int amount) {
    return '+$amount temp';
  }

  @override
  String get combatantHpBarLabel => 'HP bar';

  @override
  String combatantHpBarValue(int current, int max, int temp) {
    String _temp0 = intl.Intl.pluralLogic(
      temp,
      locale: localeName,
      other: '$current of $max, $temp temporary',
      zero: '$current of $max',
    );
    return '$_temp0';
  }

  @override
  String combatantHpOutOf(int max) {
    return '/ $max HP';
  }

  @override
  String combatantTemporaryFigure(int amount) {
    return 'Temporary: $amount';
  }

  @override
  String get combatantSheetNoClass => 'No class';

  @override
  String combatantSheetSubtitle(String kind, String classes, int level) {
    return '$kind · $classes · Level $level';
  }

  @override
  String get combatantSheetAc => 'AC';

  @override
  String get combatantSheetSpeed => 'Speed';

  @override
  String combatantSheetFeet(int speed) {
    return '$speed ft';
  }

  @override
  String get combatantSheetInitiative => 'Initiative';

  @override
  String get combatantSheetLoadError =>
      'The creature sheet could not be loaded.';

  @override
  String get combatantSheetOpenFull => 'View full sheet';

  @override
  String hpBlockTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hit point change for $count combatants',
      one: 'Hit point change',
    );
    return '$_temp0';
  }

  @override
  String get hpBlockHint => '-7, +5 or t8 and Enter';

  @override
  String get hpBlockDamage => 'Damage';

  @override
  String get hpBlockHeal => 'Heal';

  @override
  String get hpBlockTemporary => 'Temporary';

  @override
  String get hpBlockRules =>
      'Damage uses up the temporary hit points first. Temporary hit points do not stack: the higher stays.';

  @override
  String get hpBlockUndo => 'Undo last change';

  @override
  String hpBlockUndone(String description) {
    return 'Undone: $description';
  }

  @override
  String get hpBlockErrorEmpty => 'Type an amount.';

  @override
  String hpBlockErrorFormat(int max) {
    return 'Type -7 for damage, +5 to heal or t8 for temporary hit points (up to $max).';
  }

  @override
  String hpBlockDescribeDamage(int amount, String who) {
    return '−$amount damage to $who';
  }

  @override
  String hpBlockDescribeHeal(int amount, String who) {
    return '+$amount healing to $who';
  }

  @override
  String hpBlockDescribeTemporary(int amount, String who) {
    return '$amount temporary to $who';
  }

  @override
  String get addCombatantCancel => 'Cancel';

  @override
  String get addCreatureTitle => 'Add monster';

  @override
  String get addCreatureSearch => 'Search by name or type';

  @override
  String get addCreatureLoadError =>
      'The compendium could not be loaded. Retry';

  @override
  String get addCreatureNone => 'No creature matches.';

  @override
  String addCreatureSubtitle(
    String type,
    String rating,
    int armorClass,
    int hitPoints,
  ) {
    return '$type · CR $rating · AC $armorClass · $hitPoints HP';
  }

  @override
  String get addCreatureCount => 'Quantity';

  @override
  String get addCreatureLess => 'One less';

  @override
  String get addCreatureMore => 'One more';

  @override
  String get addCreatureAdd => 'Add';

  @override
  String addCreatureAddCount(int count) {
    return 'Add $count';
  }

  @override
  String addCharacterTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'npc': 'Add NPC',
      'other': 'Add character',
    });
    return '$_temp0';
  }

  @override
  String get addCharacterLoadError => 'The party could not be loaded.';

  @override
  String addCharacterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'npc': 'No active NPCs are left outside the combat. NPCs are the characters of the campaign without a player.',
      'other': 'All the active characters are already in the combat.',
    });
    return '$_temp0';
  }

  @override
  String addCharacterNpcLevel(int level) {
    return 'NPC · Level $level';
  }

  @override
  String addCharacterPlayerLevel(String player, int level) {
    return '$player · Level $level';
  }

  @override
  String get addCharacterPlayer => 'Player';

  @override
  String initiativeTitle(String name) {
    return 'Initiative of $name';
  }

  @override
  String initiativeBonus(String bonus) {
    return 'Bonus $bonus';
  }

  @override
  String get initiativeClear => 'Clear';

  @override
  String get initiativeCancel => 'Cancel';

  @override
  String get initiativeSave => 'Save';

  @override
  String get charactersWindowLoadError => 'Could not load. Retry';

  @override
  String get charactersWindowEmptyTitle => 'No characters';

  @override
  String get charactersWindowEmptyMessage =>
      'The campaign has no active characters.';

  @override
  String get charactersWindowPlayers => 'Players';

  @override
  String get charactersWindowNpc => 'NPC';

  @override
  String charactersWindowHeading(String title, int count) {
    return '$title · $count';
  }

  @override
  String get charactersWindowNoClass => 'No class';

  @override
  String get charactersWindowPlayer => 'Player';

  @override
  String charactersWindowSubtitle(String who, String classes, int level) {
    return '$who · $classes · Level $level';
  }

  @override
  String get charactersWindowFighting => 'Already in the combat';

  @override
  String get charactersWindowAdd => 'Add to the combat';

  @override
  String npcGeneratorSavedJoined(String name) {
    return 'Saved and added to the combat: $name';
  }

  @override
  String npcGeneratorSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get npcGeneratorOpenSheet => 'Open sheet';

  @override
  String get npcGeneratorRacesError => 'The races could not be loaded. Retry';

  @override
  String get npcGeneratorNoRaces => 'The campaign has no races available.';

  @override
  String get npcGeneratorName => 'Name';

  @override
  String get npcGeneratorAgainLocked => 'Another name';

  @override
  String get npcGeneratorAgain => 'Another name and another race';

  @override
  String get npcGeneratorRace => 'Race';

  @override
  String get npcGeneratorUnlock =>
      'Race locked: \"Another\" only changes the name';

  @override
  String get npcGeneratorLock => 'Lock the race';

  @override
  String get npcGeneratorLater =>
      'The class, the place and the rest are completed later, on its sheet.';

  @override
  String get npcGeneratorSave => 'Save';

  @override
  String get npcGeneratorSaveJoin => 'Save and add to the combat';

  @override
  String get projectorImagesDesktopOnly =>
      'The projector is only in the desktop app.';

  @override
  String get projectorImagesOff =>
      'The projector is off. Turn it on with \"Bring to the table\" on the map and then pick the image.';

  @override
  String projectorImagesShown(String name) {
    return 'On the table: $name';
  }

  @override
  String projectorImagesOpenError(String name) {
    return '$name could not be opened. Was the file moved or deleted?';
  }

  @override
  String projectorImagesRemoved(String name) {
    return 'You took $name off the table.';
  }

  @override
  String projectorImagesBack(String name) {
    return 'On the table again: $name';
  }

  @override
  String projectorImagesRemoveError(String name) {
    return '$name could not be taken off the table.';
  }

  @override
  String get projectorImagesAdd => 'Add image from the computer';

  @override
  String get projectorImagesEmpty =>
      'Add portraits, objects or places to show them on the projector with a click.';

  @override
  String projectorImagesTileHide(String name) {
    return 'Take $name off the table';
  }

  @override
  String projectorImagesTileShow(String name) {
    return 'Show $name on the projector';
  }

  @override
  String get projectorImagesHide => 'Hide';

  @override
  String get projectorImagesShow => 'Show';

  @override
  String get projectorImagesRemoveFromList => 'Remove from the list';

  @override
  String get encounterRetry => 'Retry';

  @override
  String get catalogAllMasculine => 'All';

  @override
  String get catalogAllFeminine => 'All';

  @override
  String get catalogYes => 'Yes';

  @override
  String get catalogNo => 'No';

  @override
  String get catalogRetry => 'Retry';

  @override
  String get catalogNotFound => 'This compendium entry was not found.';

  @override
  String get catalogDetailTooltip => 'View details';

  @override
  String get catalogNoDescription => 'No description.';

  @override
  String get catalogDescription => 'Description';

  @override
  String get catalogReferenceEmpty => 'No description in the catalog.';

  @override
  String get catalogAbilityBonuses => 'Ability bonuses';

  @override
  String get catalogSkills => 'Skills';

  @override
  String get catalogLanguages => 'Languages';

  @override
  String get catalogTraits => 'Traits';

  @override
  String get catalogLevel => 'Level';

  @override
  String catalogLevelNumber(int level) {
    return 'Level $level';
  }

  @override
  String get catalogClass => 'Class';

  @override
  String get catalogSubclass => 'Subclass';

  @override
  String get catalogType => 'Type';

  @override
  String get catalogSpeed => 'Speed';

  @override
  String get catalogRange => 'Range';

  @override
  String get catalogDamage => 'Damage';

  @override
  String get catalogArmorClass => 'Armor class';

  @override
  String get catalogSavingThrows => 'Saving throws';

  @override
  String get catalogSpells => 'Spells';

  @override
  String catalogFeet(String feet) {
    return '$feet ft';
  }

  @override
  String catalogBackgroundLanguagesChoose(int count) {
    return 'Languages ($count)';
  }

  @override
  String get catalogBackgroundChoiceTools => 'Tools';

  @override
  String get catalogBackgroundChoiceCantrip => 'Cantrip';

  @override
  String get catalogBackgroundChoiceFeats => 'Feat';

  @override
  String get catalogBackgroundChoiceTraitOptions => 'Traits to choose';

  @override
  String get catalogBackgroundEquipment => 'Equipment';

  @override
  String get catalogBackgroundChoices => 'Choices';

  @override
  String get catalogBackgroundFeature => 'Feature';

  @override
  String get catalogBackgroundFeatureFallback => 'Background feature';

  @override
  String get catalogBackgroundPersonalityTraits => 'Personality traits';

  @override
  String get catalogBackgroundIdeals => 'Ideals';

  @override
  String get catalogBackgroundBonds => 'Bonds';

  @override
  String get catalogBackgroundFlaws => 'Flaws';

  @override
  String get catalogBeastAbilityStr => 'STR';

  @override
  String get catalogBeastAbilityDex => 'DEX';

  @override
  String get catalogBeastAbilityCon => 'CON';

  @override
  String get catalogBeastAbilityInt => 'INT';

  @override
  String get catalogBeastAbilityWis => 'WIS';

  @override
  String get catalogBeastAbilityCha => 'CHA';

  @override
  String get catalogBeastSenseDarkvision => 'Darkvision';

  @override
  String get catalogBeastSenseBlindsight => 'Blindsight';

  @override
  String get catalogBeastSenseTremorsense => 'Tremorsense';

  @override
  String get catalogBeastSenseTruesight => 'Truesight';

  @override
  String get catalogBeastTitle => 'Creature';

  @override
  String catalogBeastChallengeShort(String value) {
    return 'CR $value';
  }

  @override
  String catalogBeastArmorClassShort(int value) {
    return 'AC $value';
  }

  @override
  String catalogBeastHitPointsShort(int value) {
    return '$value HP';
  }

  @override
  String get catalogBeastChallenge => 'Challenge';

  @override
  String catalogBeastChallengeValue(String rating, int xp) {
    return 'CR $rating ($xp XP)';
  }

  @override
  String catalogBeastNaturalArmor(int ac) {
    return '$ac (natural armor)';
  }

  @override
  String get catalogBeastHitPoints => 'Hit points';

  @override
  String get catalogBeastVulnerabilities => 'Vulnerabilities';

  @override
  String get catalogBeastResistances => 'Resistances';

  @override
  String get catalogBeastDamageImmunities => 'Damage immunities';

  @override
  String get catalogBeastConditionImmunities => 'Condition immunities';

  @override
  String get catalogBeastSenses => 'Senses';

  @override
  String catalogBeastPassivePerception(int value) {
    return 'Passive Perception $value';
  }

  @override
  String catalogBeastSaveDc(int dc, String ability) {
    return 'DC $dc $ability';
  }

  @override
  String get catalogBeastActions => 'Actions';

  @override
  String get catalogBeastReactions => 'Reactions';

  @override
  String get catalogBeastLegendaryActions => 'Legendary actions';

  @override
  String get catalogBeastSrdNotice =>
      'SRD 5.1 content (CC-BY 4.0). Beast texts are in English.';

  @override
  String catalogBeastAttack(String bonus) {
    return 'Attack $bonus';
  }

  @override
  String catalogBeastAttackRoll(String name) {
    return '$name: attack';
  }

  @override
  String catalogBeastDamage(String dice) {
    return 'Damage $dice';
  }

  @override
  String catalogBeastDamageRoll(String name) {
    return '$name: damage';
  }

  @override
  String get catalogClassAuxiliaryLevel =>
      'Auxiliary level (taken only once, after level 1)';

  @override
  String get catalogClassRequirements => 'Requirements';

  @override
  String get catalogClassCasting => 'Casting';

  @override
  String get catalogClassCountsAsCaster =>
      'Counts as one more level of your spellcasting class';

  @override
  String get catalogClassHitDie => 'Hit die';

  @override
  String get catalogClassSpellcastingAbility => 'Spellcasting ability';

  @override
  String get catalogClassNoSpells => 'Does not cast spells';

  @override
  String catalogClassChosenAtLevel(int level) {
    return 'Chosen at level $level';
  }

  @override
  String get catalogClassProficiencies => 'Proficiencies';

  @override
  String get catalogClassStartingEquipment => 'Starting equipment';

  @override
  String get catalogClassSpellcasting => 'Spellcasting';

  @override
  String get catalogClassResources => 'Resources';

  @override
  String get catalogClassMulticlassing => 'Multiclassing';

  @override
  String get catalogClassSubclasses => 'Subclasses';

  @override
  String catalogClassSubclassesFlavored(String flavor) {
    return 'Subclasses ($flavor)';
  }

  @override
  String get catalogClassLevelTable => 'Level table';

  @override
  String catalogClassTrigger(String trigger) {
    return 'Activates: $trigger';
  }

  @override
  String catalogClassLevelTrigger(int level, String trigger) {
    return 'Level $level · Activates: $trigger';
  }

  @override
  String get catalogClassProgression => 'Progression';

  @override
  String get catalogClassRituals => 'Rituals';

  @override
  String get catalogClassMaxSpellLevel => 'Maximum spell level';

  @override
  String catalogClassSpellLevelFrom(int spellLevel, int classLevel) {
    return 'level $spellLevel from level $classLevel';
  }

  @override
  String get catalogClassHitPointCost => 'HP cost';

  @override
  String catalogClassHitPointCostEntry(int level, int cost) {
    return 'Level $level: $cost';
  }

  @override
  String get catalogClassFocus => 'Focus';

  @override
  String get catalogClassNone => 'None';

  @override
  String catalogClassSkillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skills',
      one: '$count skill',
    );
    return '$_temp0';
  }

  @override
  String get catalogClassMaxByTable => 'Maximum according to the level table';

  @override
  String catalogClassMax(String value) {
    return 'Maximum: $value';
  }

  @override
  String catalogClassRecharge(String value) {
    return 'Recovers: $value';
  }

  @override
  String get catalogClassProficiencyBonusShort => 'PB';

  @override
  String get catalogClassCantrips => 'Cantrips';

  @override
  String catalogClassSlotLevel(int level) {
    return 'L$level';
  }

  @override
  String get catalogFeatureTitle => 'Feature';

  @override
  String get catalogItemTitle => 'Item';

  @override
  String get catalogItemRarity => 'Rarity';

  @override
  String get catalogItemAttunement => 'Attunement';

  @override
  String get catalogItemAttunementRequired => 'Required';

  @override
  String get catalogItemCost => 'Cost';

  @override
  String get catalogItemWeight => 'Weight';

  @override
  String get catalogItemVersatile => 'Versatile';

  @override
  String get catalogItemMinimumStrength => 'Minimum Strength';

  @override
  String get catalogItemStealth => 'Stealth';

  @override
  String get catalogItemDisadvantage => 'Disadvantage';

  @override
  String get catalogItemProperties => 'Properties';

  @override
  String get catalogItemTool => 'Tool';

  @override
  String get catalogItemAmmunition => 'Ammunition';

  @override
  String get catalogItemReload => 'Reload';

  @override
  String catalogItemReloadShots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shots',
      one: '$count shot',
    );
    return '$_temp0';
  }

  @override
  String get catalogItemMisfire => 'Misfire';

  @override
  String catalogItemMisfireRange(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '1–$max on the d20',
      one: '1 on the d20',
    );
    return '$_temp0';
  }

  @override
  String get catalogItemSpecial => 'Special';

  @override
  String get catalogItemEffects => 'Effects';

  @override
  String catalogItemArmorDex(int base) {
    return '$base + Dex mod.';
  }

  @override
  String catalogItemArmorDexMax(int base, int max) {
    return '$base + Dex mod. (max. $max)';
  }

  @override
  String get catalogRaceTitle => 'Race';

  @override
  String get catalogRaceSize => 'Size';

  @override
  String get catalogRaceAge => 'Age';

  @override
  String get catalogRaceAlignment => 'Alignment';

  @override
  String get catalogRaceSizeDescription => 'Size description';

  @override
  String get catalogRaceHeightWeight => 'Height and weight';

  @override
  String get catalogRaceSubraces => 'Subraces';

  @override
  String get catalogRaceSubraceOf => 'Subrace of';

  @override
  String get catalogRaceNoOwnTraits => 'No traits of its own.';

  @override
  String get catalogRuleTitle => 'Rule';

  @override
  String get catalogSpellTitle => 'Spell';

  @override
  String catalogSpellReaction(String note) {
    return 'Reaction: $note';
  }

  @override
  String get catalogSpellCastingTime => 'Casting time';

  @override
  String get catalogSpellDuration => 'Duration';

  @override
  String get catalogSpellSave => 'Saving throw';

  @override
  String get catalogSpellAttackType => 'Attack type';

  @override
  String get catalogSpellConcentration => 'Concentration';

  @override
  String get catalogSpellRitual => 'Ritual';

  @override
  String get catalogSpellComponents => 'Components';

  @override
  String catalogSpellRitualOnlyFor(String classes) {
    return 'Only for $classes';
  }

  @override
  String get catalogSpellClasses => 'Classes';

  @override
  String get catalogSpellTags => 'Tags';

  @override
  String get catalogSpellHigherLevel => 'At higher levels';

  @override
  String catalogRollTableRoll(String dice) {
    return 'Roll 1$dice';
  }

  @override
  String get catalogRollTableZeroIsHundred => '00 counts as 100';

  @override
  String catalogRollTableTypeResult(int faces) {
    return 'Type a result from 1 to $faces.';
  }

  @override
  String catalogRollTableResult(int roll) {
    return 'Result $roll';
  }

  @override
  String catalogRollTableResultRange(int roll, String range) {
    return 'Result $roll ($range)';
  }

  @override
  String get catalogRollTableNoEntry =>
      'The table has no entry for this result.';

  @override
  String get catalogRollTableSearch => 'Search the table';

  @override
  String get catalogRollTableNoMatch => 'No entry matches.';

  @override
  String get catalogCompendiumTag => 'Tag';

  @override
  String get catalogCompendiumCategory => 'Category';

  @override
  String get catalogCompendiumGroup => 'Group';

  @override
  String get catalogCompendiumGroupSimple => 'Simple';

  @override
  String get catalogCompendiumGroupMartial => 'Martial';

  @override
  String get catalogCompendiumGroupExotic => 'Exotic';

  @override
  String get catalogCompendiumGroupFirearm => 'Firearms';

  @override
  String get catalogCompendiumGroupBomb => 'Bombs';

  @override
  String get catalogCompendiumNoSpells => 'No spells found.';

  @override
  String get catalogCompendiumNoItems => 'No items found.';

  @override
  String get catalogCompendiumNoClasses => 'No classes found.';

  @override
  String get catalogCompendiumNoRaces => 'No races found.';

  @override
  String get catalogCompendiumNoBeasts => 'No creatures found.';

  @override
  String get catalogCompendiumNoConditions => 'No conditions found.';

  @override
  String get catalogCompendiumNoTables =>
      'There are no roll tables. They arrive with content packs.';

  @override
  String get catalogCompendiumNoRules =>
      'There are no rules. They arrive with content packs.';

  @override
  String catalogCompendiumHitDie(int die) {
    return 'Hit die d$die';
  }

  @override
  String get catalogCompendiumSpellcaster => 'Spellcaster';

  @override
  String catalogCompendiumSpeed(int speed) {
    return 'Speed $speed ft';
  }

  @override
  String catalogCompendiumEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '$count entry',
    );
    return '$_temp0';
  }

  @override
  String get itemFormName => 'Name';

  @override
  String get itemFormNameRequired => 'Enter a name';

  @override
  String get itemFormCategory => 'Category';

  @override
  String get itemFormSubcategory => 'Subcategory (optional)';

  @override
  String get itemFormRarity => 'Rarity';

  @override
  String get itemFormNoRarity => 'No rarity';

  @override
  String get itemFormRequiresAttunement => 'Requires attunement';

  @override
  String get itemFormWeight => 'Weight (lb)';

  @override
  String get itemFormCombat => 'Combat';

  @override
  String get itemFormDamage => 'Damage';

  @override
  String get itemFormDamageType => 'Type';

  @override
  String get itemFormVersatile => 'Versatile damage';

  @override
  String get itemFormProperties => 'Properties (comma-separated)';

  @override
  String get itemFormRange => 'Range (ft)';

  @override
  String get itemFormLongRange => 'Long range';

  @override
  String get itemFormArmor => 'Armor';

  @override
  String get itemFormBaseAc => 'Base AC';

  @override
  String get itemFormMaxDex => 'Max. Dex';

  @override
  String get itemFormMinStrength => 'Min. Str';

  @override
  String get itemFormAddsDexterity => 'Adds the Dexterity modifier';

  @override
  String get itemFormStealthDisadvantage => 'Disadvantage on Stealth';

  @override
  String get itemFormModifiers => 'Modifiers';

  @override
  String get itemFormModifiersHelp =>
      'They apply to the character while the item is equipped (and attuned, if it requires it).';

  @override
  String get itemFormAddModifier => 'Add modifier';

  @override
  String get itemFormText => 'Text';

  @override
  String get itemFormEffects => 'Effects (one per line)';

  @override
  String get itemFormEffectsHint => '+1 to attack and damage';

  @override
  String get itemFormDescription => 'Description (one paragraph per line)';

  @override
  String get itemFormInvalidNumber => 'Not a valid number';

  @override
  String get itemFormModifierType => 'Type';

  @override
  String get itemFormRemoveModifier => 'Remove modifier';

  @override
  String get itemFormAllSkills => 'All skills';

  @override
  String get itemFormAll => 'All';

  @override
  String get itemFormTargetSkill => 'Skill';

  @override
  String get itemFormTargetSave => 'Saving throw';

  @override
  String get itemFormTargetAbility => 'Ability';

  @override
  String get itemFormScore => 'Score';

  @override
  String get itemFormValue => 'Value';

  @override
  String itemFormCost(String coin) {
    return 'Cost ($coin)';
  }

  @override
  String itemFormValueRange(int min) {
    return 'Between $min and 30';
  }

  @override
  String get attunementTitle => 'Choose which to drop';

  @override
  String attunementBody(int max, String name) {
    return 'You can only be attuned to $max items at a time. Drop one to attune \"$name\".';
  }

  @override
  String get attunementCancel => 'Cancel';

  @override
  String get attunementAttuned => 'Item attuned.';

  @override
  String attunementReplaced(String name, String dropped) {
    return '$name attuned; you dropped $dropped.';
  }
}
