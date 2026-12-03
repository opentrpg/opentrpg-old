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
  String get partyRosterEmpty => 'There are no active characters in the campaign.';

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
}
