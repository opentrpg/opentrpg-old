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
      'There are no active player characters in the campaign.';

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
  String get partyMemberDead => 'Dead';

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
  String get campaignRulesForbidden =>
      'Only the owner or a DM can change the campaign rules.';

  @override
  String get campaignRulesHpModesTitle => 'Level-up hit points';

  @override
  String get campaignRulesHpModesHint =>
      'The ways to gain hit points players may use. At least one stays on.';

  @override
  String todoLevelUp(int level) {
    return 'Level up to $level';
  }

  @override
  String levelUpStepFraction(int step, int total) {
    return '$step / $total';
  }

  @override
  String levelUpCardTitle(String level) {
    return 'You can go up to level $level!';
  }

  @override
  String partyWhoAll(int count) {
    return 'all player characters ($count)';
  }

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
  String get partyNewDayTitle => 'New day';

  @override
  String partyNewDayConfirm(String who) {
    return 'Start a new day for $who? Resources that recover at dawn or each day come back.';
  }

  @override
  String get partyNewDayConfirmButton => 'Start day';

  @override
  String partyNewDayDone(String who) {
    return 'New day for $who.';
  }

  @override
  String get partyMessageSent => 'Message sent.';

  @override
  String get partyMessagesSent => 'Messages sent.';

  @override
  String get partyTitle => 'Party';

  @override
  String partyNpcsLink(int count) {
    return 'NPCs ($count)';
  }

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
  String get partyActionNewDay => 'New day';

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
          'The initiatives of $count players are missing: they can type them on their phones, or write them on their rows.',
      one: 'The initiative of one player is missing: they can type it on their phone, or write it on their row.',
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
    return 'Rolls it for monsters and NPCs ($shortcut); the players type theirs on their phone or you write it on their row';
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
  String get encounterAddGroup => '+ Whole party';

  @override
  String get encounterAddMenu => 'Add to the fight';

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
      'rolls it for monsters and NPCs; the players type theirs on their phone or you write it on their row.';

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
  String get toolRailHelpAdd => '+ Monster, + Whole party';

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
  String get addCreatureSearch => 'Search by name (any language) or type';

  @override
  String get addCreatureLoadError =>
      'The compendium could not be loaded. Retry';

  @override
  String get addCreatureNone => 'No creature matches.';

  @override
  String addCreatureSubtitle(
    String source,
    String type,
    String rating,
    int armorClass,
    int hitPoints,
  ) {
    return '$source · $type · CR $rating · AC $armorClass · $hitPoints HP';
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
  String get addCharacterLoadError => 'The party could not be loaded.';

  @override
  String get addGroupTitle => 'Add to the combat';

  @override
  String get addGroupEmpty =>
      'All the active characters are already in the combat.';

  @override
  String addGroupConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count',
      zero: 'Add',
    );
    return '$_temp0';
  }

  @override
  String addCharacterNpcClasses(String classes) {
    return 'NPC · $classes';
  }

  @override
  String addCharacterPlayerClasses(String player, String classes) {
    return '$player · $classes';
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
  String get ownInitiativeTitle => 'Roll for initiative';

  @override
  String ownInitiativeHint(String name, String bonus) {
    return '$name: type your total (d20 $bonus).';
  }

  @override
  String get ownInitiativeSend => 'Send';

  @override
  String get ownInitiativeSent => 'Initiative sent.';

  @override
  String get combatantWaitingRoll => 'Waiting for their roll';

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
  String catalogCompendiumSpeed(String speed) {
    return 'Speed $speed';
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

  @override
  String levelUpChoicesReplaces(String replaced) {
    return 'Replaces $replaced';
  }

  @override
  String levelUpChoicesNamesReplacing(String names, String replaced) {
    return '$names (replaces $replaced)';
  }

  @override
  String get levelUpChoicesRaceBackground => 'Race and background';

  @override
  String levelUpChoicesClassLevel(String className, int level) {
    return '$className · level $level';
  }

  @override
  String levelUpChoicesLevel(int level) {
    return 'Level $level';
  }

  @override
  String get levelUpChoicesTitle => 'Choices';

  @override
  String get levelUpChoicesEmpty =>
      'You have not made any choices when levelling up yet.';

  @override
  String get levelUpViewMore => 'View more';

  @override
  String get levelUpViewLess => 'View less';

  @override
  String levelUpCost(String cost) {
    return 'Cost: $cost';
  }

  @override
  String levelUpPrerequisite(String text) {
    return 'Requirement: $text';
  }

  @override
  String get levelUpRequirementsUnmet => 'You do not meet the requirements.';

  @override
  String get levelUpStepClass => 'Class';

  @override
  String get levelUpStepHitPoints => 'Hit points';

  @override
  String get levelUpStepReview => 'Summary';

  @override
  String get levelUpStepChoice => 'Choice';

  @override
  String get levelUpTitle => 'Level up';

  @override
  String levelUpTitleNamed(String name) {
    return 'Level up · $name';
  }

  @override
  String levelUpStepCounter(int step, int total, String title) {
    return 'Step $step of $total · $title';
  }

  @override
  String get levelUpBack => 'Back';

  @override
  String get levelUpConfirm => 'Confirm';

  @override
  String get levelUpNext => 'Next';

  @override
  String levelUpHpConPlus(int value) {
    return '+ Con $value';
  }

  @override
  String levelUpHpConMinus(int value) {
    return '− Con $value';
  }

  @override
  String levelUpHpTotal(String con, int total) {
    return '$con = +$total HP';
  }

  @override
  String get levelUpHpTitle => 'Hit points';

  @override
  String levelUpHpSubtitle(int die) {
    return 'Roll 1d$die and write the result';
  }

  @override
  String levelUpHpFixedSubtitle(int die) {
    return 'You gain the fixed value of the d$die';
  }

  @override
  String levelUpHpFixedValue(int value) {
    return 'Fixed value: $value';
  }

  @override
  String get levelUpHpModePending =>
      'The DM must approve the hit point mode change first.';

  @override
  String levelUpHpRange(int die) {
    return 'Between 1 and $die';
  }

  @override
  String get levelUpHpRollLabel => 'Hit points';

  @override
  String levelUpHpRollLabelLevel(int level) {
    return 'Hit points (level $level)';
  }

  @override
  String levelUpHpUseFixed(int value) {
    return 'Use the fixed value ($value)';
  }

  @override
  String get levelUpHpFixedHint =>
      'The Player’s Handbook allows taking the fixed value (half the die + 1) instead of rolling.';

  @override
  String get levelUpHpMinimum => 'Minimum 1 hit point per level.';

  @override
  String get levelUpRetry => 'Retry';

  @override
  String levelUpClassTitle(int level) {
    return 'You level up to level $level';
  }

  @override
  String get levelUpClassPick => 'Choose the class you gain the level in.';

  @override
  String levelUpClassGain(String name) {
    return 'You gain a level of $name.';
  }

  @override
  String get levelUpClassAuxiliary => 'Auxiliary level';

  @override
  String get levelUpClassAuxiliaryNote =>
      'A single level taken only once that counts towards your character level.';

  @override
  String get levelUpClassFeatures => 'Features you gain';

  @override
  String get levelUpClassNoFeatures =>
      'You gain no automatic features at this level.';

  @override
  String levelUpFeatureLevel(int level) {
    return 'Level $level';
  }

  @override
  String levelUpFeatureSubclassLevel(int level) {
    return 'Subclass · level $level';
  }

  @override
  String get levelUpFeatureNoDescription => 'No description.';

  @override
  String get levelUpClassNew => 'New class · level 1';

  @override
  String levelUpClassLevels(int from, int to) {
    return 'Level $from → $to';
  }

  @override
  String levelUpClassPrerequisites(String text) {
    return 'Requirements: $text';
  }

  @override
  String get levelUpChoiceReplaceOptional =>
      'You can replace a previous choice (optional).';

  @override
  String levelUpChoiceReplaceTag(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Optional: replace up to $count',
      one: 'Optional: replace one',
    );
    return '$_temp0';
  }

  @override
  String levelUpChoiceCount(int count, int needed) {
    return '$count of $needed';
  }

  @override
  String levelUpChoiceLanguage(int number) {
    return 'Language $number';
  }

  @override
  String levelUpChoiceTool(int number) {
    return 'Tool $number';
  }

  @override
  String levelUpChoiceOther(int number) {
    return 'Choice $number';
  }

  @override
  String get levelUpChoiceReplaceKnown => 'Replace a known one';

  @override
  String get levelUpChoiceReplaceHint =>
      'Optional: swap a previous choice for a new one (you pick one more).';

  @override
  String get levelUpChoiceNothingNew =>
      'There is nothing new to choose at this level.';

  @override
  String get levelUpChoiceNoOptions => 'There are no options available.';

  @override
  String get levelUpChoiceSearch => 'Search';

  @override
  String get levelUpChoiceAll => 'All';

  @override
  String get levelUpChoiceNoMatch => 'No option matches.';

  @override
  String get levelUpImprovementTab => 'Improvement';

  @override
  String get levelUpFeatTab => 'Feat';

  @override
  String get levelUpFeatOrOptionTab => 'Feat or option';

  @override
  String levelUpAsiHint(int max) {
    return '+2 to one ability or +1 to two (maximum $max).';
  }

  @override
  String levelUpAsiTotal(int total, int points) {
    return 'Points spent: $total of $points';
  }

  @override
  String levelUpAsiCap(int max) {
    return 'max. $max';
  }

  @override
  String get levelUpAsiRemove => 'Remove a point';

  @override
  String get levelUpAsiAdd => 'Add a point';

  @override
  String get levelUpFeatNone =>
      'There are no feats available in this campaign.';

  @override
  String get levelUpFeatGroupFeats => 'Feats';

  @override
  String get levelUpFeatGroupClassOptions => 'Class options';

  @override
  String levelUpFeatGroupClassOptionsNamed(String name) {
    return 'Class options · $name';
  }

  @override
  String levelUpFeatRaises(String name, int amount) {
    return '$name raises +$amount to:';
  }

  @override
  String levelUpFeatLosesSaves(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saving throws',
      one: '1 saving throw',
    );
    return 'With $name you lose proficiency in $_temp0:';
  }

  @override
  String levelUpReviewReplaces(String replaced) {
    return 'replaces $replaced';
  }

  @override
  String get levelUpReviewUnset => 'Not chosen';

  @override
  String levelUpReviewSubtitle(int level) {
    return 'Review your choices before levelling up to level $level.';
  }

  @override
  String get levelUpReviewNothingOptional => 'Nothing (optional)';

  @override
  String get levelUpReviewNoReplacement => 'No replacement (optional)';

  @override
  String get levelUpReviewPrepareNote =>
      'On confirming, \"Prepare spells\" opens so you can review the spells prepared with your new level.';

  @override
  String get levelUpReviewNewFeatures => 'New features';

  @override
  String get levelUpReviewEdit => 'Edit';

  @override
  String get wizardStepName => 'Name';

  @override
  String get wizardStepRace => 'Race';

  @override
  String get wizardStepClass => 'Class';

  @override
  String get wizardStepAbilities => 'Abilities';

  @override
  String get wizardStepBackground => 'Background and proficiencies';

  @override
  String get wizardStepPersonality => 'Personality';

  @override
  String get wizardStepOrigin => 'Race and background choices';

  @override
  String get wizardStepStarterFeat => 'Starter feat';

  @override
  String get wizardStepEquipment => 'Equipment';

  @override
  String get wizardStepSpells => 'Spells';

  @override
  String get wizardStepReview => 'Review';

  @override
  String wizardStepError(String step, String error) {
    return '$step: $error';
  }

  @override
  String get wizardTitle => 'New character';

  @override
  String get wizardDiscardTitle => 'Discard the character?';

  @override
  String get wizardDiscardBody => 'The data you entered will be lost.';

  @override
  String get wizardDiscardKeep => 'Keep editing';

  @override
  String get wizardDiscardConfirm => 'Discard';

  @override
  String wizardStepCounter(int step, int total, String title) {
    return 'Step $step of $total · $title';
  }

  @override
  String get wizardBack => 'Back';

  @override
  String get wizardCreate => 'Create character';

  @override
  String get wizardNext => 'Next';

  @override
  String wizardAbilitiesPointsLeft(int left, int budget) {
    return 'Points left: $left / $budget';
  }

  @override
  String wizardAbilitiesAssignArray(String values) {
    return 'Assign $values, using each value only once.';
  }

  @override
  String wizardAbilitiesRollHelp(String dice) {
    return 'Roll $dice six times and write the totals, or use the virtual dice.';
  }

  @override
  String wizardAbilitiesRollHelpDrop(String dice, int drop) {
    String _temp0 = intl.Intl.pluralLogic(
      drop,
      locale: localeName,
      other: 'the $drop lowest dice',
      one: 'the lowest die',
    );
    return 'Roll $dice six times, drop $_temp0 of each roll and write the totals, or use the virtual dice.';
  }

  @override
  String wizardAbilitiesSorted(String values) {
    return 'Sorted values: $values. Assign each one only once.';
  }

  @override
  String wizardAbilitiesRacialApplied(String bonuses) {
    return 'Racial bonuses applied: $bonuses';
  }

  @override
  String get wizardAbilitiesSubtract => 'Subtract';

  @override
  String get wizardAbilitiesAdd => 'Add';

  @override
  String wizardAbilitiesRaceBonus(String bonus) {
    return ' · race $bonus';
  }

  @override
  String wizardAbilitiesRollLabel(int number) {
    return 'Ability: roll $number';
  }

  @override
  String wizardAbilitiesRoll(int number) {
    return 'Roll $number';
  }

  @override
  String wizardAbilitiesRollRange(int min, int max) {
    return '$min to $max';
  }

  @override
  String get wizardAbilitiesRollAll => 'Roll all six';

  @override
  String get wizardRetry => 'Retry';

  @override
  String get wizardNameLabel => 'Character name';

  @override
  String get wizardAlignmentLabel => 'Alignment (optional)';

  @override
  String get wizardAlignmentNone => 'Undefined';

  @override
  String get wizardOwnerLabel => 'For';

  @override
  String get wizardOwnerNpc => 'NPC (no player)';

  @override
  String wizardRaceSpeed(String speed) {
    return 'Speed $speed';
  }

  @override
  String get wizardSubrace => 'Subrace';

  @override
  String get wizardRacialBonuses => 'Apply racial bonuses';

  @override
  String get wizardRacialBonusesHint => 'They are added to the base scores.';

  @override
  String get wizardClassStartLevel => 'Starting level: 1';

  @override
  String get wizardHpModeTitle => 'Hit points when leveling up';

  @override
  String wizardClassHitDie(int die) {
    return 'Hit die d$die';
  }

  @override
  String get wizardClassCasts => 'Casts spells';

  @override
  String wizardClassCastsWith(String ability) {
    return 'Casts spells ($ability)';
  }

  @override
  String get wizardClassNoCast => 'Does not cast spells';

  @override
  String wizardClassSaves(String saves) {
    return 'Saving throws: $saves';
  }

  @override
  String wizardClassSkills(int count) {
    return 'Skills to choose: $count';
  }

  @override
  String get wizardSubclass => 'Subclass';

  @override
  String get wizardOriginNothing => 'There is nothing to choose.';

  @override
  String get wizardStarterFeatTitle => 'Starter feat';

  @override
  String get wizardStarterFeatSubtitle =>
      'The campaign allows starting with a starter feat. It is optional: you can continue without choosing one.';

  @override
  String get wizardStarterFeatNone =>
      'There are no starter feats available for this character.';

  @override
  String get wizardSpellsPickCantrips => 'Choose cantrips';

  @override
  String get wizardSpellsPickBook => 'Choose spellbook spells';

  @override
  String get wizardSpellsPick => 'Choose spells';

  @override
  String wizardSpellsCounter(String title, int count, int max) {
    return '$title $count/$max';
  }

  @override
  String get wizardSpellsDetail => 'View detail';

  @override
  String get wizardSpellsCantrips => 'Cantrips';

  @override
  String get wizardSpellsBook => 'Spellbook';

  @override
  String get wizardSpellsSpells => 'Spells';

  @override
  String get wizardSpellsBookHint =>
      'You copy these spells into your book; you prepare only some of them.';

  @override
  String wizardSpellsPrepared(int count, int max) {
    return 'Prepared $count/$max';
  }

  @override
  String get wizardSpellsPreparedHint =>
      'Wizard level + Intelligence modifier (minimum 1).';

  @override
  String get wizardSpellsPickFirst => 'Choose the spellbook spells first.';

  @override
  String get wizardPersonalityWrite =>
      'Write two personality traits, an ideal, a bond and a flaw.';

  @override
  String wizardPersonalityRoll(String name) {
    return 'Roll or choose from the tables of $name, or write your own text.';
  }

  @override
  String get wizardPersonalityDetail => 'Background detail';

  @override
  String wizardPersonalityRollDie(int sides) {
    return 'Roll d$sides';
  }

  @override
  String wizardPersonalityTrait(int number) {
    return 'Trait $number';
  }

  @override
  String get wizardBackgroundLabel => 'Background';

  @override
  String get wizardBackgroundNone => 'No background';

  @override
  String wizardBackgroundSkills(String skills) {
    return 'Background skills: $skills';
  }

  @override
  String get wizardBackgroundEquipment => 'Equipment';

  @override
  String get wizardClassSkillsTitle => 'Class skills';

  @override
  String wizardClassSkillsCounter(int count, int max) {
    return 'Class skills $count/$max';
  }

  @override
  String wizardClassSkillsDeltaMinus(int count) {
    return 'Your starter feat takes $count away from the class skills';
  }

  @override
  String wizardClassSkillsDeltaPlus(int count) {
    return 'Your starter feat adds $count to the class skills';
  }

  @override
  String get wizardSkillFromBackground => 'From the background';

  @override
  String wizardSkillAbility(String ability) {
    return 'Ability: $ability';
  }

  @override
  String get wizardLanguagesTitle => 'Languages';

  @override
  String get wizardLanguagesNone =>
      'Your race and background give you no additional languages';

  @override
  String wizardLanguagesCounter(int count, int max) {
    return 'Languages to choose $count/$max';
  }

  @override
  String wizardLanguagesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count languages left to choose',
      one: 'You have 1 language left to choose',
    );
    return '$_temp0';
  }

  @override
  String get wizardLanguagesStandard => 'Standard';

  @override
  String get wizardLanguagesExotic => 'Exotic';

  @override
  String get wizardLanguageFromRace => 'From the race';

  @override
  String get wizardReviewPlayer => 'Player';

  @override
  String get wizardReviewNpc => 'NPC';

  @override
  String get wizardReviewOtherPlayer => 'Another player';

  @override
  String wizardReviewFor(String owner) {
    return 'For: $owner';
  }

  @override
  String get wizardReviewNoRacial => 'No racial bonuses';

  @override
  String get wizardReviewLevelOne => 'Level 1';

  @override
  String wizardReviewBackground(String name) {
    return 'Background: $name';
  }

  @override
  String get wizardReviewBackgroundNone => 'none';

  @override
  String wizardReviewSkills(String skills) {
    return 'Skills: $skills';
  }

  @override
  String wizardReviewLanguages(String languages) {
    return 'Languages: $languages';
  }

  @override
  String get wizardReviewPersonalityIncomplete =>
      'Incomplete (you can complete it on the sheet)';

  @override
  String get wizardReviewNoStarterFeat => 'No starter feat';

  @override
  String get wizardReviewNoEquipment => 'No starting equipment';

  @override
  String wizardReviewTrinket(String name) {
    return 'Trinket: $name';
  }

  @override
  String wizardReviewGold(String amount) {
    return 'Starting gold: $amount gp';
  }

  @override
  String get wizardReviewNoSpells => 'No spells chosen';

  @override
  String wizardReviewInBook(String name) {
    return '$name (in the book)';
  }

  @override
  String wizardReviewOriginLine(String name, String picks) {
    return '$name: $picks';
  }

  @override
  String get wizardReviewNotes => 'Notes (optional)';

  @override
  String get wizardReviewEdit => 'Edit';

  @override
  String wizardEquipmentIfProficient(String text) {
    return '$text (if proficient)';
  }

  @override
  String wizardEquipmentOr(String list, String last) {
    return '$list or $last';
  }

  @override
  String wizardEquipmentQuantity(int quantity) {
    return 'Quantity: $quantity';
  }

  @override
  String get wizardEquipmentInitial => 'Starting equipment';

  @override
  String get wizardEquipmentInitialHint =>
      'What your class and background give you with the choices above.';

  @override
  String get wizardEquipmentComplete =>
      'Complete the choices to see your equipment.';

  @override
  String get wizardEquipmentFromClass => 'From the class';

  @override
  String get wizardEquipmentFromBackground => 'From the background';

  @override
  String wizardEquipmentGoldAmount(String amount) {
    return '$amount gp';
  }

  @override
  String get wizardEquipmentGold => 'Starting gold';

  @override
  String get wizardEquipmentChoices => 'Choices';

  @override
  String wizardEquipmentChoicesCounter(int done, int total) {
    return 'Choices $done of $total';
  }

  @override
  String wizardEquipmentPick(int count, String category) {
    return 'Choose $count: $category';
  }

  @override
  String wizardEquipmentPicked(String names, int count, int max) {
    return '$names ($count/$max)';
  }

  @override
  String get wizardEquipmentDone => 'Done';

  @override
  String wizardEquipmentDoneCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get wizardEquipmentNoKit => 'You are not proficient with any kit yet.';

  @override
  String wizardEquipmentCategoryCounter(int choose, int picked) {
    return 'Choose $choose: $picked of $choose';
  }

  @override
  String wizardEquipmentGoldRoll(String dice) {
    return 'Roll $dice and write the result';
  }

  @override
  String wizardEquipmentGoldBetween(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String wizardEquipmentGoldRange(int min, int max) {
    return 'The roll goes from $min to $max';
  }

  @override
  String wizardEquipmentGoldPreview(int multiplier, int total) {
    return '× $multiplier = $total gp';
  }

  @override
  String get wizardEquipmentKeepBackground => 'Keep the background equipment';

  @override
  String get wizardEquipmentTrinket => 'Trinket';

  @override
  String get wizardEquipmentTrinketHint =>
      'Optional: a curious object your character starts with.';

  @override
  String get wizardEquipmentTrinketRoll => 'Roll 1d100 and write the result';

  @override
  String wizardEquipmentTrinketBetween(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String get wizardEquipmentTrinketDescribe => 'Describe your trinket';

  @override
  String wizardEquipmentTrinketHelper(String name) {
    return 'It is added to the inventory as \"$name\".';
  }

  @override
  String get wizardEquipmentTrinketNone => 'No trinket';

  @override
  String get wizardEquipmentAddItem => 'Add item';

  @override
  String wizardEquipmentAdded(String name) {
    return 'Added: $name';
  }

  @override
  String get wizardEquipmentIntroStructured =>
      'Choose the starting equipment or roll the starting gold. You can add more items below.';

  @override
  String get wizardEquipmentIntroFree =>
      'Optional: add the starting equipment now or do it later from the inventory.';

  @override
  String get wizardEquipmentModeKit => 'Class and background equipment';

  @override
  String get wizardEquipmentClass => 'Class equipment';

  @override
  String get wizardEquipmentBackground => 'Background equipment';

  @override
  String get wizardEquipmentOthers => 'Other items';

  @override
  String get wizardEquipmentOthersHint =>
      'Items you add yourself, besides the starting equipment.';

  @override
  String get wizardEquipmentNoOthers => 'No items added.';

  @override
  String get wizardEquipmentSubtract => 'Subtract';

  @override
  String get wizardEquipmentAdd => 'Add';

  @override
  String get wizardEquipmentRemove => 'Remove';

  @override
  String get wizardEquipmentAddAnother => 'Add another item';

  @override
  String criticalDamageRollCriticalLabel(String label) {
    return '$label (critical)';
  }

  @override
  String criticalDamageRollRoll(String expression) {
    return 'Roll $expression';
  }

  @override
  String get criticalDamageRollCritical => 'Critical';

  @override
  String get criticalDamageRollTooltip => 'Critical hit: the dice are doubled';

  @override
  String get layOnHandsTargetTitle => 'Whom do you heal?';

  @override
  String get layOnHandsTargetError =>
      'Could not load the party. Type the name below.';

  @override
  String get layOnHandsTargetOther => 'Another creature';

  @override
  String get layOnHandsTargetConfirm => 'Heal';

  @override
  String get spellbookCantrip => 'Cantrip';

  @override
  String get arcaneRecoveryTitle => 'Arcane Recovery';

  @override
  String arcaneRecoveryDialogSelected(int sum, int budget) {
    return 'Levels selected: $sum / $budget';
  }

  @override
  String arcaneRecoveryDialogNoSlots(int max) {
    return 'You have no slots of level $max or lower.';
  }

  @override
  String arcaneRecoveryDialogSlot(int level, int used) {
    return 'Level $level (spent $used)';
  }

  @override
  String get arcaneRecoveryDialogLess => 'Less';

  @override
  String get arcaneRecoveryDialogMore => 'More';

  @override
  String get arcaneRecoveryDialogCancel => 'Cancel';

  @override
  String get arcaneRecoveryDialogConfirm => 'Recover';

  @override
  String get catalogFormatAbilityStr => 'Strength';

  @override
  String get catalogFormatAbilityDex => 'Dexterity';

  @override
  String get catalogFormatAbilityCon => 'Constitution';

  @override
  String get catalogFormatAbilityInt => 'Intelligence';

  @override
  String get catalogFormatAbilityWis => 'Wisdom';

  @override
  String get catalogFormatAbilityCha => 'Charisma';

  @override
  String get catalogFormatRarityCommon => 'Common';

  @override
  String get catalogFormatRarityUncommon => 'Uncommon';

  @override
  String get catalogFormatRarityRare => 'Rare';

  @override
  String get catalogFormatRarityVeryRare => 'Very rare';

  @override
  String get catalogFormatRarityLegendary => 'Legendary';

  @override
  String get catalogFormatRarityArtifact => 'Artifact';

  @override
  String get catalogFormatRarityVaries => 'Varies';

  @override
  String get catalogFormatCantrip => 'Cantrip';

  @override
  String catalogFormatSpellLevel(int level) {
    return 'Level $level';
  }

  @override
  String get catalogFormatRuleCategoryVariant => 'Variant';

  @override
  String get catalogFormatRuleCategoryMulticlassing => 'Multiclassing';

  @override
  String get catalogFormatRuleCategoryEquipment => 'Equipment';

  @override
  String get catalogFormatRuleCategoryGeneral => 'General';

  @override
  String get catalogFormatRuleCategoryCombat => 'Combat';

  @override
  String get catalogFormatRuleCategorySpellcasting => 'Spellcasting';

  @override
  String get catalogFormatRuleCategoryAdventuring => 'Adventuring';

  @override
  String get catalogFormatProgressionFull => 'Full';

  @override
  String get catalogFormatProgressionHalf => 'Half';

  @override
  String get catalogFormatProgressionThird => 'One third';

  @override
  String get catalogFormatProgressionPact => 'Pact magic';

  @override
  String get catalogFormatProgressionTable => 'Own table';

  @override
  String get catalogFormatProgressionHitPoints => 'No slots: costs hit points';

  @override
  String get catalogFormatProgressionRitualsOnly => 'No slots: rituals only';

  @override
  String get catalogFormatPreparationPrepared => 'Prepared';

  @override
  String get catalogFormatPreparationKnown => 'Known';

  @override
  String get catalogFormatRechargeLongRest => 'Long rest';

  @override
  String get catalogFormatRechargeShortRest => 'Short rest';

  @override
  String get catalogFormatRechargeDawn => 'At dawn';

  @override
  String get catalogFormatRechargeInitiative => 'On rolling initiative';

  @override
  String get catalogFormatRechargeNone => 'Does not recover';

  @override
  String get catalogFormatMaxProficiency => 'Proficiency bonus';

  @override
  String catalogFormatMaxAbilityMod(String ability) {
    return '$ability mod.';
  }

  @override
  String get catalogFormatMaxClassLevel => 'Class level';

  @override
  String catalogFormatSpeedTags(String speed, String tags) {
    return '$speed ($tags)';
  }

  @override
  String measureFeet(String value) {
    return '$value ft';
  }

  @override
  String measureMeters(String value) {
    return '$value m';
  }

  @override
  String measurePounds(String value) {
    return '$value lb';
  }

  @override
  String measureKilograms(String value) {
    return '$value kg';
  }

  @override
  String catalogFormatSpeedBurrow(String distance) {
    return 'dig $distance';
  }

  @override
  String catalogFormatSpeedClimb(String distance) {
    return 'climb $distance';
  }

  @override
  String catalogFormatSpeedFly(String distance) {
    return 'fly $distance';
  }

  @override
  String catalogFormatSpeedSwim(String distance) {
    return 'swim $distance';
  }

  @override
  String get itemModifierKindAbilityBonus => 'Ability bonus';

  @override
  String get itemModifierKindAbilitySet => 'Set ability';

  @override
  String get itemModifierKindSaveBonus => 'Save bonus';

  @override
  String get itemModifierKindSkillBonus => 'Skill bonus';

  @override
  String get itemModifierKindArmorClassBonus => 'AC bonus';

  @override
  String get itemModifierKindAttackBonus => 'Attack bonus';

  @override
  String get itemModifierKindDamageBonus => 'Damage bonus';

  @override
  String get itemModifierKindSpeedBonus => 'Speed';

  @override
  String get itemModifierKindHitPointsMaxBonus => 'Max HP';

  @override
  String get itemModifierKindInitiativeBonus => 'Initiative';

  @override
  String itemModifierAbilityBonus(String value, String ability) {
    return '$value $ability';
  }

  @override
  String itemModifierAbilityBonusAny(String value) {
    return '$value to an ability';
  }

  @override
  String itemModifierAbilitySet(String ability, int value) {
    return '$ability $value';
  }

  @override
  String itemModifierAbilitySetAny(int value) {
    return 'Ability $value';
  }

  @override
  String itemModifierSaveBonusAll(String value) {
    return '$value to all saves';
  }

  @override
  String itemModifierSaveBonus(String value, String ability) {
    return '$value to the $ability save';
  }

  @override
  String itemModifierSkillBonusAll(String value) {
    return '$value to all skills';
  }

  @override
  String itemModifierSkillBonus(String value, String skill) {
    return '$value $skill';
  }

  @override
  String itemModifierArmorClassBonus(String value) {
    return '$value AC';
  }

  @override
  String itemModifierAttackBonus(String value) {
    return '$value to attack rolls';
  }

  @override
  String itemModifierDamageBonus(String value) {
    return '$value to damage';
  }

  @override
  String itemModifierSpeedBonus(String distance) {
    return '$distance of speed';
  }

  @override
  String itemModifierHitPointsMaxBonus(String value) {
    return '$value max HP';
  }

  @override
  String itemModifierInitiativeBonus(String value) {
    return '$value to initiative';
  }

  @override
  String itemModifierResourceMaxBonus(String value, String resource) {
    return '$value to the maximum uses of $resource';
  }

  @override
  String get itemModifierAnyResource => 'a resource';

  @override
  String get itemFactsRarity => 'Rarity';

  @override
  String get itemFactsAttunement => 'Attunement';

  @override
  String get itemFactsAttunementRequired => 'Required';

  @override
  String get itemFactsWeight => 'Weight';

  @override
  String get itemFactsDamage => 'Damage';

  @override
  String get itemFactsVersatile => 'Versatile';

  @override
  String get itemFactsRange => 'Range';

  @override
  String get itemFactsProperties => 'Properties';

  @override
  String get itemFactsArmorClass => 'Armor class';

  @override
  String get itemFactsMinStrength => 'Minimum strength';

  @override
  String get itemFactsStealth => 'Stealth';

  @override
  String get itemFactsStealthDisadvantage => 'Disadvantage';

  @override
  String itemFactsArmorDex(int base) {
    return '$base + Dex mod.';
  }

  @override
  String itemFactsArmorDexMax(int base, int max) {
    return '$base + Dex mod. (max. $max)';
  }

  @override
  String get itemExtrasAttunement => 'Attunement';

  @override
  String itemExtrasArmorClass(int value) {
    return 'AC $value';
  }

  @override
  String catalogFormatExpandedList(String subclass) {
    return 'Expanded list: $subclass';
  }

  @override
  String classPanelsGroupTitle(String name, int level) {
    return '$name (level $level)';
  }

  @override
  String concentrationWho(String name) {
    return '$name: ';
  }

  @override
  String concentrationLost(String spell) {
    return 'You lose concentration on $spell.';
  }

  @override
  String get concentrationTitle => 'Concentration';

  @override
  String concentrationTitleOf(String name) {
    return '$name\'s concentration';
  }

  @override
  String concentrationSavePrompt(int dc, String spell) {
    return 'Did you pass the Constitution save (DC $dc)?\nYou are concentrating on $spell.';
  }

  @override
  String get concentrationSaveRoll => 'Roll save';

  @override
  String get concentrationNo => 'No';

  @override
  String get concentrationYes => 'Yes';

  @override
  String concentrationSaveLabel(int dc) {
    return 'Constitution save (DC $dc)';
  }

  @override
  String concentrationHeld(int total, int dc, String spell) {
    return '$total against DC $dc: you keep concentrating on $spell.';
  }

  @override
  String get concentrationReplaceTitle => 'Change concentration';

  @override
  String concentrationReplaceBody(String name) {
    return 'You will stop concentrating on $name.';
  }

  @override
  String get concentrationCancel => 'Cancel';

  @override
  String get concentrationContinue => 'Continue';

  @override
  String get recoveryArcane => 'Arcane Recovery';

  @override
  String get recoveryNatural => 'Natural Recovery';

  @override
  String recoveryReminderPrompt(String label) {
    return 'Use $label?';
  }

  @override
  String get recoveryReminderUse => 'Use';

  @override
  String recoveryReminderApplied(String label) {
    return '$label applied.';
  }

  @override
  String slotTriggerRoll(String dice) {
    return 'Roll $dice';
  }

  @override
  String slotTriggerOpenTable(String table) {
    return 'Roll on $table';
  }

  @override
  String slotTriggerRestore(String name) {
    return 'Recover $name';
  }

  @override
  String slotTriggerRestored(String name) {
    return '$name: use recovered.';
  }

  @override
  String get slotTriggerDismiss => 'Close';

  @override
  String get combatOffline => 'No connection. Nothing was changed.';

  @override
  String numberPromptMinOnly(int min) {
    return 'Enter a number from $min up.';
  }

  @override
  String numberPromptRange(int min, int max) {
    return 'Enter a number between $min and $max.';
  }

  @override
  String get numberPromptCancel => 'Cancel';

  @override
  String get numberPromptConfirm => 'OK';

  @override
  String get featureInfoTooltip => 'View feature';

  @override
  String get combatRowsViewMore => 'View more';

  @override
  String get combatRowsNoDescription => 'No description.';

  @override
  String combatUndoChangedSince(String name) {
    return '$name has changed since: it cannot be undone.';
  }

  @override
  String combatUndoDone(String message) {
    return 'Undone: $message.';
  }

  @override
  String get combatUndoAction => 'Undo';

  @override
  String combatUndoDamage(int amount, String name) {
    return '−$amount HP to $name';
  }

  @override
  String combatUndoHeal(int amount, String name) {
    return '+$amount HP to $name';
  }

  @override
  String combatUndoTemporary(String change, int amount, String name) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'gain': '+$amount temporary HP to $name',
      'other': '−$amount temporary HP to $name',
    });
    return '$_temp0';
  }

  @override
  String get combatStatusConditions => 'Conditions';

  @override
  String get combatStatusTitle => 'Status';

  @override
  String get combatStatusArmorClass => 'Armor Class';

  @override
  String get combatStatusInitiative => 'Initiative';

  @override
  String get combatStatusRollInitiative => 'Roll initiative';

  @override
  String get combatStatusSpeed => 'Speed';

  @override
  String get combatStatusPassivePerception => 'Passive Perception';

  @override
  String get combatStatusProficiencyBonus => 'Proficiency bonus';

  @override
  String get combatStatusInspiration => 'Inspiration';

  @override
  String get combatStatusInspirationRemove => 'Remove an inspiration point';

  @override
  String get combatStatusInspirationGive => 'Give an inspiration point';

  @override
  String get combatStatusInspirationSpend => 'Spend: advantage';

  @override
  String get combatStatusInspirationSpent =>
      'Inspiration spent: your next roll has advantage.';

  @override
  String get attacksTitle => 'Attacks';

  @override
  String get attacksHoldHint =>
      'Long press \"Roll attack\" for advantage or disadvantage.';

  @override
  String attacksRollLabel(String name) {
    return 'Attack: $name';
  }

  @override
  String attacksRollLabelPower(String name, String power) {
    return 'Attack: $name ($power)';
  }

  @override
  String get attacksModeNormal => 'Normal';

  @override
  String get attacksModeAdvantage => 'With advantage';

  @override
  String get attacksModeDisadvantage => 'With disadvantage';

  @override
  String attacksRange(String range) {
    return 'Range $range';
  }

  @override
  String get attacksRollAttack => 'Roll attack';

  @override
  String attacksDamageTitle(String name) {
    return 'Damage: $name';
  }

  @override
  String get attacksNoDamage => 'No damage';

  @override
  String attacksNaturalWeapon(String notes) {
    return 'Natural weapon · $notes';
  }

  @override
  String attacksCriticalRange(int range) {
    return 'Critical on $range-20';
  }

  @override
  String attacksPowerTooltip(String source, int penalty, int bonus) {
    return '$source: −$penalty to attack, +$bonus to damage';
  }

  @override
  String attacksVersatile(String dice) {
    return 'Versatile ($dice)';
  }

  @override
  String get attacksCritical => 'Critical';

  @override
  String attacksDamageLabel(String mode, String name, String power) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'critical': 'Damage: $name (critical)',
      'both': 'Damage: $name (critical) ($power)',
      'power': 'Damage: $name ($power)',
      'other': 'Damage: $name',
    });
    return '$_temp0';
  }

  @override
  String get attacksRollDamage => 'Roll damage';

  @override
  String companionCount(int count, int max) {
    return '$count of $max companions';
  }

  @override
  String companionBudgetMax(String value) {
    return 'Total max. CR $value';
  }

  @override
  String get companionAdd => 'Add companion';

  @override
  String get companionAnimalTitle => 'Animal companion';

  @override
  String get companionTitle => 'Companion';

  @override
  String companionPickBeast(String feature, String filter) {
    return '$feature: choose a beast ($filter).';
  }

  @override
  String companionPickCreature(String feature) {
    return '$feature: choose a creature from the list.';
  }

  @override
  String get companionChoose => 'Choose companion';

  @override
  String companionJoined(String name) {
    return '$name joins the party.';
  }

  @override
  String get companionSentToDm => 'Sent to the DM for approval';

  @override
  String companionNowYours(String name) {
    return '$name is now your companion.';
  }

  @override
  String get companionRetry => 'Retry';

  @override
  String companionBeastsOf(String filter) {
    return 'Beasts: $filter.';
  }

  @override
  String get companionNoBeasts => 'No beasts match the filter.';

  @override
  String companionCr(String value) {
    return 'CR $value';
  }

  @override
  String companionAc(int value) {
    return 'AC $value';
  }

  @override
  String companionHp(int value) {
    return '$value HP';
  }

  @override
  String companionBudgetLeft(String value) {
    return 'CR available: $value.';
  }

  @override
  String get companionNameTitle => 'Companion name';

  @override
  String companionNameTitleOf(String beast) {
    return 'Your $beast';
  }

  @override
  String get companionNameLabel => 'Name';

  @override
  String get companionCancel => 'Cancel';

  @override
  String get companionSave => 'Save';

  @override
  String get companionAmountInvalid => 'Enter an amount greater than 0.';

  @override
  String get companionRenamed => 'Companion renamed.';

  @override
  String get companionRemoveTitle => 'Remove companion';

  @override
  String companionRemoveBody(String companion, String name) {
    return '$companion stops accompanying $name.';
  }

  @override
  String get companionRemove => 'Remove';

  @override
  String get companionRemoved => 'Companion removed.';

  @override
  String companionCardTitle(String name) {
    return 'Companion: $name';
  }

  @override
  String get companionOptions => 'Companion options';

  @override
  String get companionRename => 'Rename';

  @override
  String get companionChangeBeast => 'Change beast';

  @override
  String get companionChangeCreature => 'Change creature';

  @override
  String get companionBeastMissing => 'The beast is no longer in the catalog.';

  @override
  String companionMaxHp(String name) {
    return '$name\'s maximum HP';
  }

  @override
  String get companionDamage => 'Damage the companion';

  @override
  String get companionAmount => 'Damage / healing';

  @override
  String get companionHeal => 'Heal the companion';

  @override
  String get companionAcShort => 'AC';

  @override
  String companionAcOf(String name) {
    return '$name\'s AC';
  }

  @override
  String get companionPassivePerception => 'Passive Perception';

  @override
  String get companionSaves => 'Saving throws';

  @override
  String companionSaveOf(String ability) {
    return '$ability save';
  }

  @override
  String get companionSkills => 'Skills';

  @override
  String get companionActions => 'Actions';

  @override
  String get companionLevelFeatures => 'Improvements by level';

  @override
  String companionLevelFeature(int level) {
    return 'Level $level';
  }

  @override
  String companionAttackOf(String name) {
    return '$name: attack';
  }

  @override
  String companionDamageText(String value) {
    return 'damage $value';
  }

  @override
  String companionDamageBonusOf(String name) {
    return '$name: damage bonus';
  }

  @override
  String get restShortDone => 'Short rest completed.';

  @override
  String get restLongTitle => 'Long rest';

  @override
  String restLongMessage(String variant, String source) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'all': 'Hit points, spell slots and the resources that recharge on a long rest will be recovered, and all hit dice.',
      'source':
          'Hit points, spell slots and the resources that recharge on a long rest will be recovered, and all hit dice ($source).',
      'other': 'Hit points, spell slots and the resources that recharge on a long rest will be recovered.',
    });
    return '$_temp0';
  }

  @override
  String get restConfirm => 'Rest';

  @override
  String get restLongDone => 'Long rest completed.';

  @override
  String get restRequestShortSent => 'Short rest request sent to the DM.';

  @override
  String get restRequestLongTitle => 'Request a long rest';

  @override
  String restRequestLongMessage(String amount) {
    String _temp0 = intl.Intl.selectLogic(amount, {
      'all': 'The DM will receive the request. Once approved, hit points, spell slots, long rest resources and all hit dice will be recovered.',
      'other': 'The DM will receive the request. Once approved, hit points, spell slots, long rest resources and half of the hit dice will be recovered.',
    });
    return '$_temp0';
  }

  @override
  String get restRequestConfirm => 'Request';

  @override
  String get restRequestLongSent => 'Long rest request sent to the DM.';

  @override
  String get restRequestCancelled => 'Rest request cancelled.';

  @override
  String get restApproved => 'Rest approved';

  @override
  String get restNoLongerPending => 'The rest request is no longer pending.';

  @override
  String get restTitle => 'Rests';

  @override
  String get restShort => 'Short rest';

  @override
  String get restLong => 'Long rest';

  @override
  String get restRequestShort => 'Request short rest';

  @override
  String get restRequestLong => 'Request long rest';

  @override
  String restWaitingForDm(String description) {
    return 'Waiting for the DM · $description';
  }

  @override
  String get restCancel => 'Cancel';

  @override
  String get restNoHitDice => 'This character has no hit dice.';

  @override
  String restHitDiceLine(String className, int die, int remaining, int total) {
    return '$className (d$die)\n$remaining of $total left';
  }

  @override
  String get restLess => 'Less';

  @override
  String get restMore => 'More';

  @override
  String get restRequestSheetPrompt =>
      'How many hit dice do you want to spend to recover hit points?';

  @override
  String get restRequestNoHitDice =>
      'No hit dice: only short rest resources will recharge.';

  @override
  String restRequestHealing(String healing) {
    return 'Expected healing: $healing';
  }

  @override
  String get restRequestAfterApproval =>
      'The rest is applied when the DM approves it.';

  @override
  String get restRequestSheetConfirm => 'Request rest';

  @override
  String get restDialogPrompt =>
      'How many hit dice are spent to recover hit points?';

  @override
  String get combatSectionActions => 'Actions';

  @override
  String get combatSectionSpells => 'Spells';

  @override
  String get combatSectionResources => 'Resources';

  @override
  String get combatSectionStatus => 'Status';

  @override
  String get combatSectionMore => 'More';

  @override
  String get combatViewConditions => 'Conditions';

  @override
  String get resourcesNoPactSlots => 'No pact slots left.';

  @override
  String resourcesNoSlotsLevel(int level) {
    return 'No level $level slots left.';
  }

  @override
  String resourcesSlotsAvailable(String label, int available, int max) {
    return '$label: $available of $max available';
  }

  @override
  String get resourcesSlotsTitle => 'Spell slots';

  @override
  String resourcesSlotLevel(int level) {
    return 'Level $level';
  }

  @override
  String resourcesPactLevel(int level) {
    return 'Pact (lvl. $level)';
  }

  @override
  String get resourcesPact => 'Pact';

  @override
  String get resourcesPactRecovery => 'They recover with a short or long rest.';

  @override
  String get resourcesSlotsHintDesktop =>
      'Click to spend a slot; right click to recover it.';

  @override
  String get resourcesSlotsHintTouch =>
      'Tap to spend a slot; long press to recover it.';

  @override
  String get resourcesInitiativeDone =>
      'Resources recovered on rolling initiative.';

  @override
  String get resourcesInitiative => 'Recover on rolling initiative';

  @override
  String get resourcesTitle => 'Resources';

  @override
  String get resourcesBetweenTurns => 'Between turns';

  @override
  String get resourceTimingOutOfTurn =>
      'Spent at the end of another creature\'s turn';

  @override
  String get resourceTimingReaction => 'Reaction';

  @override
  String get resourceAllowsOwnAction => 'Own action';

  @override
  String get resourceAllowsAllyAction => 'Ally\'s action';

  @override
  String get resourcesNoDescription => 'No description.';

  @override
  String resourcesNoUses(String name) {
    return 'No uses of $name left.';
  }

  @override
  String resourcesRechargeTitle(String name) {
    return 'Recharge of $name';
  }

  @override
  String resourcesRechargeLabel(String dice, int min) {
    return 'Result of the $dice (recovers on $min or more)';
  }

  @override
  String resourcesRecharged(String name) {
    return '$name recharges.';
  }

  @override
  String resourcesNotRecharged(String name) {
    return '$name does not recharge this time.';
  }

  @override
  String get resourcesPointsLeft => 'Points left';

  @override
  String get resourcesViewOrigin => 'View origin';

  @override
  String resourcesAvailable(String name, int available, int max) {
    return '$name: $available of $max';
  }

  @override
  String get resourcesSpendOne => 'Spend 1';

  @override
  String get resourcesRestoreOne => 'Recover 1';

  @override
  String get resourcesUse => 'Use';

  @override
  String resourcesMaximum(int max) {
    return 'Maximum $max';
  }

  @override
  String get resourcesRollsPending => 'Rolls waiting to be noted';

  @override
  String resourcesRolls(String rolls) {
    return 'Rolls: $rolls';
  }

  @override
  String resourcesRollDie(String dice) {
    return 'Roll $dice';
  }

  @override
  String get resourcesSpend => 'Spend';

  @override
  String get resourcesSpentFromPanel => 'Spent from the class panel';

  @override
  String resourcesSpendTitle(String name) {
    return 'Spend $name';
  }

  @override
  String resourcesSpendAmount(int max) {
    return 'Points to spend (1 to $max)';
  }

  @override
  String get resourcesSpendHit => 'Hit';

  @override
  String get resourcesSpendMiss => 'Miss';

  @override
  String get resourcesSpendCancel => 'Cancel';

  @override
  String resourcesMissKept(String name) {
    return 'Miss: $name keeps its points.';
  }

  @override
  String get resourcesRegainHalf => 'recovers half';

  @override
  String resourcesRegainAmount(String amount) {
    return 'recovers $amount';
  }

  @override
  String resourcesRechargeRoll(String roll) {
    return 'Roll recharge ($roll)';
  }

  @override
  String get resourcesItemGone => 'The item is no longer in the inventory.';

  @override
  String resourcesUsed(String name) {
    return 'Used: $name.';
  }

  @override
  String get resourcesConsumables => 'Quick consumables';

  @override
  String resourcesQuantity(int quantity) {
    return 'Quantity: $quantity';
  }

  @override
  String resourcesQuantityCharges(int quantity, int charges) {
    return 'Quantity: $quantity · Charges: $charges';
  }

  @override
  String get spellsTitle => 'Spells';

  @override
  String get spellsShow => 'Show';

  @override
  String get spellsPrepare => 'Prepare spells';

  @override
  String get spellsCantrips => 'Cantrips';

  @override
  String spellsLevel(int level) {
    return 'Level $level';
  }

  @override
  String get spellsLoading => 'Loading spells…';

  @override
  String spellsAttackLabel(String name) {
    return 'Attack: $name';
  }

  @override
  String spellsDamageLabel(String mode, String name, int level) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'critical': 'Damage: $name (critical)',
      'both': 'Damage: $name (level $level) (critical)',
      'level': 'Damage: $name (level $level)',
      'other': 'Damage: $name',
    });
    return '$_temp0';
  }

  @override
  String spellsHealLabel(String mode, String name, int level) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'level': 'Healing: $name (level $level)',
      'other': 'Healing: $name',
    });
    return '$_temp0';
  }

  @override
  String get spellsCostCantrip => 'Cantrip';

  @override
  String get spellsCostAtWill => 'At will';

  @override
  String spellsCostUse(int count, String recharge) {
    return '$count/$recharge';
  }

  @override
  String get spellsCostRitual => 'Ritual';

  @override
  String spellsCostHitPoints(int cost) {
    return '$cost HP';
  }

  @override
  String spellsCostSlot(int level) {
    return 'Level $level slot';
  }

  @override
  String spellsNoSlots(int level) {
    return 'No level $level slots left.';
  }

  @override
  String spellsCastUse(String name, int left) {
    return 'Use of $name spent ($left left)';
  }

  @override
  String spellsCastHitPoints(String name, int level, int lost) {
    return '$name cast at level $level: you lose $lost HP';
  }

  @override
  String spellsCastRitual(String name) {
    return '$name cast as a ritual (10 minutes more)';
  }

  @override
  String spellsCastAtWill(String name) {
    return '$name cast at will';
  }

  @override
  String spellsCastCantrip(String name) {
    return '$name cast';
  }

  @override
  String spellsCastSlot(int level) {
    return 'Level $level slot spent';
  }

  @override
  String spellsCastSlotNamed(int level, String name) {
    return 'Level $level slot spent: $name';
  }

  @override
  String spellsCastConcentrating(String message, String name) {
    return '$message. Concentrating on $name.';
  }

  @override
  String spellsCastDone(String message) {
    return '$message.';
  }

  @override
  String spellsConcentrating(String name) {
    return 'Concentrating on $name.';
  }

  @override
  String get spellsAttackRanged => 'Ranged attack';

  @override
  String get spellsAttackMelee => 'Melee attack';

  @override
  String get spellsAttack => 'Attack';

  @override
  String spellsAttackSpell(String name) {
    return 'Spell attack: $name';
  }

  @override
  String spellsSaveOf(String ability) {
    return '$ability save';
  }

  @override
  String get spellsSave => 'Save';

  @override
  String spellsSaveDcTitle(String name) {
    return 'Save DC: $name';
  }

  @override
  String spellsSaveDcAbility(int dc, String ability) {
    return 'DC $dc ($ability)';
  }

  @override
  String spellsSaveDc(int dc) {
    return 'DC $dc';
  }

  @override
  String get spellsDamage => 'Damage';

  @override
  String spellsDamageTitle(String name) {
    return 'Damage: $name';
  }

  @override
  String spellsTableCharacterLevel(int level, String dice) {
    return 'Spell table at character level $level: $dice';
  }

  @override
  String spellsTableLevel(int level, String dice) {
    return 'Spell table at level $level: $dice';
  }

  @override
  String spellsCriticalDoubled(String damage) {
    return 'Critical: doubled dice ($damage)';
  }

  @override
  String get spellsNoAbilityModifier => 'No ability modifier';

  @override
  String get spellsHeal => 'Heals';

  @override
  String spellsHealTitle(String name) {
    return 'Healing: $name';
  }

  @override
  String get spellsAbilityModifier => 'Ability modifier';

  @override
  String spellsAbilityModifierOf(String ability) {
    return '$ability modifier';
  }

  @override
  String get spellsConcentrated => 'Concentrating';

  @override
  String get spellsConcentrate => 'Concentrate';

  @override
  String spellsNoUsesUntil(String recharge) {
    return 'No uses until $recharge';
  }

  @override
  String get spellsCastAsRitual => 'Cast as ritual';

  @override
  String get spellsCast => 'Cast';

  @override
  String get spellsNotPrepared => 'Not prepared';

  @override
  String get spellsConcentration => 'Concentration';

  @override
  String get spellsRitual => 'Ritual';

  @override
  String spellsHitPointCost(int level, int cost) {
    return 'No slots: casting it at level $level costs $cost HP.';
  }

  @override
  String get spellsCastAtLevel => 'Cast at level';

  @override
  String get spellsRollAttack => 'Roll attack';

  @override
  String get spellsCritical => 'Critical';

  @override
  String get spellsRollDamage => 'Roll damage';

  @override
  String get spellsRollHeal => 'Roll healing';

  @override
  String get spellsAsRitual => 'As ritual';

  @override
  String get vitalsNoChanges => 'No changes to save.';

  @override
  String get vitalsSentToDm => 'Sent to the DM for approval';

  @override
  String get vitalsMaxReset => 'Maximum HP: back to the calculation.';

  @override
  String get vitalsMaxUpdated => 'Maximum HP updated.';

  @override
  String get vitalsAmountInvalid => 'Enter an amount greater than 0.';

  @override
  String get vitalsTemporary => 'Temporary HP';

  @override
  String get vitalsHpShort => 'HP';

  @override
  String vitalsHpSemantics(int current, int max) {
    return '$current of $max hit points';
  }

  @override
  String get vitalsAddTemporary => 'Add temporary HP';

  @override
  String vitalsTempShort(int amount) {
    return '+$amount temp';
  }

  @override
  String vitalsTemporaryValue(int amount) {
    return 'Temporary HP: $amount';
  }

  @override
  String get vitalsTempAdd => '+ temp';

  @override
  String get vitalsDamage => 'Damage';

  @override
  String get vitalsAmount => 'Amount';

  @override
  String get vitalsHeal => 'Heal';

  @override
  String get vitalsBarLabel => 'HP bar';

  @override
  String vitalsBarValue(int current, int max) {
    return '$current of $max';
  }

  @override
  String get vitalsMaxRange => 'Enter a number between 1 and 999.';

  @override
  String get vitalsMaxTitle => 'Maximum HP';

  @override
  String get vitalsMaxOverridden =>
      'Value set by hand. \"Back to the calculation\" uses the one from class and level.';

  @override
  String get vitalsMaxManual =>
      'Set a value by hand instead of the calculated one.';

  @override
  String get vitalsCancel => 'Cancel';

  @override
  String get vitalsMaxResetButton => 'Back to the calculation';

  @override
  String get vitalsSave => 'Save';

  @override
  String get vitalsDeathSuccesses => 'Successes';

  @override
  String get vitalsDeathFailures => 'Failures';

  @override
  String get vitalsDeathRoll => 'Roll';

  @override
  String get vitalsDeathSaveLabel => 'Death saving throw';

  @override
  String get vitalsDeathNote => 'Note your death saving throw';

  @override
  String get vitalsDead => 'Dead';

  @override
  String get vitalsDeadNote =>
      'Healing does not bring them back: only the DM can return them to life.';

  @override
  String get vitalsRevive => 'Return to life';

  @override
  String vitalsRevived(String name) {
    return '$name is back to life.';
  }

  @override
  String vitalsDeathFailuresToDie(int count, String source) {
    return 'You die with $count failures ($source).';
  }

  @override
  String get vitalsNoStates => 'No states';

  @override
  String get vitalsState => 'State';

  @override
  String vitalsConditionAdded(String title) {
    return '$title added';
  }

  @override
  String get vitalsExhaustionTitle => 'Exhaustion level';

  @override
  String vitalsExhaustionCurrent(int level) {
    return 'Level $level (current)';
  }

  @override
  String vitalsExhaustionOption(int level) {
    return 'Level $level';
  }

  @override
  String vitalsExhaustionSet(String title, int level) {
    return '$title: level $level';
  }

  @override
  String vitalsConditionRemoved(String title) {
    return '$title removed';
  }

  @override
  String get vitalsRemove => 'Remove';

  @override
  String get vitalsConcentrationLost => 'Concentration lost';

  @override
  String get vitalsCondition => 'Condition';

  @override
  String get vitalsAdd => 'Add';

  @override
  String get vitalsAddCondition => 'Add condition';

  @override
  String get conditionPickerLoadFailed =>
      'The list of conditions could not be loaded.';

  @override
  String get conditionPickerRetry => 'Retry';

  @override
  String get conditionPickerNone => 'There are no more conditions available.';

  @override
  String get conditionPickerDescription => 'View description';

  @override
  String get conditionPickerTitle => 'Add condition';

  @override
  String get conditionPickerCancel => 'Cancel';

  @override
  String get skillRollsNormal => 'Normal';

  @override
  String get skillRollsAdvantage => 'With advantage';

  @override
  String get skillRollsDisadvantage => 'With disadvantage';

  @override
  String pointBuyRemaining(int remaining, int budget) {
    return 'Points left: $remaining / $budget';
  }

  @override
  String get pointBuySubtract => 'Subtract';

  @override
  String get pointBuyAdd => 'Add';

  @override
  String get pointBuyCancel => 'Cancel';

  @override
  String get pointBuyApply => 'Apply';

  @override
  String get restRollsTitle => 'Roll your dice';

  @override
  String get restRollsHeading => 'Rest rolls';

  @override
  String get restRollsSubtitle =>
      'Roll the dice at the table and type each result, or use the virtual die.';

  @override
  String get restRollsNone => 'There are no pending rolls.';

  @override
  String restRollsInstruction(int count, String dice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Roll $count $dice.',
      one: 'Roll 1 $dice.',
    );
    return '$_temp0';
  }

  @override
  String restRollsFieldLabel(int index, int sides) {
    return 'Roll $index (1 to $sides)';
  }

  @override
  String restRollsFieldError(int sides) {
    return 'Enter a number from 1 to $sides';
  }

  @override
  String restRollsDiceLabel(String name, int index) {
    return '$name: roll $index';
  }

  @override
  String get restRollsSave => 'Save rolls';

  @override
  String get retrainingTitle => 'Change improvements and feats';

  @override
  String get retrainingRetry => 'Retry';

  @override
  String get retrainingEmpty =>
      'You have not chosen any ability score improvement or feat when leveling up yet.';

  @override
  String retrainingCurrentFeat(String name) {
    return 'Feat: $name';
  }

  @override
  String retrainingCurrentFeatAbility(String name, String ability) {
    return 'Feat: $name (+1 $ability)';
  }

  @override
  String retrainingCurrentAsi(int amount, String ability) {
    return '+$amount $ability';
  }

  @override
  String retrainingLevelHeading(int level, String className) {
    return 'Level $level of $className';
  }

  @override
  String get retrainingCancel => 'Cancel';

  @override
  String get retrainingChange => 'Change';

  @override
  String get retrainingKindAbility => 'Ability score improvement';

  @override
  String get retrainingKindFeat => 'Feat';

  @override
  String retrainingSpread(int points, int left) {
    return 'Spread $points points ($left left).';
  }

  @override
  String retrainingFeatRaises(String name, int amount) {
    return '$name raises +$amount to:';
  }

  @override
  String get retrainingSave => 'Save change';

  @override
  String get retrainingRemovePoint => 'Remove a point';

  @override
  String get retrainingAddPoint => 'Add a point';

  @override
  String get retrainingSentToDm => 'Sent to the DM for approval';

  @override
  String get retrainingSaved => 'Change saved.';

  @override
  String get invalidChoicesTitle => 'Replace what you no longer meet';

  @override
  String get invalidChoicesRetry => 'Retry';

  @override
  String invalidChoicesIntro(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'packAll': 'The DM has disabled the content pack of the following. Choose another option for each one.',
      'packSome': 'You no longer meet the requirements of the following or it belongs to a pack disabled in the campaign. Choose another option for each one.',
      'content': 'A new version of a content pack removed or changed some of the following. Choose another option for each one.',
      'linked': 'A choice that others depend on changed. Choose again the ones that no longer fit under the new answer.',
      'other': 'Your ability scores have changed and you no longer meet the requirements of the following. Choose another option for each one.',
    });
    return '$_temp0';
  }

  @override
  String get invalidChoicesConfirm => 'Replace';

  @override
  String get invalidChoicesNoValid =>
      'There is no valid option: it will be removed without a replacement.';

  @override
  String invalidChoicesFeatRaises(String name, int amount) {
    return '$name raises +$amount to:';
  }

  @override
  String get proficienciesArmor => 'Armor';

  @override
  String get proficienciesWeapons => 'Weapons';

  @override
  String get proficienciesTools => 'Tools';

  @override
  String get proficienciesLanguages => 'Languages';

  @override
  String get proficienciesSourceManual => 'added by hand';

  @override
  String get proficienciesExpertise => 'Expertise';

  @override
  String get proficienciesProficient => 'Proficient';

  @override
  String proficienciesOrigin(String origin) {
    return 'Source: $origin';
  }

  @override
  String get proficienciesInInventory => 'In the inventory';

  @override
  String get proficienciesNotCarried => 'You do not have it';

  @override
  String get proficienciesViewDescription => 'View description';

  @override
  String get proficienciesKindTool => 'Tool';

  @override
  String get proficienciesKindLanguage => 'Language';

  @override
  String get spellPickerTitle => 'Add spells';

  @override
  String get spellPickerDone => 'Done';

  @override
  String spellPickerAdd(int count) {
    return 'Add ($count)';
  }

  @override
  String spellPickerAddLimited(int count, int limit) {
    return 'Add ($count/$limit)';
  }

  @override
  String spellPickerLimit(int limit) {
    return 'At most $limit more.';
  }

  @override
  String get spellPickerClass => 'Class';

  @override
  String get spellPickerSearch => 'Search spell';

  @override
  String get spellPickerLevel => 'Level';

  @override
  String get spellPickerAllLevels => 'All levels';

  @override
  String get spellPickerRetry => 'Retry';

  @override
  String get spellPickerNoMatch => 'No spell matches the search.';

  @override
  String get spellPickerConcentration => 'Concentration';

  @override
  String get prepareSpellsTitle => 'Prepare your spells';

  @override
  String get prepareSpellsRetry => 'Retry';

  @override
  String get prepareSpellsNone => 'This character does not prepare spells.';

  @override
  String get prepareSpellsKeep => 'Keep yesterday\'s';

  @override
  String get prepareSpellsConfirm => 'Prepare';

  @override
  String prepareSpellsCounter(int count, int max) {
    return '$count of $max';
  }

  @override
  String get prepareSpellsAlways => 'Always prepared';

  @override
  String get prepareSpellsSearch => 'Search spell';

  @override
  String get prepareSpellsNoMatch => 'No spell matches.';

  @override
  String get prepareSpellsConcentration => 'Concentration';

  @override
  String get prepareSpellsRitual => 'Ritual';

  @override
  String get originChoicesSourceSubrace => 'Subrace';

  @override
  String get originChoicesSourceBackground => 'Background';

  @override
  String get originChoicesSourceCampaign => 'Campaign';

  @override
  String get originChoicesSourceClass => 'Class · level 1';

  @override
  String get originChoicesSourceRace => 'Race';

  @override
  String originChoicesLanguage(int number) {
    return 'Language $number';
  }

  @override
  String originChoicesTool(int number) {
    return 'Tool $number';
  }

  @override
  String originChoicesValue(int number) {
    return 'Value $number';
  }

  @override
  String originChoicesResistance(String type) {
    return 'Damage resistance: $type.';
  }

  @override
  String originChoicesOptional(String source) {
    return '$source · optional';
  }

  @override
  String originChoicesCount(int count, int choose) {
    return '$count of $choose';
  }

  @override
  String get originChoicesSearch => 'Search';

  @override
  String get originChoicesNoOptions => 'There are no options available.';

  @override
  String get originChoicesNoMatch => 'No option matches.';

  @override
  String originChoicesFeatRaises(String name, int amount) {
    return '$name raises +$amount to:';
  }

  @override
  String originChoicesRemovedSaves(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'With $name you lose proficiency in $count saving throws:',
      one: 'With $name you lose proficiency in 1 saving throw:',
    );
    return '$_temp0';
  }

  @override
  String originChoicesSkillsFewer(String name, int count) {
    return '$name: you choose $count fewer class skill(s)';
  }

  @override
  String originChoicesSkillsMore(String name, int count) {
    return '$name: you choose $count more class skill(s)';
  }

  @override
  String get itemEnhancementsTitle => 'Item enhancements';

  @override
  String itemEnhancementsLimit(String feature, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$feature: up to $count enhancements per item.',
      one: '$feature: up to 1 enhancement per item.',
    );
    return '$_temp0';
  }

  @override
  String get itemEnhancementsEnhance => 'Enhance item';

  @override
  String get itemEnhancementsGrafts => 'Grafts';

  @override
  String itemEnhancementsGraft(String name, String slot, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'equipped': '$name · $slot · equipped',
      'other': '$name · $slot',
    });
    return '$_temp0';
  }

  @override
  String get itemEnhancementsGraftRule => 'Only one graft equipped per slot.';

  @override
  String get itemEnhancementsNothing =>
      'You have no weapons, armor or shields to enhance.';

  @override
  String get itemEnhancementsWhich => 'Which item do you enhance?';

  @override
  String get itemEnhancementsSentToDm => 'Sent to the DM for approval';

  @override
  String itemEnhancementsSaved(String item) {
    return 'Enhancements of $item saved.';
  }

  @override
  String get itemEnhancementsAttack => 'Attack';

  @override
  String get itemEnhancementsDamageLabel => 'Damage';

  @override
  String get itemEnhancementsArmorClass => 'AC';

  @override
  String get itemEnhancementsChange => 'Change enhancements';

  @override
  String itemEnhancementsDamage(String value) {
    return 'Damage $value';
  }

  @override
  String itemEnhancementsProperties(String list) {
    return 'Properties: $list';
  }

  @override
  String itemEnhancementsBreakdownTitle(String label, String item) {
    return '$label of $item';
  }

  @override
  String itemEnhancementsRequires(String names) {
    return 'Requires $names';
  }

  @override
  String itemEnhancementsDialogTitle(String item) {
    return 'Enhancements of $item';
  }

  @override
  String itemEnhancementsCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String itemEnhancementsLevel(int level) {
    return 'Level $level';
  }

  @override
  String get itemEnhancementsCancel => 'Cancel';

  @override
  String get itemEnhancementsSave => 'Save';

  @override
  String get sheetOverrideTooltip => 'Value changed manually';

  @override
  String get sheetExpertise => 'Expertise';

  @override
  String get sheetProficient => 'Proficient';

  @override
  String get sheetNotProficient => 'Not proficient';

  @override
  String sheetDcValue(int dc) {
    return 'DC $dc';
  }

  @override
  String sheetAbilityCheck(String ability) {
    return '$ability check';
  }

  @override
  String sheetSaveRoll(String ability) {
    return '$ability saving throw';
  }

  @override
  String get sheetSummaryAbilities => 'Abilities';

  @override
  String get sheetSummaryCombat => 'Combat';

  @override
  String get sheetSummaryArmorClass => 'AC';

  @override
  String get sheetSummaryInitiative => 'Initiative';

  @override
  String get sheetSummarySpeed => 'Speed';

  @override
  String get sheetSummaryMaxHp => 'Max HP';

  @override
  String get sheetSummaryPassivePerception => 'Passive Perception';

  @override
  String get sheetSummaryProficiency => 'Proficiency';

  @override
  String get sheetSummaryCurrentHp => 'Current HP';

  @override
  String get sheetSummaryTempHp => 'Temporary HP';

  @override
  String get sheetSummaryInspiration => 'Inspiration';

  @override
  String get sheetSummaryYes => 'Yes';

  @override
  String get sheetSummaryNo => 'No';

  @override
  String get sheetSummaryHeightWeight => 'Height and weight';

  @override
  String get sheetSummarySize => 'Size';

  @override
  String get sheetSummaryClassDc => 'Class DC';

  @override
  String get sheetSummaryCompanion => 'Animal companion';

  @override
  String get sheetSummarySaves => 'Saving throws';

  @override
  String get sheetSummaryItemEffects => 'Item effects';

  @override
  String get sheetDefensesTitle => 'Defenses';

  @override
  String get sheetDefensesResistances => 'Resistances';

  @override
  String get sheetDefensesImmunities => 'Immunities';

  @override
  String get sheetDefensesConditions => 'Condition immunities';

  @override
  String get sheetDefensesLostSaves => 'No saving throw proficiency';

  @override
  String get sheetDefensesLostSkills => 'No skill proficiency';

  @override
  String get sheetInvalidNoticePack => 'There are choices from a disabled pack';

  @override
  String get sheetInvalidNoticeRequirements =>
      'There are choices that no longer meet their requirements';

  @override
  String get sheetInvalidNoticeContent =>
      'There are choices whose content was removed or changed in a pack update';

  @override
  String get sheetInvalidNoticeReplace => 'Replace';

  @override
  String get sheetBreathTitle => 'Breath weapon';

  @override
  String sheetBreathDamage(String dice, String type) {
    return '$dice $type damage';
  }

  @override
  String sheetBreathSave(String ability) {
    return '$ability saving throw';
  }

  @override
  String sheetBreathDcTitle(String name) {
    return '$name DC';
  }

  @override
  String get sheetSkillsTitle => 'Skills';

  @override
  String get sheetSkillsHint =>
      'Tap to roll; long-press for advantage or disadvantage.';

  @override
  String get sheetSkillsPassives => 'Passives';

  @override
  String get sheetSkillsPerception => 'Perception';

  @override
  String get sheetSkillsInvestigation => 'Investigation';

  @override
  String get sheetSkillsInsight => 'Insight';

  @override
  String sheetSkillsPassiveTitle(String skill) {
    return 'Passive $skill';
  }

  @override
  String get sheetTraitsEmpty =>
      'Choose a race and a class in the editor to see their traits.';

  @override
  String get sheetTraitsRetry => 'Retry';

  @override
  String get sheetTraitsRacial => 'Racial traits';

  @override
  String get sheetTraitsRacialNone => 'No racial traits.';

  @override
  String get sheetFeatsTitle => 'Feats';

  @override
  String get sheetFeatsNone => 'No feats.';

  @override
  String get sheetFeatsOrigin => 'Race or background';

  @override
  String sheetFeatsClassLevel(String className, int level) {
    return '$className · level $level';
  }

  @override
  String sheetFeatsLevel(int level) {
    return 'Level $level';
  }

  @override
  String sheetFeatsAbility(String ability) {
    return '+1 $ability';
  }

  @override
  String sheetFeatsRequirement(String text) {
    return 'Requirement: $text';
  }

  @override
  String get sheetFeatsMissing => 'This feat is no longer in the catalog.';

  @override
  String sheetFeaturesUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not available yet',
      one: '1 not available yet',
    );
    return '$_temp0';
  }

  @override
  String sheetFeaturesClassTitle(String className, int level) {
    return '$className features (level $level)';
  }

  @override
  String get sheetFeaturesNone => 'No features available.';

  @override
  String sheetFeaturesLevel(int level) {
    return 'Level $level';
  }

  @override
  String sheetFeaturesSubclassLevel(String subclass, int level) {
    return '$subclass · level $level';
  }

  @override
  String get sheetSpellsSpell => 'Spell';

  @override
  String sheetSpellsUses(int left, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$left of $max uses per long rest',
      one: '$left of 1 use per long rest',
    );
    return '$_temp0';
  }

  @override
  String get sheetSpellsConcentration => 'Concentration';

  @override
  String get sheetSpellsSlots => 'Spell slots';

  @override
  String get sheetSpellsPact => 'Pact magic';

  @override
  String sheetSpellsSlotLevel(int level) {
    return 'Level $level';
  }

  @override
  String sheetSpellsSlotUsed(int used, int max) {
    return 'Used $used / $max';
  }

  @override
  String get sheetSpellsTitle => 'Spells';

  @override
  String get sheetSpellsNone => 'This character has no spells.';

  @override
  String get sheetSpellsRace => 'Race';

  @override
  String get sheetSpellsAlwaysPrepared => 'Always prepared';

  @override
  String get sheetSpellsPrepared => 'Prepared';

  @override
  String get sheetSpellsOther => 'Other';

  @override
  String get sheetSpellcastingDc => 'DC';

  @override
  String get sheetSpellcastingAttack => 'Attack';

  @override
  String get sheetSpellcastingCantripDc => 'Cantrip DC';

  @override
  String get sheetSpellcastingCantripAttack => 'Cantrip attack';

  @override
  String sheetSpellcastingDcTitle(String className) {
    return 'Spell DC ($className)';
  }

  @override
  String sheetSpellcastingAttackTitle(String className) {
    return 'Spell attack ($className)';
  }

  @override
  String sheetSpellcastingCantripDcTitle(String className) {
    return 'Cantrip DC ($className)';
  }

  @override
  String sheetSpellcastingCantripAttackTitle(String className) {
    return 'Cantrip attack ($className)';
  }

  @override
  String sheetSpellcastingCrit(int range) {
    return 'Critical on $range-20';
  }

  @override
  String sheetSpellcastingSaveAutoFail(int value) {
    return 'Saves fail on 1-$value';
  }

  @override
  String sheetSpellcastingPrepared(int count) {
    return 'Prepared max. $count';
  }

  @override
  String sheetSpellcastingKnown(int count) {
    return 'Known max. $count';
  }

  @override
  String sheetSpellcastingCantrips(int count) {
    return 'Cantrips max. $count';
  }

  @override
  String get sheetEditorTitle => 'Edit sheet';

  @override
  String get sheetEditorSave => 'Save';

  @override
  String get sheetEditorApprovalNotice =>
      'Changes to an active character are sent to the DM for approval.';

  @override
  String get sheetEditorIdentity => 'Identity';

  @override
  String get sheetEditorName => 'Name';

  @override
  String get sheetEditorNameRequired => 'Enter a name';

  @override
  String get sheetEditorHitPoints => 'Hit points';

  @override
  String get sheetEditorMoney => 'Money';

  @override
  String sheetEditorMoneyLabel(String coin) {
    return 'Money ($coin)';
  }

  @override
  String get sheetEditorMoneyInvalid => 'Enter a valid amount';

  @override
  String get sheetEditorNotesSection => 'Notes and story';

  @override
  String get sheetEditorNotes => 'Notes';

  @override
  String get sheetEditorBackstory => 'Character backstory';

  @override
  String get sheetEditorPersonality => 'Personality';

  @override
  String get sheetEditorTraits => 'Personality traits';

  @override
  String get sheetEditorIdeal => 'Ideal';

  @override
  String get sheetEditorBond => 'Bond';

  @override
  String get sheetEditorFlaw => 'Flaw';

  @override
  String get sheetEditorBackgroundDetail => 'Background detail';

  @override
  String sheetEditorMaxChars(int max) {
    return 'At most $max characters';
  }

  @override
  String get sheetEditorRace => 'Race';

  @override
  String get sheetEditorSubrace => 'Subrace';

  @override
  String get sheetEditorRacialBonuses => 'Apply racial bonuses';

  @override
  String get sheetEditorBackground => 'Background';

  @override
  String get sheetEditorAlignment => 'Alignment';

  @override
  String get sheetEditorLoading => 'Loading…';

  @override
  String get sheetEditorUnchosen => 'Not chosen';

  @override
  String get sheetEditorBaseScores => 'Base scores';

  @override
  String get sheetEditorScoreRange => '1 to 30';

  @override
  String get sheetEditorClasses => 'Classes';

  @override
  String get sheetEditorAddClass => 'Add class';

  @override
  String sheetEditorTotalLevel(int level) {
    return 'Total level: $level';
  }

  @override
  String get sheetEditorLevelHint =>
      'Raising the level from here does not ask for the features, feats, spells or hit points of the new level. For that, use \"Level up\" on the sheet.';

  @override
  String get sheetEditorClass => 'Class';

  @override
  String get sheetEditorLevel => 'Level';

  @override
  String get sheetEditorRemoveClass => 'Remove class';

  @override
  String get sheetEditorSubclass => 'Subclass';

  @override
  String get sheetEditorNoSubclass => 'No subclass';

  @override
  String get sheetEditorImprovements => 'Improvements and feats';

  @override
  String sheetEditorImprovementFeat(String name, String ability) {
    return '$name (+1 $ability)';
  }

  @override
  String sheetEditorImprovementAsi(int amount, String ability) {
    return '+$amount $ability';
  }

  @override
  String sheetEditorImprovementClass(String className, int level) {
    return '$className $level';
  }

  @override
  String sheetEditorImprovementLevel(int level) {
    return 'Level $level';
  }

  @override
  String sheetEditorImprovementLine(String where, String summary) {
    return '$where: $summary';
  }

  @override
  String get sheetEditorRetrain => 'Change improvements and feats';

  @override
  String get sheetEditorProficiencies => 'Proficiencies';

  @override
  String get sheetEditorSaves => 'Saving throws';

  @override
  String get sheetEditorSkills => 'Skills';

  @override
  String get sheetEditorExpertise => 'Expertise';

  @override
  String get sheetEditorSpells => 'Spells';

  @override
  String get sheetEditorNoSpells => 'No spells.';

  @override
  String get sheetEditorAlways => 'Always';

  @override
  String get sheetEditorPrepared => 'Prepared';

  @override
  String get sheetEditorNotPrepared => 'Not prepared';

  @override
  String get sheetEditorRemoveSpell => 'Remove spell';

  @override
  String get sheetEditorFindSpells => 'Find spells';

  @override
  String get sheetEditorAddCasterFirst =>
      'First add a class that casts spells.';

  @override
  String get sheetEditorHpMaxAdd => 'Set the maximum hit points';

  @override
  String get sheetEditorHpMax => 'Maximum hit points';

  @override
  String sheetEditorHpNow(int hp) {
    return 'Now: $hp';
  }

  @override
  String get sheetEditorHpInvalid => 'Enter a number greater than 0';

  @override
  String get sheetEditorOverrides => 'Modified values';

  @override
  String get sheetEditorOverridesHint =>
      'They replace the sheet\'s calculated value. The note explains why.';

  @override
  String get sheetEditorOverrideField => 'Field';

  @override
  String get sheetEditorOverrideRemove => 'Remove modified value';

  @override
  String get sheetEditorOverrideValue => 'Value';

  @override
  String get sheetEditorOverrideAbilityHint =>
      '1 Strength · 2 Dexterity · 3 Constitution · 4 Intelligence · 5 Wisdom · 6 Charisma';

  @override
  String get sheetEditorOverrideInt => 'Whole number';

  @override
  String get sheetEditorOverrideNote => 'Note (optional)';

  @override
  String get sheetEditorOverrideAdd => 'Add modified value';

  @override
  String get sheetEditorErrorClassMissing =>
      'Choose a class in every row or remove the empty row.';

  @override
  String get sheetEditorErrorClassRepeated => 'Do not repeat the same class.';

  @override
  String get sheetEditorErrorLevel => 'The total level cannot exceed 20.';

  @override
  String get sheetEditorErrorOverrideRepeated =>
      'Do not repeat the same modified value.';

  @override
  String get sheetEditorErrorManualHp =>
      'The manual hit point mode requires a modified value of \"Maximum hit points\".';

  @override
  String get sheetEditorNoChanges => 'There are no changes to save.';

  @override
  String get sheetEditorSaved => 'Sheet saved.';

  @override
  String get sheetEditorSentToDm => 'Sent to the DM for approval';

  @override
  String get dnd5eTabSummary => 'Summary';

  @override
  String get dnd5eTabSkills => 'Skills';

  @override
  String get dnd5eTabTraits => 'Traits';

  @override
  String get dnd5eTabSpells => 'Spells';

  @override
  String get dnd5eCompendiumTabSpells => 'Spells';

  @override
  String get dnd5eCompendiumTabItems => 'Items';

  @override
  String get dnd5eCompendiumTabClasses => 'Classes';

  @override
  String get dnd5eCompendiumTabRaces => 'Races';

  @override
  String get dnd5eCompendiumTabBeasts => 'Creatures';

  @override
  String get dnd5eCompendiumTabConditions => 'Conditions';

  @override
  String get dnd5eCompendiumTabRules => 'Rules';

  @override
  String get dnd5eCompendiumTabTables => 'Tables';

  @override
  String get dnd5eAttributionText =>
      'Content from the System Reference Document 5.1, under the Creative Commons Attribution 4.0 International license (CC-BY 4.0).';

  @override
  String get dnd5eAttributionLicenseTitle => 'CC-BY 4.0 license';

  @override
  String dnd5eLevelUpAction(int level) {
    return 'Level up to $level';
  }

  @override
  String get dnd5eTableIdleTitle => 'Combat and map';

  @override
  String get dnd5eNoticeRest => 'The DM has declared a rest';

  @override
  String get dnd5eItemFilterSimple => 'Simple';

  @override
  String get dnd5eItemFilterMartial => 'Martial';

  @override
  String get dnd5eItemFilterLight => 'Light';

  @override
  String get dnd5eItemFilterMedium => 'Medium';

  @override
  String get dnd5eItemFilterHeavy => 'Heavy';

  @override
  String get dnd5eItemFilterStandardGear => 'Standard gear';

  @override
  String get dnd5eItemFilterPacks => 'Packs';

  @override
  String get dnd5eItemFilterKits => 'Kits';

  @override
  String get dnd5eItemFilterArcaneFoci => 'Arcane foci';

  @override
  String get dnd5eItemFilterDruidicFoci => 'Druidic foci';

  @override
  String get dnd5eItemFilterHolySymbols => 'Holy symbols';

  @override
  String get dnd5eItemFilterArtisan => 'Artisan tools';

  @override
  String get dnd5eItemFilterInstruments => 'Instruments';

  @override
  String get dnd5eItemFilterGames => 'Games';

  @override
  String get dnd5eItemFilterOtherTools => 'Other';

  @override
  String get dnd5eItemFilterMounts => 'Mounts and animals';

  @override
  String get dnd5eItemFilterTack => 'Tack and vehicles';

  @override
  String get dnd5eItemFilterWaterborne => 'Waterborne vehicles';

  @override
  String get dnd5eItemFilterPotions => 'Potions';

  @override
  String get dnd5eItemFilterScrolls => 'Scrolls';

  @override
  String get dnd5eItemFilterRings => 'Rings';

  @override
  String get dnd5eItemFilterWands => 'Wands';

  @override
  String get dnd5eItemFilterStaves => 'Staves';

  @override
  String get dnd5eItemFilterRods => 'Rods';

  @override
  String get dnd5eItemFilterWondrous => 'Wondrous items';

  @override
  String get actionTypeAction => 'Action';

  @override
  String get actionTypeBonusAction => 'Bonus action';

  @override
  String get actionTypeReaction => 'Reaction';

  @override
  String get actionTypeOther => 'Other';

  @override
  String actionTypeSemantics(String name) {
    return 'Action type: $name';
  }

  @override
  String actionTypeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String actionTypeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '$count hour',
    );
    return '$_temp0';
  }

  @override
  String get spellCategoryHealing => 'Healing';

  @override
  String get spellCategoryDamage => 'Damage';

  @override
  String get spellCategoryControl => 'Control';

  @override
  String get spellCategoryBuff => 'Support';

  @override
  String get spellCategoryDefense => 'Defense';

  @override
  String get spellCategoryUtility => 'Utility';

  @override
  String get spellCategorySummoning => 'Summoning';

  @override
  String characterActivityResourceLeft(int left, int max) {
    return '$left of $max left';
  }

  @override
  String get characterActivityCastRitual => 'As a ritual';

  @override
  String characterActivityCastSlot(int level) {
    return 'Spell with a level $level slot';
  }

  @override
  String get characterActivityCast => 'Spell';

  @override
  String get combatMathNatural20 => 'Natural 20! You regain 1 HP.';

  @override
  String get combatMathNatural1Dead =>
      'Natural 1: two failures. You have died.';

  @override
  String get combatMathNatural1 => 'Natural 1: two failures.';

  @override
  String combatMathSuccessStable(int natural) {
    return 'Success ($natural): you stabilize.';
  }

  @override
  String combatMathSuccess(int natural) {
    return 'Success ($natural).';
  }

  @override
  String combatMathFailureDead(int natural) {
    return 'Failure ($natural). You have died.';
  }

  @override
  String combatMathFailure(int natural) {
    return 'Failure ($natural).';
  }

  @override
  String get companionModelsSizeTiny => 'Tiny';

  @override
  String get companionModelsSizeSmall => 'Small';

  @override
  String get companionModelsSizeMedium => 'Medium';

  @override
  String get companionModelsSizeLarge => 'Large';

  @override
  String get companionModelsSizeHuge => 'Huge';

  @override
  String get companionModelsSizeGargantuan => 'Gargantuan';

  @override
  String companionModelsFilterRating(String rating) {
    return 'CR $rating or less';
  }

  @override
  String companionModelsFilterSize(String sizes) {
    return 'size $sizes';
  }

  @override
  String get companionModelsFilterOr => ' or ';

  @override
  String get characterFormatAbilityAbbrStr => 'Str';

  @override
  String get characterFormatAbilityAbbrDex => 'Dex';

  @override
  String get characterFormatAbilityAbbrCon => 'Con';

  @override
  String get characterFormatAbilityAbbrInt => 'Int';

  @override
  String get characterFormatAbilityAbbrWis => 'Wis';

  @override
  String get characterFormatAbilityAbbrCha => 'Cha';

  @override
  String get characterFormatSkillAcrobatics => 'Acrobatics';

  @override
  String get characterFormatSkillAnimalHandling => 'Animal Handling';

  @override
  String get characterFormatSkillArcana => 'Arcana';

  @override
  String get characterFormatSkillAthletics => 'Athletics';

  @override
  String get characterFormatSkillDeception => 'Deception';

  @override
  String get characterFormatSkillHistory => 'History';

  @override
  String get characterFormatSkillInsight => 'Insight';

  @override
  String get characterFormatSkillIntimidation => 'Intimidation';

  @override
  String get characterFormatSkillInvestigation => 'Investigation';

  @override
  String get characterFormatSkillMedicine => 'Medicine';

  @override
  String get characterFormatSkillNature => 'Nature';

  @override
  String get characterFormatSkillPerception => 'Perception';

  @override
  String get characterFormatSkillPerformance => 'Performance';

  @override
  String get characterFormatSkillPersuasion => 'Persuasion';

  @override
  String get characterFormatSkillReligion => 'Religion';

  @override
  String get characterFormatSkillSleightOfHand => 'Sleight of Hand';

  @override
  String get characterFormatSkillStealth => 'Stealth';

  @override
  String get characterFormatSkillSurvival => 'Survival';

  @override
  String get characterFormatAlignmentLawfulGood => 'Lawful good';

  @override
  String get characterFormatAlignmentNeutralGood => 'Neutral good';

  @override
  String get characterFormatAlignmentChaoticGood => 'Chaotic good';

  @override
  String get characterFormatAlignmentLawfulNeutral => 'Lawful neutral';

  @override
  String get characterFormatAlignmentNeutral => 'Neutral';

  @override
  String get characterFormatAlignmentChaoticNeutral => 'Chaotic neutral';

  @override
  String get characterFormatAlignmentLawfulEvil => 'Lawful evil';

  @override
  String get characterFormatAlignmentNeutralEvil => 'Neutral evil';

  @override
  String get characterFormatAlignmentChaoticEvil => 'Chaotic evil';

  @override
  String get characterFormatIdealLawful => 'Lawful';

  @override
  String get characterFormatIdealChaotic => 'Chaotic';

  @override
  String get characterFormatIdealGood => 'Good';

  @override
  String get characterFormatIdealEvil => 'Evil';

  @override
  String get characterFormatIdealAny => 'Any';

  @override
  String get characterFormatOverrideHitPointsMax => 'Maximum hit points';

  @override
  String get characterFormatOverrideArmorClass => 'Armor class';

  @override
  String get characterFormatOverrideSpeed => 'Speed';

  @override
  String get characterFormatOverrideInitiative => 'Initiative';

  @override
  String get characterFormatOverrideProficiencyBonus => 'Proficiency bonus';

  @override
  String get characterFormatOverridePassivePerception => 'Passive perception';

  @override
  String get characterFormatOverrideSpellSaveDc => 'Spell save DC';

  @override
  String get characterFormatOverrideSpellAttackBonus => 'Spell attack';

  @override
  String characterFormatOverrideAbilityScore(String ability) {
    return '$ability score';
  }

  @override
  String characterFormatOverrideSave(String ability) {
    return '$ability saving throw';
  }

  @override
  String characterFormatOverrideSkill(String skill) {
    return 'Skill: $skill';
  }

  @override
  String characterFormatOverrideSpellcastingAbility(String className) {
    return 'Spellcasting ability ($className)';
  }

  @override
  String characterFormatRitualActive(String spell) {
    return 'Ritual active: $spell';
  }

  @override
  String get characterFormatSpeedSwim => 'Swim';

  @override
  String get characterFormatSpeedClimb => 'Climb';

  @override
  String get characterFormatSpeedFly => 'Fly';

  @override
  String get characterFormatProficiencyLightArmor => 'Light armor';

  @override
  String get characterFormatProficiencyMediumArmor => 'Medium armor';

  @override
  String get characterFormatProficiencyHeavyArmor => 'Heavy armor';

  @override
  String get characterFormatProficiencyAllArmor => 'All armor';

  @override
  String get characterFormatProficiencyShields => 'Shields';

  @override
  String get characterFormatProficiencyExoticArmor => 'Exotic armor';

  @override
  String get characterFormatProficiencySimpleWeapons => 'Simple weapons';

  @override
  String get characterFormatProficiencyMartialWeapons => 'Martial weapons';

  @override
  String get characterFormatProficiencyExoticWeapons => 'Exotic weapons';

  @override
  String get characterFormatProficiencySimpleFirearms => 'Simple firearms';

  @override
  String get characterFormatProficiencyMartialFirearms => 'Martial firearms';

  @override
  String get characterFormatProficiencyExoticFirearms => 'Exotic firearms';

  @override
  String get characterFormatProficiencyBombs => 'Bombs';

  @override
  String get characterHeaderNoClass => 'No class';

  @override
  String get characterHeaderNoRace => 'No race';

  @override
  String characterHeaderLevel(int level) {
    return 'Level $level';
  }

  @override
  String characterHeaderMissingTooltip(String missing) {
    return 'Missing from the catalog: $missing. The sheet keeps its data.';
  }

  @override
  String get characterHeaderMissingBadge => 'Content unavailable';

  @override
  String get characterHeaderBackground => 'Background';

  @override
  String get characterHeaderAlignment => 'Alignment';

  @override
  String get classThemeAdventurer => 'Adventurer';

  @override
  String get heightWeightRoll => 'Roll';

  @override
  String heightWeightRaceTable(String table) {
    return 'Race table: $table';
  }

  @override
  String get heightWeightNoTable =>
      'This race has no height and weight table; type them by hand.';

  @override
  String heightWeightTableRow(
    String height,
    String heightDice,
    int weight,
    String weightDice,
  ) {
    return 'base $height + $heightDice; $weight lb × $weightDice';
  }

  @override
  String heightWeightRollSummary(
    String heightDice,
    int heightRoll,
    String height,
    String weightDice,
    int weightRoll,
    int weight,
  ) {
    return 'Height $heightDice = $heightRoll → $height · Weight $weightDice = $weightRoll → $weight lb';
  }

  @override
  String levelUpControllerEnterValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter $count values',
      one: 'Enter 1 value',
    );
    return '$_temp0';
  }

  @override
  String levelUpControllerChooseOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose $count options',
      one: 'Choose 1 option',
    );
    return '$_temp0';
  }

  @override
  String levelUpControllerNotEligible(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get levelUpControllerRequirementsFallback =>
      'you do not meet the requirements';

  @override
  String levelUpControllerDependsOnOther(String name) {
    return '$name: depends on another choice of this level';
  }

  @override
  String get levelUpControllerTheirMaximum => 'their maximum';

  @override
  String levelUpControllerSpreadPoints(int points, String cap) {
    return 'Spread $points points (none can go above $cap)';
  }

  @override
  String get levelUpControllerChooseFeat => 'Choose a feat';

  @override
  String levelUpControllerChooseAbility(String name) {
    return 'Choose the ability that $name raises';
  }

  @override
  String levelUpControllerCannotRaise(String name, String ability, int max) {
    return '$name cannot raise $ability above $max';
  }

  @override
  String levelUpControllerChooseSaves(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose the $count saving throws you lose with $name',
      one: 'Choose the saving throw you lose with $name',
    );
    return '$_temp0';
  }

  @override
  String get levelUpControllerLoadingPlan => 'Loading the level up plan…';

  @override
  String get levelUpControllerCannotLevelClass =>
      'You cannot level up in this class.';

  @override
  String levelUpControllerEnterDie(int die) {
    return 'Enter the die result (1-$die)';
  }

  @override
  String get levelUpControllerNoGrantedLevel =>
      'You have no level granted by the DM.';

  @override
  String get characterModelsHpModeAverage => 'Average';

  @override
  String get characterModelsHpModeManual => 'Manual';

  @override
  String get characterModelsProficiencyTypeSkill => 'Skill';

  @override
  String get characterModelsProficiencyTypeSavingThrow => 'Saving throw';

  @override
  String get characterModelsProficiencyTypeArmor => 'Armor';

  @override
  String get characterModelsProficiencyTypeWeapon => 'Weapon';

  @override
  String get characterModelsProficiencyTypeTool => 'Tool';

  @override
  String get characterModelsProficiencyTypeLanguage => 'Language';

  @override
  String get characterModelsProficiencySourceClass => 'Class';

  @override
  String get characterModelsProficiencySourceRace => 'Race';

  @override
  String get characterModelsProficiencySourceBackground => 'Background';

  @override
  String get characterModelsProficiencySourceManual => 'Manual';

  @override
  String get characterModelsPreparationCreation => 'First preparation';

  @override
  String get characterModelsPreparationLongRest => 'After the long rest';

  @override
  String get characterModelsPreparationLevelUp => 'New level';

  @override
  String get characterModelsMissingClass => 'class or subclass';

  @override
  String get characterModelsMissingRace => 'race';

  @override
  String get characterModelsMissingSpells => 'spells';

  @override
  String get characterModelsMissingBackground => 'background';

  @override
  String get characterModelsMissingContent => 'content';

  @override
  String get characterModelsInvalidPackDisabled =>
      'This content belongs to a content pack that is disabled in the campaign.';

  @override
  String get characterModelsInvalidRequirements =>
      'You no longer meet its requirements.';

  @override
  String get characterModelsInvalidContentRemoved =>
      'A new version of its content pack removed it.';

  @override
  String get characterModelsInvalidContentChanged =>
      'A new version of its content pack changed it after you chose it.';

  @override
  String get payloadFormatName => 'Name';

  @override
  String get payloadFormatRace => 'Race';

  @override
  String get payloadFormatSubrace => 'Subrace';

  @override
  String get payloadFormatBackground => 'Background';

  @override
  String get payloadFormatAlignment => 'Alignment';

  @override
  String get payloadFormatApplyRacialBonuses => 'Apply racial bonuses';

  @override
  String get payloadFormatHpMode => 'Hit point mode';

  @override
  String get payloadFormatBaseAbilities => 'Base scores';

  @override
  String get payloadFormatClasses => 'Classes';

  @override
  String get payloadFormatProficiencies => 'Proficiencies';

  @override
  String get payloadFormatSpells => 'Spells';

  @override
  String get payloadFormatOverrides => 'Modified values';

  @override
  String get payloadFormatNotes => 'Notes';

  @override
  String get payloadFormatBackstory => 'Background (story)';

  @override
  String get payloadFormatPersonalityTraits => 'Personality traits';

  @override
  String get payloadFormatIdeals => 'Ideal';

  @override
  String get payloadFormatBonds => 'Bond';

  @override
  String get payloadFormatFlaws => 'Flaw';

  @override
  String get payloadFormatBackgroundDetail => 'Background detail';

  @override
  String get payloadFormatHeight => 'Height (inches)';

  @override
  String get payloadFormatWeight => 'Weight (pounds)';

  @override
  String get payloadFormatMoney => 'Money';

  @override
  String get payloadFormatNoneFeminine => 'None';

  @override
  String get payloadFormatNoneMasculine => 'None';

  @override
  String get payloadFormatYes => 'Yes';

  @override
  String get payloadFormatNo => 'No';

  @override
  String payloadFormatExpertise(String name) {
    return '$name (expertise)';
  }

  @override
  String payloadFormatPrepared(String name) {
    return '$name (prepared)';
  }

  @override
  String get changeDetailsRetrain => 'Improvement or feat';

  @override
  String get changeDetailsBeast => 'Beast';

  @override
  String get changeDetailsName => 'Name';

  @override
  String get changeDetailsItemFallback => 'item';

  @override
  String get changeDetailsItemName => 'Item';

  @override
  String get changeDetailsCatalogItem => 'Catalog item';

  @override
  String get changeDetailsCategory => 'Category';

  @override
  String get changeDetailsDamage => 'Damage';

  @override
  String get changeDetailsArmorClass => 'AC';

  @override
  String get changeDetailsProperties => 'Properties';

  @override
  String get changeDetailsAttackBonus => 'Attack bonus';

  @override
  String get changeDetailsDamageBonus => 'Damage bonus';

  @override
  String get changeDetailsAttunement => 'Attunement';

  @override
  String get changeDetailsRequiresAttunement => 'Requires attunement';

  @override
  String get changeDetailsWeight => 'Weight';

  @override
  String get changeDetailsCatalogPrice => 'Catalog price';

  @override
  String get changeDetailsDescription => 'Description';

  @override
  String get changeDetailsEffects => 'Effects';

  @override
  String changeDetailsEnhancements(String item) {
    return '$item upgrades';
  }

  @override
  String get wizardControllerMethodManual => 'Manual';

  @override
  String wizardControllerHelpManual(int min, int max) {
    return 'Type each score, from $min to $max.';
  }

  @override
  String get wizardControllerKindTraits => 'Personality traits';

  @override
  String get wizardControllerKindIdeal => 'Ideal';

  @override
  String get wizardControllerKindBond => 'Bond';

  @override
  String get wizardControllerKindFlaw => 'Flaw';

  @override
  String get wizardControllerOriginClass => 'Class';

  @override
  String get wizardControllerOriginBackground => 'Background';

  @override
  String get wizardControllerOriginStepLabelBoth => 'Origin and class choices';

  @override
  String get wizardControllerOriginStepLabelClass => 'Class choices';

  @override
  String get wizardControllerOriginStepLabelRace =>
      'Race and background choices';

  @override
  String get wizardControllerOriginStepTitleBoth =>
      'Your origin and your class';

  @override
  String get wizardControllerOriginStepTitleClass => 'Your class';

  @override
  String get wizardControllerOriginStepTitleRace => 'Your origin';

  @override
  String get wizardControllerOriginStepSubtitleBoth =>
      'Your race, your background and your class ask you to decide the following.';

  @override
  String get wizardControllerOriginStepSubtitleClass =>
      'Your class asks you to decide the following from level 1.';

  @override
  String get wizardControllerOriginStepSubtitleRace =>
      'Your race and your background ask you to decide the following.';

  @override
  String wizardControllerChooseFeat(String name) {
    return '$name: choose a feat';
  }

  @override
  String wizardControllerChooseAbility(String name, String feat) {
    return '$name: choose the ability that $feat raises';
  }

  @override
  String wizardControllerMissingChoices(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: $count choices missing',
      one: '$name: 1 choice missing',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerChooseSaves(String name, int count, String feat) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: choose the $count saving throws you lose with $feat',
      one: '$name: choose the saving throw you lose with $feat',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerStarterSkills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'With this feat you choose $count class skills: adjust them in Background',
      one: 'With this feat you choose 1 class skill: adjust them in Background',
    );
    return '$_temp0';
  }

  @override
  String get wizardControllerLoadingChoices => 'Loading the choices…';

  @override
  String wizardControllerTrinketRange(int min, int max) {
    return 'The trinket roll goes from $min to $max';
  }

  @override
  String get wizardControllerMissingTraits => 'the traits';

  @override
  String get wizardControllerMissingOneTrait => 'one trait';

  @override
  String get wizardControllerMissingIdeal => 'the ideal';

  @override
  String get wizardControllerMissingBond => 'the bond';

  @override
  String get wizardControllerMissingFlaw => 'the flaw';

  @override
  String get wizardControllerMissingBackgroundDetail => 'the background detail';

  @override
  String get wizardControllerAnd => ' and ';

  @override
  String wizardControllerPersonalityIncomplete(String list) {
    return 'Incomplete personality: $list missing. You can complete it later on the sheet.';
  }

  @override
  String get wizardControllerEnterGoldRoll =>
      'Enter the result of the gold roll';

  @override
  String wizardControllerGoldRange(int min, int max) {
    return 'The roll goes from $min to $max';
  }

  @override
  String get wizardControllerCompleteEquipment =>
      'Complete all equipment choices';

  @override
  String get wizardControllerEnterName => 'Enter a name';

  @override
  String get wizardControllerNameTooLong =>
      'The name allows at most 100 characters';

  @override
  String get wizardControllerChooseRace => 'Choose a race';

  @override
  String get wizardControllerLoadingRace => 'Loading the race…';

  @override
  String get wizardControllerChooseSubrace => 'Choose a subrace';

  @override
  String get wizardControllerChooseClass => 'Choose a class';

  @override
  String get wizardControllerLoadingClass => 'Loading the class…';

  @override
  String get wizardControllerChooseSubclass => 'Choose a subclass';

  @override
  String wizardControllerChooseSkills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose $count skills',
      one: 'Choose 1 skill',
    );
    return '$_temp0';
  }

  @override
  String get wizardControllerNoLanguages =>
      'Your race and background give you no additional languages';

  @override
  String wizardControllerMaxLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At most $count languages to choose',
      one: 'At most 1 language to choose',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerKindTooLong(String kind, int max) {
    return '$kind: at most $max characters';
  }

  @override
  String wizardControllerDetailTooLong(int max) {
    return 'The background detail allows at most $max characters';
  }

  @override
  String wizardControllerMaxCantrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At most $count cantrips',
      one: 'At most 1 cantrip',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerMaxSpells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At most $count spells',
      one: 'At most 1 spell',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerMaxPrepared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prepare at most $count spells',
      one: 'Prepare at most 1 spell',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerOverBudget(int budget) {
    return 'You went over $budget points';
  }

  @override
  String get wizardControllerAssignSix => 'Assign the six scores';

  @override
  String wizardControllerEnterSixRolls(int min, int max) {
    return 'Enter the six rolls ($min to $max)';
  }

  @override
  String wizardControllerScoresRange(int min, int max) {
    return 'Scores go from $min to $max';
  }

  @override
  String get wizardControllerRaceLoadFailed =>
      'Could not load the race. Try again.';

  @override
  String get wizardControllerClassLoadFailed =>
      'Could not load the class. Try again.';

  @override
  String get wizardControllerTrinketName => 'Trinket';

  @override
  String panelUses(int current, int max) {
    return '$current / $max uses';
  }

  @override
  String get panelPoolSelf => 'Use on self';

  @override
  String get panelPoolOther => 'Use on another';

  @override
  String panelRollDie(String die) {
    return 'Roll $die';
  }

  @override
  String get panelActive => 'Active';

  @override
  String diceNatural(int value) {
    return 'Natural d20: $value';
  }

  @override
  String get diceCritical => 'Critical!';

  @override
  String get diceFumble => 'Fumble!';

  @override
  String get rollCritical => 'Critical!';

  @override
  String get rollFumble => 'Fumble';

  @override
  String get diceDeathSaveRevive => 'You regain 1 HP!';

  @override
  String get diceDeathSaveDoubleFailure => 'Two failures';

  @override
  String get diceErrorAdvantageOnlyD20 =>
      'Advantage and disadvantage only apply to a d20.';

  @override
  String get diceAdvantageNote =>
      'Advantage and disadvantage apply to the first 1d20 of the expression.';

  @override
  String dmFeedHitPoints(int before, int after, int max, String delta) {
    return '$before → $after / $max HP ($delta)';
  }

  @override
  String get restKindShort => 'short';

  @override
  String get restKindLong => 'long';

  @override
  String get restDescriptionShort => 'short rest';

  @override
  String get restDescriptionLong => 'long rest';

  @override
  String restDescriptionShortDice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dice',
      one: '1 die',
    );
    return 'short rest ($_temp0)';
  }

  @override
  String get itemCategoryPluralWeapon => 'Weapons';

  @override
  String get itemCategoryPluralArmor => 'Armor';

  @override
  String get itemCategoryPluralShield => 'Shields';

  @override
  String get itemCategoryPluralAdventuringGear => 'Adventuring gear';

  @override
  String get itemCategoryPluralTool => 'Tools';

  @override
  String get itemCategoryPluralMount => 'Mounts and vehicles';

  @override
  String get itemCategoryPluralConsumable => 'Consumables';

  @override
  String get itemCategoryPluralMagicItem => 'Magic items';

  @override
  String get itemCategoryPluralOther => 'Other';

  @override
  String get itemCategoryWeapon => 'Weapon';

  @override
  String get itemCategoryArmor => 'Armor';

  @override
  String get itemCategoryShield => 'Shield';

  @override
  String get itemCategoryAdventuringGear => 'Adventuring gear';

  @override
  String get itemCategoryTool => 'Tool';

  @override
  String get itemCategoryMount => 'Mount or vehicle';

  @override
  String get itemCategoryConsumable => 'Consumable';

  @override
  String get itemCategoryMagicItem => 'Magic item';

  @override
  String get itemCategoryOther => 'Other';

  @override
  String get shopPresetSmithy => 'Smithy';

  @override
  String get shopPresetArmory => 'Armory';

  @override
  String get shopPresetGeneralStore => 'General store';

  @override
  String get shopPresetAlchemist => 'Alchemist';

  @override
  String get shopCatalogFilterSimpleWeapons => 'Simple weapons';

  @override
  String get shopCatalogFilterMartialWeapons => 'Martial weapons';

  @override
  String get shopCatalogFilterArmor => 'Armor';

  @override
  String get shopCatalogFilterAdventuringGear => 'Adventuring gear';

  @override
  String get shopCatalogFilterTools => 'Tools';

  @override
  String get shopCatalogFilterMounts => 'Mounts and vehicles';

  @override
  String get shopCatalogFilterPotions => 'Potions';

  @override
  String get appearancePreviewTitle => 'Sample character';

  @override
  String get appearancePreviewClass => 'Wizard · level 5';

  @override
  String get appearancePreviewArmorShort => 'AC ';

  @override
  String get appearancePreviewArmorTitle => 'Armor class';

  @override
  String get appearancePreviewBase => 'Base';

  @override
  String get appearancePreviewDexterity => 'Dexterity';

  @override
  String get appearancePreviewRing => 'Ring of protection';

  @override
  String get appearancePreviewHp => 'HP';

  @override
  String get appearancePreviewHealing => '+8 healing';

  @override
  String get appearancePreviewDamage => '−5 damage';

  @override
  String get appearancePreviewMagic => 'magic';

  @override
  String get appearancePreviewAction => 'Cast spell';

  @override
  String contentPackCountClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSubclasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subclasses',
      one: '1 subclass',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountFeatures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count class features',
      one: '1 class feature',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSpells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spells',
      one: '1 spell',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count races',
      one: '1 race',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSubraces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subraces',
      one: '1 subrace',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRaceExtensions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count extended races',
      one: '1 extended race',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountTraits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count racial traits',
      one: '1 racial trait',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountBackgrounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backgrounds',
      one: '1 background',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountFeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feats',
      one: '1 feat',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountConditions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conditions',
      one: '1 condition',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountTrinkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trinkets',
      one: '1 trinket',
    );
    return '$_temp0';
  }

  @override
  String inventoryAttuned(int count, int max) {
    return 'Attuned $count/$max';
  }

  @override
  String get inventoryAttunementRemoved => 'Attunement removed.';

  @override
  String get inventoryChipAttuned => 'Attuned';

  @override
  String get inventoryMenuUnattune => 'Remove attunement';

  @override
  String get inventoryMenuAttune => 'Attune';

  @override
  String get sellAttuned => 'You cannot sell an attuned item.';

  @override
  String get combatPanelError => 'This class panel could not be read.';

  @override
  String get panelEnd => 'End';

  @override
  String panelItemChallenge(String value) {
    return 'CR $value';
  }

  @override
  String panelItemSpellLevel(String value) {
    return 'Level $value';
  }

  @override
  String get panelSlotNone => 'You have no spell slots available.';

  @override
  String panelSlotLevelChip(int level, int available) {
    return 'Level $level ($available)';
  }

  @override
  String panelSlotDamage(String damage) {
    return 'Damage: $damage';
  }

  @override
  String get panelSlotCritical => 'Critical';

  @override
  String get panelSlotCriticalHint => 'The dice are doubled.';

  @override
  String panelSlotBonus(String dice) {
    return 'Bonus damage ($dice)';
  }

  @override
  String panelSlotConfirm(String damage) {
    return 'Spend slot and roll $damage';
  }

  @override
  String get panelCancel => 'Cancel';

  @override
  String get panelAmountLabel => 'Amount';

  @override
  String get panelConvertNone => 'No slot can be converted right now.';

  @override
  String panelConvertSlotChip(int level, int points) {
    return 'Level $level → +$points';
  }

  @override
  String panelConvertPointsChip(int points, int level) {
    return '$points → level $level';
  }

  @override
  String get panelDieSpend => 'Spend';

  @override
  String panelModifierDamage(String value) {
    return '$value damage';
  }

  @override
  String panelModifierAttack(String value) {
    return '$value to attack';
  }

  @override
  String get panelItemPrepared => 'Prepared';

  @override
  String get panelItemNotPrepared => 'Not prepared';

  @override
  String panelPreparedCount(int count, int max) {
    return '$count of $max prepared';
  }

  @override
  String panelResultRoll(String outcome, int value) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'success': 'Rolled $value: success.',
      'other': 'Rolled $value: failure.',
    });
    return '$_temp0';
  }

  @override
  String panelResultHeal(String target, int value) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'self': 'You recover $value hit points.',
      'other': 'Another creature recovers $value hit points.',
    });
    return '$_temp0';
  }

  @override
  String panelResultDie(String dice) {
    return 'One use spent: $dice.';
  }

  @override
  String panelResultStateStarted(String name) {
    return '$name started.';
  }

  @override
  String panelResultStateEnded(String name) {
    return '$name ended.';
  }

  @override
  String panelResultConcentrating(String name) {
    return 'Concentrating: $name.';
  }

  @override
  String panelRollTableMissing(String name) {
    return 'The table $name is not in the catalog.';
  }

  @override
  String get appearanceBodyFontSample =>
      'Roll 1d20 + 5 to attack: 17 against AC 15.';

  @override
  String get levelUpCelebrationTitle => 'Level up!';

  @override
  String get appearanceClassColorsSection => 'Class';

  @override
  String get appearanceClassColors => 'Class color on the sheet';

  @override
  String get appearanceClassColorsHint => 'Stripe and icon';

  @override
  String get gameMasterName => 'Dungeon Master';

  @override
  String get gameMasterShort => 'DM';

  @override
  String get currencyNoun => 'gold';

  @override
  String get currencyCapitalized => 'Gold';

  @override
  String get notesTabPersonality => 'Personality';

  @override
  String get notesTabNoPersonality => 'No personality.';

  @override
  String get notesTabTraits => 'Personality traits';

  @override
  String get notesTabIdeal => 'Ideal';

  @override
  String get notesTabBond => 'Bond';

  @override
  String get notesTabFlaw => 'Flaw';

  @override
  String get notesTabBackgroundDetail => 'Background detail';

  @override
  String levelUpChoiceReplacePolicy(
    String policy,
    String levels,
    String rest,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'up to $count',
      one: 'one',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'up to $count',
      one: 'one',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'up to $count',
      one: 'one',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'up to $count',
      one: 'one',
    );
    String _temp4 = intl.Intl.selectLogic(rest, {
      'short': 'short rest',
      'long': 'long rest',
      'other': '$rest rest',
    });
    String _temp5 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'up to $count',
      one: 'one',
    );
    String _temp6 = intl.Intl.selectLogic(policy, {
      'everyLevel': 'You can replace $_temp0 at every level of this class.',
      'whenGainingNew':
          'You can replace $_temp1 at the levels where this choice gives new picks.',
      'atLevels': 'You can replace $_temp2 at class levels $levels.',
      'onRest': 'You can replace $_temp3 after each $_temp4 the DM approves.',
      'other': 'You can replace $_temp5.',
    });
    return '$_temp6';
  }

  @override
  String get restRequestReplacementsTitle => 'Replacements';

  @override
  String get restRequestReplacementsHint =>
      'Optional: swap one known pick of each choice for another. It is applied when the DM approves the rest.';

  @override
  String get restRequestReplaceOld => 'Replace';

  @override
  String get restRequestReplaceNew => 'With';

  @override
  String get restRequestReplaceKeep => 'Keep all';

  @override
  String restDescriptionReplacement(String replaced, String selected) {
    return '$replaced with $selected';
  }

  @override
  String restDescriptionWithReplacements(String rest, String replacements) {
    return '$rest; replaces $replacements';
  }

  @override
  String get measuresHeightUnit => 'inches';

  @override
  String get measuresWeightUnit => 'pounds';

  @override
  String get heightWeightHeightLabel => 'Height (inches)';

  @override
  String get heightWeightHeightHelper => '1 foot = 12 inches';

  @override
  String get heightWeightWeightLabel => 'Weight (pounds)';

  @override
  String originChoicesFixed(String items) {
    return 'Granted: $items';
  }

  @override
  String levelUpChoiceFixed(String items) {
    return 'Granted: $items';
  }

  @override
  String get itemModeCostNone => 'Free';

  @override
  String get itemModeCostObjectInteraction => 'Object interaction';

  @override
  String get itemModeCostBonusAction => 'Bonus action';

  @override
  String get itemModeCostAction => 'Action';

  @override
  String get itemModeCostCustom => 'Special';

  @override
  String get itemFactsMode => 'Mode';

  @override
  String get itemFactsModeSwitch => 'Mode switch';

  @override
  String itemFactsModeRequires(String text) {
    return 'Requires $text';
  }

  @override
  String itemModeChip(String name) {
    return 'Mode: $name';
  }

  @override
  String attacksModePickerTitle(String name) {
    return 'Switch mode: $name';
  }

  @override
  String attacksModeSwitched(String mode) {
    return 'Switched to $mode';
  }

  @override
  String get attacksModeTooltip => 'Switch mode';

  @override
  String get characterModelsInvalidLinkedChanged =>
      'The choice it depends on changed, and it is not under the new answer.';

  @override
  String get sheetInvalidNoticeLinked =>
      'There are choices whose linked choice changed';

  @override
  String get sheetContentNoticeTitle =>
      'A content pack update changed content this character uses';

  @override
  String get sheetContentNoticeGotIt => 'Got it';

  @override
  String get sheetContentNoticeClass => 'Class';

  @override
  String get sheetContentNoticeSubclass => 'Subclass';

  @override
  String get sheetContentNoticeRace => 'Race';

  @override
  String get sheetContentNoticeSubrace => 'Subrace';

  @override
  String get sheetContentNoticeBackground => 'Background';

  @override
  String get sheetContentNoticeSpell => 'Spell';

  @override
  String get sheetContentNoticeCreature => 'Companion or form';

  @override
  String get sheetContentNoticeItem => 'Item';

  @override
  String get sheetContentNoticeFixSheet =>
      'The DM changes it in the sheet editor.';

  @override
  String get sheetContentNoticeFixSpell =>
      'Remove or replace it in the spell list.';

  @override
  String get sheetContentNoticeFixCreature =>
      'Change the companion or the form.';

  @override
  String get sheetContentNoticeFixItem => 'Remove it from the inventory.';

  @override
  String linkedChoiceSame(String value, String source) {
    return '$value, taken from «$source»';
  }

  @override
  String linkedChoiceSamePending(String source) {
    return 'Takes the value chosen in «$source».';
  }

  @override
  String linkedChoiceWithin(String source) {
    return 'Only the options under your answer in «$source».';
  }

  @override
  String linkedChoiceWithinPending(String source) {
    return 'Choose «$source» first.';
  }

  @override
  String get triggerRollAgain => 'Roll dice again';

  @override
  String get triggerRollExtra => 'Roll extra';

  @override
  String triggerRollAgainLabel(String name) {
    return '$name: damage dice again';
  }

  @override
  String triggerRollExtraLabel(String name) {
    return '$name: extra damage';
  }

  @override
  String triggerSource(String source) {
    return 'From $source';
  }

  @override
  String get entitySectionTitle => 'Vehicles and forms';

  @override
  String get entityKindVehicle => 'Vehicle';

  @override
  String get entityKindForm => 'Form';

  @override
  String get entityStatusInactive => 'Inactive';

  @override
  String get entityStatusLost => 'Lost';

  @override
  String entitySpeed(String speed) {
    return 'Speed $speed';
  }

  @override
  String entityArmorClass(int value) {
    return 'AC $value';
  }

  @override
  String entityHitPoints(int current, int max) {
    return 'HP $current / $max';
  }

  @override
  String entityTemporary(int value) {
    return '+$value temp';
  }

  @override
  String entitySharedDamage(String role, String fraction) {
    return '$role takes $fraction of the damage';
  }

  @override
  String get entityRolePilot => 'Pilot';

  @override
  String get entityRolePassenger => 'Passenger';

  @override
  String get entityCover => 'Cover';

  @override
  String get entityCoverTooltip =>
      'Total cover: not a valid target from outside';

  @override
  String get entityAmount => 'Amount';

  @override
  String get entityAmountInvalid => 'Enter a positive amount.';

  @override
  String get entityDamage => 'Damage';

  @override
  String get entityRepair => 'Repair';

  @override
  String get entityHeal => 'Heal';

  @override
  String get entityQuickRepair => 'Quick repair';

  @override
  String get entityQuickRepairDone => 'Quick repair done.';

  @override
  String get entityMenuTooltip => 'Vehicle options';

  @override
  String get entityMenuLost => 'Mark as lost';

  @override
  String entityMenuReplace(String cost) {
    return 'Replace ($cost)';
  }

  @override
  String entityLostTitle(String name) {
    return 'Mark $name as lost?';
  }

  @override
  String get entityLostBody =>
      'Everyone inside gets out. You can replace it later.';

  @override
  String get entityCancel => 'Cancel';

  @override
  String entityMarkedLost(String name) {
    return '$name is lost.';
  }

  @override
  String entityReplaced(String name) {
    return '$name replaced.';
  }

  @override
  String get entityGrantVehicle => 'Granted vehicle, not built yet.';

  @override
  String get entityGrantForm => 'Granted form, ready to take.';

  @override
  String get entityGrantBuild => 'Build';

  @override
  String get entityGrantTakeForm => 'Take form';

  @override
  String entityBuilt(String name) {
    return '$name built.';
  }

  @override
  String entityFormTaken(String name) {
    return 'You take the form of $name.';
  }

  @override
  String get entityFormLeave => 'Leave form';

  @override
  String get entitySeatsTitle => 'Seats';

  @override
  String entitySeatEnterCost(String cost) {
    return 'enter: $cost';
  }

  @override
  String entitySeatExitCost(String cost) {
    return 'exit: $cost';
  }

  @override
  String entitySeatFromLevel(int level) {
    return 'from level $level';
  }

  @override
  String entitySeatFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count free seats',
      one: '1 free seat',
    );
    return '$_temp0';
  }

  @override
  String get entitySeatEnter => 'Enter';

  @override
  String get entitySeatLeave => 'Leave';

  @override
  String get entitySeatUnseat => 'Unseat';

  @override
  String get entitySeatOther => 'Seat a character';

  @override
  String get entitySeatPickTitle => 'Who sits here?';

  @override
  String get entityOpenSeatsButton => 'Enter a vehicle';

  @override
  String get entityOpenSeatsTitle => 'Free seats';

  @override
  String get entityOpenSeatsNone => 'No vehicle has a free seat.';

  @override
  String entityOpenSeatsOwner(String name) {
    return 'Owned by $name';
  }

  @override
  String entityFormPickTitle(String name) {
    return '$name: choose a form';
  }

  @override
  String entityEntered(String name) {
    return '$name is inside.';
  }

  @override
  String entityLeft(String name) {
    return 'Out of $name.';
  }

  @override
  String entityUnseated(String name) {
    return '$name is out.';
  }

  @override
  String entityInsideTitle(String name) {
    return 'Inside $name';
  }

  @override
  String get entityOrdersTitle => 'Orders without a pilot';

  @override
  String get entityOrderSaved => 'Order given.';

  @override
  String get entitySlotsTitle => 'Weapon slots';

  @override
  String get entityWindowOpen => 'Change window open';

  @override
  String get entityWindowClosed => 'Change window closed';

  @override
  String get entityWindowLongRest => 'opens after a long rest';

  @override
  String get entityWindowShortOrLong => 'opens after a short or long rest';

  @override
  String get entityWindowAny => 'changes at any time';

  @override
  String get entityWindowClose => 'Close window';

  @override
  String get entityWindowCloseDone => 'Window closed until the next rest.';

  @override
  String entitySlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots',
      one: '1 slot',
    );
    return '$_temp0';
  }

  @override
  String get entitySlotWeapons => 'weapons';

  @override
  String get entitySlotMartial => 'martial weapons';

  @override
  String get entitySlotSimple => 'simple weapons';

  @override
  String get entitySlotMelee => 'melee';

  @override
  String get entitySlotRanged => 'ranged';

  @override
  String get entitySlotTwoHanded => 'wielded two-handed';

  @override
  String entitySlotEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count empty slots',
      one: '1 empty slot',
    );
    return '$_temp0';
  }

  @override
  String get entitySlotInstall => 'Install';

  @override
  String get entitySlotUninstall => 'Uninstall';

  @override
  String get entitySlotEnhance => 'Enhance';

  @override
  String entityInstallPickTitle(String slot) {
    return 'Install a weapon in $slot';
  }

  @override
  String get entityInstallNone => 'No item in the inventory fits this slot.';

  @override
  String entityInstalled(String item) {
    return '$item installed.';
  }

  @override
  String entityUninstalled(String item) {
    return '$item is back in the inventory.';
  }

  @override
  String entityEnhancementOf(String name) {
    return 'Enhancement: $name';
  }

  @override
  String entityEnhancePickTitle(String item) {
    return 'Enhance $item';
  }

  @override
  String entityEnhanced(String upgrade, String item) {
    return '$upgrade applied to $item.';
  }

  @override
  String entityInstalledIn(String name) {
    return 'Installed in $name';
  }

  @override
  String get entityUpgradesTitle => 'Upgrades';

  @override
  String entityUpgradeLevel(int level) {
    return 'level $level';
  }

  @override
  String entityUpgradeUses(int left, int max, String recharge) {
    return '$left/$max uses · $recharge';
  }

  @override
  String get entityTogglesTitle => 'Configurations';

  @override
  String get entityToggleBlocks => 'blocks entering';

  @override
  String entityToggleOn(String name) {
    return '$name on.';
  }

  @override
  String entityToggleOff(String name) {
    return '$name off.';
  }

  @override
  String get entityRepairsTitle => 'Repairs';

  @override
  String entityRepairQuickLine(String time, String effect) {
    return '$time: $effect';
  }

  @override
  String get entityRepairShortRest => 'short rest: spend hit dice';

  @override
  String get entityRepairLongRest => 'long rest: full HP';

  @override
  String entityReplacementCost(String cost) {
    return 'replacement: $cost';
  }

  @override
  String get entityAttackAbility => 'Ability';

  @override
  String entityAttackAbilitySaved(String ability) {
    return 'Attacks use $ability.';
  }

  @override
  String combatantEntityArmorClass(int value) {
    return 'AC $value';
  }

  @override
  String combatantEntityHp(int current, int max) {
    return 'HP $current / $max';
  }

  @override
  String restRequestEntityRepair(String name) {
    return 'Repair $name with hit dice';
  }

  @override
  String get companionChoicesTitle => 'Companion choices';

  @override
  String get companionAbilityLabel => 'Ability';

  @override
  String get companionArchetypeLabel => 'Archetype';

  @override
  String companionAbilityChosen(String ability) {
    return 'Ability: $ability';
  }

  @override
  String companionArchetypeChosen(String archetype) {
    return 'Archetype: $archetype';
  }

  @override
  String companionHitDiceShort(String dice) {
    return 'Hit dice $dice';
  }

  @override
  String get companionHitDiceButton => 'Roll the new hit dice';

  @override
  String companionHitDiceTitle(String dice) {
    return 'Hit dice roll ($dice)';
  }

  @override
  String companionHitDiceLabel(int min, int max) {
    return 'Total rolled ($min–$max)';
  }

  @override
  String companionHitDiceInvalid(int min, int max) {
    return 'Enter a total between $min and $max.';
  }

  @override
  String companionImprovementsButton(int count) {
    return 'Ability improvements ($count)';
  }

  @override
  String companionImprovementsTitle(String name) {
    return 'Improvements of $name';
  }

  @override
  String companionImprovementsLeft(int points) {
    return '$points points left (+2 to one ability or +1 to two per improvement)';
  }

  @override
  String get companionImprovementsLess => 'Remove a point';

  @override
  String get companionImprovementsMore => 'Add a point';

  @override
  String get companionSaveDcShort => 'Save DC';

  @override
  String companionSaveDcOf(String name) {
    return 'Save DC of $name';
  }

  @override
  String companionAttackSave(int dc, String ability) {
    return 'Save DC $dc $ability';
  }

  @override
  String get changeDetailsCompanionAbility => 'Ability';

  @override
  String get changeDetailsCompanionArchetype => 'Archetype';

  @override
  String get changeDetailsCompanionHitDice => 'Hit dice roll';

  @override
  String get countersTitle => 'Counters';

  @override
  String counterSetTitle(String name) {
    return 'Set $name';
  }

  @override
  String get counterSetLabel => 'Value';

  @override
  String get counterSetTooltip => 'Set the value';

  @override
  String get counterIncrease => 'Add one';

  @override
  String get counterDecrease => 'Subtract one';

  @override
  String counterValueSemantics(String name, int value, int max) {
    return '$name: $value of $max';
  }

  @override
  String counterThresholdMark(int at) {
    return '$at+';
  }

  @override
  String counterActive(String labels) {
    return 'Active: $labels';
  }

  @override
  String counterCounts(String sources) {
    return 'Counts $sources';
  }

  @override
  String get counterSourceDamageTaken => 'damage taken';

  @override
  String get counterSourceDamageDealt => 'damage dealt';

  @override
  String get counterSourceDamagePrevented => 'damage prevented';

  @override
  String counterResets(String when) {
    return 'Resets: $when';
  }

  @override
  String counterIdleRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'after $count rounds without events',
      one: 'after 1 round without events',
    );
    return '$_temp0';
  }

  @override
  String get counterUpdated => 'Counter updated.';

  @override
  String counterAddDealt(int amount, String names) {
    return 'Add $amount to $names';
  }

  @override
  String counterAdded(String names) {
    return 'Added to $names.';
  }

  @override
  String get counterPreventedLabel => 'Prevented';

  @override
  String get counterPreventedAdd => 'Add prevented';

  @override
  String companionTurn(String turn) {
    String _temp0 = intl.Intl.selectLogic(turn, {
      'ownerTurn': 'Acts on your turn',
      'beforeOrAfterOwner': 'Acts just before or after you, as you choose',
      'other': '$turn',
    });
    return '$_temp0';
  }

  @override
  String companionCommand(String cost) {
    String _temp0 = intl.Intl.selectLogic(cost, {
      'none': 'Commanding it costs nothing',
      'bonusAction': 'Commanding it costs a bonus action',
      'ownerActionForReactionAttack':
          'Your action or bonus action lets it attack with its reaction',
      'other': '$cost',
    });
    return '$_temp0';
  }

  @override
  String companionCommandOncePerTurn(String command) {
    return '$command, once per turn';
  }

  @override
  String get companionWithoutOrders => 'Without orders';

  @override
  String get companionSharedTitle => 'Shared by all companions each round';

  @override
  String companionSharedLeft(String label, int left, int count) {
    return '$label: $left of $count';
  }

  @override
  String get companionSharedSpend => 'Spend';

  @override
  String companionSpellChannel(String excludeTouch) {
    String _temp0 = intl.Intl.selectLogic(excludeTouch, {
      'true': 'Your spells can be cast through it, except Touch range',
      'other': 'Your spells can be cast through it',
    });
    return '$_temp0';
  }

  @override
  String spellsThroughCompanion(String name) {
    return 'Through $name';
  }

  @override
  String get sheetSummarySenses => 'Senses';

  @override
  String get sheetSummaryAttacksPerAction => 'Attacks per action';

  @override
  String panelResultCounter(String name, int value, int total) {
    return '$name: +$value (now $total).';
  }

  @override
  String get counterActionFree => 'Free';

  @override
  String counterActionUses(int current, int max) {
    return '$current/$max uses';
  }

  @override
  String counterActionResult(
    String name,
    int value,
    String counter,
    int total,
  ) {
    return '$name: +$value to $counter ($total)';
  }

  @override
  String counterActionTooltip(String amount, String counter) {
    return 'Adds $amount to $counter';
  }

  @override
  String catalogBeastNameWithUsage(String name, String usage) {
    return '$name ($usage)';
  }

  @override
  String catalogBeastUsageRechargeRange(int min, int sides) {
    return 'Recharge $min–$sides';
  }

  @override
  String catalogBeastUsageRechargeOn(int value) {
    return 'Recharge $value';
  }

  @override
  String catalogBeastUsagePerDay(int max) {
    return '$max/Day';
  }

  @override
  String catalogBeastUsageShortRest(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max uses, recharge after a short or long rest',
      one: 'Recharges after a short or long rest',
    );
    return '$_temp0';
  }

  @override
  String catalogBeastUsageLongRest(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max uses, recharge after a long rest',
      one: 'Recharges after a long rest',
    );
    return '$_temp0';
  }

  @override
  String catalogBeastUsageOther(int max, String recharge) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max uses ($recharge)',
      one: '1 use ($recharge)',
    );
    return '$_temp0';
  }

  @override
  String get catalogOptionTitle => 'Option';

  @override
  String get catalogOptionSet => 'Set';

  @override
  String get catalogOptionCategory => 'Category';

  @override
  String get catalogOptionPrerequisites => 'Prerequisites';

  @override
  String get catalogOptionTrigger => 'Activates';

  @override
  String get catalogOptionRepeatable => 'Can be chosen more than once.';

  @override
  String get dnd5eNoticeNewDay => 'A new day dawns';

  @override
  String dnd5eNoticeTurn(String name) {
    return '$name\'s turn';
  }

  @override
  String panelBoxesTitleDie(String title, String die) {
    return '$title ($die)';
  }

  @override
  String panelBoxesSemantics(String title, int current, int max) {
    return '$title: $current of $max left';
  }

  @override
  String get panelStateEndsOnTurn => 'Ends when the turn passes';

  @override
  String get panelStateEndsOnEncounter => 'Ends with the fight';

  @override
  String panelStateRounds(int rounds) {
    return '$rounds rounds';
  }

  @override
  String panelTargetConcentration(String label) {
    return '$label · concentration';
  }

  @override
  String get panelTargetRemove => 'Remove';

  @override
  String get panelTargetChoose => 'Choose target';

  @override
  String panelTargetTitle(String label) {
    return 'Who is the target of $label?';
  }

  @override
  String get panelTargetFree => 'Another creature';

  @override
  String get panelTargetConfirm => 'Mark';

  @override
  String panelStoredRollUse(int value) {
    return 'Use the stored $value';
  }

  @override
  String get panelStoredRollsEmpty => 'No stored rolls left';

  @override
  String panelStoredRollsPending(String die) {
    return 'Roll $die after the rest and note the results in To do';
  }

  @override
  String panelCastFrom(int level) {
    return 'Your spells arrive at level $level';
  }

  @override
  String panelCastLevel(int level) {
    return 'Level $level';
  }

  @override
  String panelCastCost(int hitPoints) {
    return '−$hitPoints HP';
  }

  @override
  String panelCastSummary(int hpFrom, int hpTo, int usesFrom, int usesTo) {
    return 'HP $hpFrom → $hpTo · uses $usesFrom → $usesTo';
  }

  @override
  String get panelCastSpell => 'Which spell? (optional)';

  @override
  String get panelCastConfirm => 'Cast';

  @override
  String panelResultHitPointCast(int value) {
    return 'You cast paying $value HP';
  }

  @override
  String panelResultStoredRoll(int value) {
    return 'Stored roll used: $value';
  }

  @override
  String get vitalsAdjust => '± HP';

  @override
  String get vitalsAdjustTitle => 'Change hit points';

  @override
  String get vitalsAdjustHint => '−7 or +5';

  @override
  String get vitalsAdjustApply => 'Apply';
}
