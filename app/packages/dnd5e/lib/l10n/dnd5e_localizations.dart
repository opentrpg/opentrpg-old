import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'dnd5e_localizations_en.dart';
import 'dnd5e_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Dnd5eLocalizations
/// returned by `Dnd5eLocalizations.of(context)`.
///
/// Applications need to include `Dnd5eLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/dnd5e_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Dnd5eLocalizations.localizationsDelegates,
///   supportedLocales: Dnd5eLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Dnd5eLocalizations.supportedLocales
/// property.
abstract class Dnd5eLocalizations {
  Dnd5eLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Dnd5eLocalizations? of(BuildContext context) {
    return Localizations.of<Dnd5eLocalizations>(context, Dnd5eLocalizations);
  }

  static const LocalizationsDelegate<Dnd5eLocalizations> delegate =
      _Dnd5eLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @combatItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Combat items'**
  String get combatItemsTitle;

  /// No description provided for @combatItemsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the inventory. Retry'**
  String get combatItemsLoadError;

  /// No description provided for @combatItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No combat items.'**
  String get combatItemsEmpty;

  /// No description provided for @combatItemsUsed.
  ///
  /// In en, this message translates to:
  /// **'Used: {name}.'**
  String combatItemsUsed(String name);

  /// No description provided for @combatItemsEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get combatItemsEquipped;

  /// No description provided for @combatItemsCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges {charges}/{max}'**
  String combatItemsCharges(int charges, int max);

  /// No description provided for @combatItemsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity {quantity}'**
  String combatItemsQuantity(int quantity);

  /// No description provided for @combatItemsUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get combatItemsUse;

  /// No description provided for @partyRosterEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no active player characters in the campaign.'**
  String get partyRosterEmpty;

  /// No description provided for @partyMemberNoClass.
  ///
  /// In en, this message translates to:
  /// **'No class'**
  String get partyMemberNoClass;

  /// No description provided for @partyMemberHp.
  ///
  /// In en, this message translates to:
  /// **'HP {current} / {max}'**
  String partyMemberHp(int current, int max);

  /// No description provided for @partyMemberHpWithTemp.
  ///
  /// In en, this message translates to:
  /// **'HP {current} / {max} (+{temp} temp.)'**
  String partyMemberHpWithTemp(int current, int max, int temp);

  /// No description provided for @partyMemberConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration: {spell}'**
  String partyMemberConcentration(String spell);

  /// No description provided for @partyMemberInspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get partyMemberInspiration;

  /// No description provided for @partyMemberClassLevel.
  ///
  /// In en, this message translates to:
  /// **'{classes} · Level {level}'**
  String partyMemberClassLevel(String classes, int level);

  /// No description provided for @partyMemberStats.
  ///
  /// In en, this message translates to:
  /// **'AC {armorClass} · Init. {initiative} · Perc. {perception}'**
  String partyMemberStats(int armorClass, String initiative, int perception);

  /// No description provided for @partyMemberDeathSaves.
  ///
  /// In en, this message translates to:
  /// **'Death saves: {successes} successes · {failures} failures'**
  String partyMemberDeathSaves(int successes, int failures);

  /// No description provided for @partyMemberDead.
  ///
  /// In en, this message translates to:
  /// **'Dead'**
  String get partyMemberDead;

  /// No description provided for @partyMemberLevelUpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Level granted: goes up to level {level}'**
  String partyMemberLevelUpTooltip(int level);

  /// No description provided for @partyMemberLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String partyMemberLevelUp(int level);

  /// No description provided for @partyMemberPreparingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Preparing spells'**
  String get partyMemberPreparingTooltip;

  /// No description provided for @partyMemberPreparing.
  ///
  /// In en, this message translates to:
  /// **'Prepares'**
  String get partyMemberPreparing;

  /// No description provided for @partyMemberRestTooltip.
  ///
  /// In en, this message translates to:
  /// **'Asks for a {rest}'**
  String partyMemberRestTooltip(String rest);

  /// No description provided for @partyMemberShortRest.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get partyMemberShortRest;

  /// No description provided for @partyMemberLongRest.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get partyMemberLongRest;

  /// No description provided for @partyMemberExhaustion.
  ///
  /// In en, this message translates to:
  /// **'Exhaustion {level}'**
  String partyMemberExhaustion(int level);

  /// No description provided for @hpBarLabel.
  ///
  /// In en, this message translates to:
  /// **'HP bar'**
  String get hpBarLabel;

  /// No description provided for @hpBarValue.
  ///
  /// In en, this message translates to:
  /// **'{current} of {max}'**
  String hpBarValue(int current, int max);

  /// No description provided for @dmSheetDamaged.
  ///
  /// In en, this message translates to:
  /// **'{name} takes {amount} damage.'**
  String dmSheetDamaged(String name, int amount);

  /// No description provided for @dmSheetHealed.
  ///
  /// In en, this message translates to:
  /// **'{name} regains {amount} HP.'**
  String dmSheetHealed(String name, int amount);

  /// No description provided for @dmSheetTemporarySet.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP of {name}: {amount}.'**
  String dmSheetTemporarySet(String name, int amount);

  /// No description provided for @dmSheetMaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP of {name}'**
  String dmSheetMaxTitle(String name);

  /// No description provided for @dmSheetMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP (0 = back to the calculation)'**
  String get dmSheetMaxLabel;

  /// No description provided for @dmSheetSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get dmSheetSave;

  /// No description provided for @dmSheetMaxReset.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP calculated again.'**
  String get dmSheetMaxReset;

  /// No description provided for @dmSheetMaxUpdated.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP updated.'**
  String get dmSheetMaxUpdated;

  /// No description provided for @dmSheetConditionAdded.
  ///
  /// In en, this message translates to:
  /// **'Condition added: {name}.'**
  String dmSheetConditionAdded(String name);

  /// No description provided for @dmSheetConditionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Condition removed: {name}.'**
  String dmSheetConditionRemoved(String name);

  /// No description provided for @dmSheetNowNpc.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an NPC.'**
  String dmSheetNowNpc(String name);

  /// No description provided for @dmSheetNowOwnedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} now belongs to {player}.'**
  String dmSheetNowOwnedBy(String name, String player);

  /// No description provided for @dmSheetGone.
  ///
  /// In en, this message translates to:
  /// **'This character is no longer in the party.'**
  String get dmSheetGone;

  /// No description provided for @dmSheetNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get dmSheetNpc;

  /// No description provided for @dmSheetPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player: {name}'**
  String dmSheetPlayer(String name);

  /// No description provided for @dmSheetUnknownPlayer.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get dmSheetUnknownPlayer;

  /// No description provided for @dmSheetChangePlayer.
  ///
  /// In en, this message translates to:
  /// **'Change player'**
  String get dmSheetChangePlayer;

  /// No description provided for @dmSheetTemporarySuffix.
  ///
  /// In en, this message translates to:
  /// **' · {temp} temporary'**
  String dmSheetTemporarySuffix(int temp);

  /// No description provided for @dmSheetMaxButton.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get dmSheetMaxButton;

  /// No description provided for @dmSheetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get dmSheetAmount;

  /// No description provided for @dmSheetDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get dmSheetDamage;

  /// No description provided for @dmSheetHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get dmSheetHeal;

  /// No description provided for @dmSheetSetTemporary.
  ///
  /// In en, this message translates to:
  /// **'Set temporary'**
  String get dmSheetSetTemporary;

  /// No description provided for @dmSheetConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get dmSheetConditions;

  /// No description provided for @dmSheetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get dmSheetRemove;

  /// No description provided for @dmSheetNoConditions.
  ///
  /// In en, this message translates to:
  /// **'No conditions.'**
  String get dmSheetNoConditions;

  /// No description provided for @dmSheetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dmSheetAdd;

  /// No description provided for @dmSheetOpenFull.
  ///
  /// In en, this message translates to:
  /// **'View full sheet'**
  String get dmSheetOpenFull;

  /// No description provided for @campaignRulesForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or a DM can change the campaign rules.'**
  String get campaignRulesForbidden;

  /// No description provided for @campaignRulesHpModesTitle.
  ///
  /// In en, this message translates to:
  /// **'Level-up hit points'**
  String get campaignRulesHpModesTitle;

  /// No description provided for @campaignRulesHpModesHint.
  ///
  /// In en, this message translates to:
  /// **'The ways to gain hit points players may use. At least one stays on.'**
  String get campaignRulesHpModesHint;

  /// No description provided for @todoLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up to {level}'**
  String todoLevelUp(int level);

  /// No description provided for @levelUpStepFraction.
  ///
  /// In en, this message translates to:
  /// **'{step} / {total}'**
  String levelUpStepFraction(int step, int total);

  /// No description provided for @levelUpCardTitle.
  ///
  /// In en, this message translates to:
  /// **'You can go up to level {level}!'**
  String levelUpCardTitle(String level);

  /// No description provided for @partyWhoAll.
  ///
  /// In en, this message translates to:
  /// **'all player characters ({count})'**
  String partyWhoAll(int count);

  /// No description provided for @partyWhoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} characters'**
  String partyWhoCount(int count);

  /// No description provided for @partyRestTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, short{Short rest} other{Long rest}}'**
  String partyRestTitle(String kind);

  /// No description provided for @partyRestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Declare a {kind, select, short{short rest} other{long rest}} for {who}?'**
  String partyRestConfirm(String kind, String who);

  /// No description provided for @partyRestConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get partyRestConfirmButton;

  /// No description provided for @partyRestApplied.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, short{Short rest} other{Long rest}} applied to {who}.'**
  String partyRestApplied(String kind, String who);

  /// No description provided for @partyGrantLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Grant level'**
  String get partyGrantLevelTitle;

  /// No description provided for @partyGrantLevelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Grant the next level to {who}? Each player will choose it from their session; anyone who already has a pending level does not get another.'**
  String partyGrantLevelConfirm(String who);

  /// No description provided for @partyGrantLevelConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get partyGrantLevelConfirmButton;

  /// No description provided for @partyGrantLevelDone.
  ///
  /// In en, this message translates to:
  /// **'Level granted to {who}.'**
  String partyGrantLevelDone(String who);

  /// No description provided for @partyNewDayTitle.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get partyNewDayTitle;

  /// No description provided for @partyNewDayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start a new day for {who}? Resources that recover at dawn or each day come back.'**
  String partyNewDayConfirm(String who);

  /// No description provided for @partyNewDayConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Start day'**
  String get partyNewDayConfirmButton;

  /// No description provided for @partyNewDayDone.
  ///
  /// In en, this message translates to:
  /// **'New day for {who}.'**
  String partyNewDayDone(String who);

  /// No description provided for @partyMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent.'**
  String get partyMessageSent;

  /// No description provided for @partyMessagesSent.
  ///
  /// In en, this message translates to:
  /// **'Messages sent.'**
  String get partyMessagesSent;

  /// No description provided for @partyTitle.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get partyTitle;

  /// No description provided for @partyNpcsLink.
  ///
  /// In en, this message translates to:
  /// **'NPCs ({count})'**
  String partyNpcsLink(int count);

  /// No description provided for @partyRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get partyRetry;

  /// No description provided for @partyActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Party actions'**
  String get partyActionsTitle;

  /// No description provided for @partyActionShortRest.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get partyActionShortRest;

  /// No description provided for @partyActionLongRest.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get partyActionLongRest;

  /// No description provided for @partyActionGrantLevel.
  ///
  /// In en, this message translates to:
  /// **'Grant level'**
  String get partyActionGrantLevel;

  /// No description provided for @partyActionNewDay.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get partyActionNewDay;

  /// No description provided for @partyActionMessage.
  ///
  /// In en, this message translates to:
  /// **'Secret message'**
  String get partyActionMessage;

  /// No description provided for @partyActionCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get partyActionCombat;

  /// No description provided for @partyActionDice.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get partyActionDice;

  /// No description provided for @partyClearSelection.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected · Clear selection} other{{count} selected · Clear selection}}'**
  String partyClearSelection(int count);

  /// No description provided for @encounterNoMapsTitle.
  ///
  /// In en, this message translates to:
  /// **'This campaign has no maps'**
  String get encounterNoMapsTitle;

  /// No description provided for @encounterNoMapsMessage.
  ///
  /// In en, this message translates to:
  /// **'The combat runs on the map table, with the map in the middle and the initiative beside it. Upload a map in Maps to bring it to the table.'**
  String get encounterNoMapsMessage;

  /// No description provided for @encounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get encounterTitle;

  /// No description provided for @encounterRollMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everyone has an initiative.} =1{The initiative of one player is missing: they can type it on their phone, or write it on their row.} other{The initiatives of {count} players are missing: they can type them on their phones, or write them on their rows.}}'**
  String encounterRollMissing(int count);

  /// No description provided for @encounterRolled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Initiative rolled.} other{Initiative rolled for {count}.}}'**
  String encounterRolled(int count);

  /// No description provided for @encounterRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from the combat'**
  String get encounterRemoveTitle;

  /// No description provided for @encounterRemoveCreature.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves the combat with its hit points and its initiative. To bring it back, add it again.'**
  String encounterRemoveCreature(String name);

  /// No description provided for @encounterRemoveCharacter.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves the combat; the hit points stay on the sheet.'**
  String encounterRemoveCharacter(String name);

  /// No description provided for @encounterRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get encounterRemoveConfirm;

  /// No description provided for @encounterRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} left the combat.'**
  String encounterRemoved(String name);

  /// No description provided for @encounterEnd.
  ///
  /// In en, this message translates to:
  /// **'End combat'**
  String get encounterEnd;

  /// No description provided for @encounterEndMessage.
  ///
  /// In en, this message translates to:
  /// **'Monsters and NPCs that are not allies leave. The party stays, without initiative, ready for the next combat. Nobody loses hit points.'**
  String get encounterEndMessage;

  /// No description provided for @encounterEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get encounterEndConfirm;

  /// No description provided for @encounterEnded.
  ///
  /// In en, this message translates to:
  /// **'Combat ended.'**
  String get encounterEnded;

  /// No description provided for @encounterCloseSheet.
  ///
  /// In en, this message translates to:
  /// **'Close the sheet'**
  String get encounterCloseSheet;

  /// No description provided for @encounterCombatantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} combatants'**
  String encounterCombatantsCount(int count);

  /// No description provided for @encounterHideInitiative.
  ///
  /// In en, this message translates to:
  /// **'Hide the initiative'**
  String get encounterHideInitiative;

  /// No description provided for @encounterShowInitiative.
  ///
  /// In en, this message translates to:
  /// **'Show the initiative'**
  String get encounterShowInitiative;

  /// No description provided for @encounterPreviousTurn.
  ///
  /// In en, this message translates to:
  /// **'Previous turn (Shift+T)'**
  String get encounterPreviousTurn;

  /// No description provided for @encounterFirstTurn.
  ///
  /// In en, this message translates to:
  /// **'First turn'**
  String get encounterFirstTurn;

  /// No description provided for @encounterFirstTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'First turn (T)'**
  String get encounterFirstTurnTooltip;

  /// No description provided for @encounterNextTurn.
  ///
  /// In en, this message translates to:
  /// **'Next turn'**
  String get encounterNextTurn;

  /// No description provided for @encounterNextTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next turn (T)'**
  String get encounterNextTurnTooltip;

  /// No description provided for @encounterStart.
  ///
  /// In en, this message translates to:
  /// **'Start combat'**
  String get encounterStart;

  /// No description provided for @encounterRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String encounterRound(int round);

  /// No description provided for @encounterTurnOf.
  ///
  /// In en, this message translates to:
  /// **'Turn of'**
  String get encounterTurnOf;

  /// No description provided for @encounterTurnPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Ready for the first turn} =1{1 initiative missing} other{{count} initiatives missing}}'**
  String encounterTurnPending(int count);

  /// No description provided for @encounterInitiativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get encounterInitiativeTitle;

  /// No description provided for @encounterRollTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rolls it for monsters and NPCs ({shortcut}); the players type theirs on their phone or you write it on their row'**
  String encounterRollTooltip(String shortcut);

  /// No description provided for @encounterRollButton.
  ///
  /// In en, this message translates to:
  /// **'Roll initiative'**
  String get encounterRollButton;

  /// No description provided for @encounterNobodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody in combat'**
  String get encounterNobodyTitle;

  /// No description provided for @encounterNobodyMessage.
  ///
  /// In en, this message translates to:
  /// **'Start with the party, then add the monsters.'**
  String get encounterNobodyMessage;

  /// No description provided for @encounterAddParty.
  ///
  /// In en, this message translates to:
  /// **'Add the party'**
  String get encounterAddParty;

  /// No description provided for @encounterAddCreature.
  ///
  /// In en, this message translates to:
  /// **'+ Monster'**
  String get encounterAddCreature;

  /// No description provided for @encounterAddGroup.
  ///
  /// In en, this message translates to:
  /// **'+ Whole party'**
  String get encounterAddGroup;

  /// No description provided for @encounterAddMenu.
  ///
  /// In en, this message translates to:
  /// **'Add to the fight'**
  String get encounterAddMenu;

  /// No description provided for @encounterShortcutShiftT.
  ///
  /// In en, this message translates to:
  /// **'Shift+T'**
  String get encounterShortcutShiftT;

  /// No description provided for @encounterShortcutShiftI.
  ///
  /// In en, this message translates to:
  /// **'Shift+I'**
  String get encounterShortcutShiftI;

  /// No description provided for @encounterHintGroupFight.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get encounterHintGroupFight;

  /// No description provided for @encounterHintGroupWindows.
  ///
  /// In en, this message translates to:
  /// **'Table windows'**
  String get encounterHintGroupWindows;

  /// No description provided for @encounterHintNext.
  ///
  /// In en, this message translates to:
  /// **'Next turn (the first one, if it has not started)'**
  String get encounterHintNext;

  /// No description provided for @encounterHintPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous turn'**
  String get encounterHintPrevious;

  /// No description provided for @encounterHintRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll the initiative of monsters and NPCs'**
  String get encounterHintRoll;

  /// No description provided for @encounterHintEscWide.
  ///
  /// In en, this message translates to:
  /// **'Close the open sheet or the window in front'**
  String get encounterHintEscWide;

  /// No description provided for @encounterHintEscNarrow.
  ///
  /// In en, this message translates to:
  /// **'Close the open sheet'**
  String get encounterHintEscNarrow;

  /// No description provided for @encounterHintToggleWindow.
  ///
  /// In en, this message translates to:
  /// **'Open or close {tool}'**
  String encounterHintToggleWindow(String tool);

  /// No description provided for @encounterHintPinKey.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get encounterHintPinKey;

  /// No description provided for @encounterHintPin.
  ///
  /// In en, this message translates to:
  /// **'Pin the window in the panel beside the map, below the others; again, to release it'**
  String get encounterHintPin;

  /// No description provided for @encounterHintDividersKey.
  ///
  /// In en, this message translates to:
  /// **'Dividers'**
  String get encounterHintDividersKey;

  /// No description provided for @encounterHintDividers.
  ///
  /// In en, this message translates to:
  /// **'Change the width of the panel and the height of each pinned window'**
  String get encounterHintDividers;

  /// No description provided for @encounterHintMemoryKey.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get encounterHintMemoryKey;

  /// No description provided for @encounterHintMemory.
  ///
  /// In en, this message translates to:
  /// **'Each window remembers where it was left, its size and whether it was open'**
  String get encounterHintMemory;

  /// No description provided for @toolRailInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get toolRailInitiative;

  /// No description provided for @toolRailCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get toolRailCharacters;

  /// No description provided for @toolRailDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get toolRailDocuments;

  /// No description provided for @toolRailNpc.
  ///
  /// In en, this message translates to:
  /// **'Quick NPC'**
  String get toolRailNpc;

  /// No description provided for @toolRailImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get toolRailImages;

  /// No description provided for @toolRailRolls.
  ///
  /// In en, this message translates to:
  /// **'Rolls'**
  String get toolRailRolls;

  /// No description provided for @toolRailButton.
  ///
  /// In en, this message translates to:
  /// **'{tool} · {shortcut}'**
  String toolRailButton(String tool, String shortcut);

  /// No description provided for @toolRailShow.
  ///
  /// In en, this message translates to:
  /// **'Show the tools'**
  String get toolRailShow;

  /// No description provided for @toolRailFold.
  ///
  /// In en, this message translates to:
  /// **'Fold the tools'**
  String get toolRailFold;

  /// No description provided for @toolRailHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Table tools · ?'**
  String get toolRailHelpTooltip;

  /// No description provided for @toolRailHelpShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get toolRailHelpShortcuts;

  /// No description provided for @toolRailHelpClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get toolRailHelpClose;

  /// No description provided for @toolRailHelpToggleKey.
  ///
  /// In en, this message translates to:
  /// **'open or close this window'**
  String get toolRailHelpToggleKey;

  /// No description provided for @toolRailHelpPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get toolRailHelpPin;

  /// No description provided for @toolRailHelpPinDoes.
  ///
  /// In en, this message translates to:
  /// **'pins it in the panel beside the map, below the ones already there (without a panel, it opens on the nearest side); the map shrinks only once to make room. Again, it releases it and it floats where it was.'**
  String get toolRailHelpPinDoes;

  /// No description provided for @toolRailHelpWindow.
  ///
  /// In en, this message translates to:
  /// **'The window'**
  String get toolRailHelpWindow;

  /// No description provided for @toolRailHelpWindowDoes.
  ///
  /// In en, this message translates to:
  /// **'moves by its title and resizes by the corner; pinned, by the dividers of the panel. It always remembers where it was left, its size and whether it was open.'**
  String get toolRailHelpWindowDoes;

  /// No description provided for @toolRailHelpInitiativePurpose.
  ///
  /// In en, this message translates to:
  /// **'The order of the combat: who plays and when, with the hit points of each one.'**
  String get toolRailHelpInitiativePurpose;

  /// No description provided for @toolRailHelpInitiativeNextDoes.
  ///
  /// In en, this message translates to:
  /// **'moves to the next one; to the first one, if it has not started.'**
  String get toolRailHelpInitiativeNextDoes;

  /// No description provided for @toolRailHelpInitiativeRollDoes.
  ///
  /// In en, this message translates to:
  /// **'rolls it for monsters and NPCs; the players type theirs on their phone or you write it on their row.'**
  String get toolRailHelpInitiativeRollDoes;

  /// No description provided for @toolRailHelpInitiativeEndDoes.
  ///
  /// In en, this message translates to:
  /// **'removes the monsters and leaves the party ready for the next one.'**
  String get toolRailHelpInitiativeEndDoes;

  /// No description provided for @toolRailHelpFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get toolRailHelpFilter;

  /// No description provided for @toolRailHelpFilterDoes.
  ///
  /// In en, this message translates to:
  /// **'shows only the allies, the neutrals or the enemies.'**
  String get toolRailHelpFilterDoes;

  /// No description provided for @toolRailHelpRow.
  ///
  /// In en, this message translates to:
  /// **'A row'**
  String get toolRailHelpRow;

  /// No description provided for @toolRailHelpRowDoes.
  ///
  /// In en, this message translates to:
  /// **'opens its sheet on the right; Ctrl+click adds another and Shift+click, a range.'**
  String get toolRailHelpRowDoes;

  /// No description provided for @toolRailHelpAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Monster, + Whole party'**
  String get toolRailHelpAdd;

  /// No description provided for @toolRailHelpAddDoes.
  ///
  /// In en, this message translates to:
  /// **'add combatants.'**
  String get toolRailHelpAddDoes;

  /// No description provided for @toolRailHelpTurnsKey.
  ///
  /// In en, this message translates to:
  /// **'T / Shift+T'**
  String get toolRailHelpTurnsKey;

  /// No description provided for @toolRailHelpTurnsKeyDoes.
  ///
  /// In en, this message translates to:
  /// **'next turn / previous turn'**
  String get toolRailHelpTurnsKeyDoes;

  /// No description provided for @toolRailHelpRollKeyDoes.
  ///
  /// In en, this message translates to:
  /// **'roll the initiative'**
  String get toolRailHelpRollKeyDoes;

  /// No description provided for @toolRailHelpEscKeyDoes.
  ///
  /// In en, this message translates to:
  /// **'close the open sheet'**
  String get toolRailHelpEscKeyDoes;

  /// No description provided for @toolRailHelpCharactersPurpose.
  ///
  /// In en, this message translates to:
  /// **'The characters of the campaign: the players first, then the NPCs.'**
  String get toolRailHelpCharactersPurpose;

  /// No description provided for @toolRailHelpCharactersAddDoes.
  ///
  /// In en, this message translates to:
  /// **'adds the character to the combat.'**
  String get toolRailHelpCharactersAddDoes;

  /// No description provided for @toolRailHelpInCombat.
  ///
  /// In en, this message translates to:
  /// **'In combat'**
  String get toolRailHelpInCombat;

  /// No description provided for @toolRailHelpInCombatDoes.
  ///
  /// In en, this message translates to:
  /// **'is already fighting: it is not added twice.'**
  String get toolRailHelpInCombatDoes;

  /// No description provided for @toolRailHelpDocumentsPurpose.
  ///
  /// In en, this message translates to:
  /// **'The PDFs of the library, with the ones recommended for the campaign first.'**
  String get toolRailHelpDocumentsPurpose;

  /// No description provided for @toolRailHelpSearch.
  ///
  /// In en, this message translates to:
  /// **'Search document'**
  String get toolRailHelpSearch;

  /// No description provided for @toolRailHelpSearchDoes.
  ///
  /// In en, this message translates to:
  /// **'filters the list by title.'**
  String get toolRailHelpSearchDoes;

  /// No description provided for @toolRailHelpDocument.
  ///
  /// In en, this message translates to:
  /// **'A document'**
  String get toolRailHelpDocument;

  /// No description provided for @toolRailHelpDocumentDoes.
  ///
  /// In en, this message translates to:
  /// **'opens it here, with its pages, the zoom and \"Go to page\".'**
  String get toolRailHelpDocumentDoes;

  /// No description provided for @toolRailHelpMagnifier.
  ///
  /// In en, this message translates to:
  /// **'Magnifier'**
  String get toolRailHelpMagnifier;

  /// No description provided for @toolRailHelpMagnifierDoes.
  ///
  /// In en, this message translates to:
  /// **'searches for words inside the PDF.'**
  String get toolRailHelpMagnifierDoes;

  /// No description provided for @toolRailHelpBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get toolRailHelpBack;

  /// No description provided for @toolRailHelpBackDoes.
  ///
  /// In en, this message translates to:
  /// **'returns to the documents; closing and opening keeps the same one.'**
  String get toolRailHelpBackDoes;

  /// No description provided for @toolRailHelpFindKeyDoes.
  ///
  /// In en, this message translates to:
  /// **'search in the open PDF'**
  String get toolRailHelpFindKeyDoes;

  /// No description provided for @toolRailHelpNpcPurpose.
  ///
  /// In en, this message translates to:
  /// **'An NPC made up in a moment: name and race, for when the players ask.'**
  String get toolRailHelpNpcPurpose;

  /// No description provided for @toolRailHelpAnother.
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get toolRailHelpAnother;

  /// No description provided for @toolRailHelpAnotherDoes.
  ///
  /// In en, this message translates to:
  /// **'makes up another name (and another race, if it is not locked).'**
  String get toolRailHelpAnotherDoes;

  /// No description provided for @toolRailHelpPadlock.
  ///
  /// In en, this message translates to:
  /// **'Padlock'**
  String get toolRailHelpPadlock;

  /// No description provided for @toolRailHelpPadlockDoes.
  ///
  /// In en, this message translates to:
  /// **'locks the race: \"Another\" only changes the name.'**
  String get toolRailHelpPadlockDoes;

  /// No description provided for @toolRailHelpSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get toolRailHelpSave;

  /// No description provided for @toolRailHelpSaveDoes.
  ///
  /// In en, this message translates to:
  /// **'creates the NPC in the campaign; the class and the rest are completed on its sheet.'**
  String get toolRailHelpSaveDoes;

  /// No description provided for @toolRailHelpImagesPurpose.
  ///
  /// In en, this message translates to:
  /// **'Images from this computer (portraits, objects, buildings) to show on the projector. The list is kept on this computer for the campaign; it is not uploaded to the server.'**
  String get toolRailHelpImagesPurpose;

  /// No description provided for @toolRailHelpImagesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add image from the computer'**
  String get toolRailHelpImagesAdd;

  /// No description provided for @toolRailHelpImagesAddDoes.
  ///
  /// In en, this message translates to:
  /// **'picks a file and adds it to the list.'**
  String get toolRailHelpImagesAddDoes;

  /// No description provided for @toolRailHelpImage.
  ///
  /// In en, this message translates to:
  /// **'An image'**
  String get toolRailHelpImage;

  /// No description provided for @toolRailHelpImageDoes.
  ///
  /// In en, this message translates to:
  /// **'shows it whole on the projector, which has to be on (it is turned on with \"Bring to the table\" on the map). The one on the table has a violet border.'**
  String get toolRailHelpImageDoes;

  /// No description provided for @toolRailHelpImageOnTable.
  ///
  /// In en, this message translates to:
  /// **'The image on the table'**
  String get toolRailHelpImageOnTable;

  /// No description provided for @toolRailHelpImageOnTableDoes.
  ///
  /// In en, this message translates to:
  /// **'another tap takes it off: the previous map comes back, or the waiting screen.'**
  String get toolRailHelpImageOnTableDoes;

  /// No description provided for @toolRailHelpImageRemoveDoes.
  ///
  /// In en, this message translates to:
  /// **'removes it from the list (the file is not touched).'**
  String get toolRailHelpImageRemoveDoes;

  /// No description provided for @toolRailHelpBring.
  ///
  /// In en, this message translates to:
  /// **'Bring to the table'**
  String get toolRailHelpBring;

  /// No description provided for @toolRailHelpBringDoes.
  ///
  /// In en, this message translates to:
  /// **'on the map, puts the map back on the projector.'**
  String get toolRailHelpBringDoes;

  /// No description provided for @toolRailHelpRollsPurpose.
  ///
  /// In en, this message translates to:
  /// **'The history of the players rolls, live: who rolled, for what and how much they got, with the time. The server remembers the last ones of the campaign until it restarts.'**
  String get toolRailHelpRollsPurpose;

  /// No description provided for @toolRailHelpRollsTotal.
  ///
  /// In en, this message translates to:
  /// **'Number on the right'**
  String get toolRailHelpRollsTotal;

  /// No description provided for @toolRailHelpRollsTotalDoes.
  ///
  /// In en, this message translates to:
  /// **'the total; gold if it was a critical hit, red if it was a fumble.'**
  String get toolRailHelpRollsTotalDoes;

  /// No description provided for @toolRailHelpRollsDetail.
  ///
  /// In en, this message translates to:
  /// **'Below the name'**
  String get toolRailHelpRollsDetail;

  /// No description provided for @toolRailHelpRollsDetailDoes.
  ///
  /// In en, this message translates to:
  /// **'the time, the expression and the dice that came up.'**
  String get toolRailHelpRollsDetailDoes;

  /// No description provided for @attitudeAlly.
  ///
  /// In en, this message translates to:
  /// **'Ally'**
  String get attitudeAlly;

  /// No description provided for @attitudeNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get attitudeNeutral;

  /// No description provided for @attitudeEnemy.
  ///
  /// In en, this message translates to:
  /// **'Enemy'**
  String get attitudeEnemy;

  /// No description provided for @attitudeAllies.
  ///
  /// In en, this message translates to:
  /// **'Allies'**
  String get attitudeAllies;

  /// No description provided for @attitudeNeutrals.
  ///
  /// In en, this message translates to:
  /// **'Neutrals'**
  String get attitudeNeutrals;

  /// No description provided for @attitudeEnemies.
  ///
  /// In en, this message translates to:
  /// **'Enemies'**
  String get attitudeEnemies;

  /// No description provided for @attitudeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get attitudeAll;

  /// No description provided for @attitudeLocked.
  ///
  /// In en, this message translates to:
  /// **'The characters of the players are always allies'**
  String get attitudeLocked;

  /// No description provided for @attitudeFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{label}: {count}'**
  String attitudeFilterCount(String label, int count);

  /// No description provided for @combatantKindCreature.
  ///
  /// In en, this message translates to:
  /// **'Monster'**
  String get combatantKindCreature;

  /// No description provided for @combatantKindNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get combatantKindNpc;

  /// No description provided for @combatantKindCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get combatantKindCharacter;

  /// No description provided for @combatantDownCreature.
  ///
  /// In en, this message translates to:
  /// **'Dead'**
  String get combatantDownCreature;

  /// No description provided for @combatantDownCharacter.
  ///
  /// In en, this message translates to:
  /// **'Unconscious'**
  String get combatantDownCharacter;

  /// No description provided for @combatantInitiativeChange.
  ///
  /// In en, this message translates to:
  /// **'Change initiative'**
  String get combatantInitiativeChange;

  /// No description provided for @combatantInitiativeLabel.
  ///
  /// In en, this message translates to:
  /// **'Initiative {value}'**
  String combatantInitiativeLabel(String value);

  /// No description provided for @combatantInitiativeUnrolled.
  ///
  /// In en, this message translates to:
  /// **'not rolled'**
  String get combatantInitiativeUnrolled;

  /// No description provided for @combatantHpLabel.
  ///
  /// In en, this message translates to:
  /// **'HP {current} of {max}'**
  String combatantHpLabel(int current, int max);

  /// No description provided for @combatantActive.
  ///
  /// In en, this message translates to:
  /// **'It is their turn'**
  String get combatantActive;

  /// No description provided for @combatantTemporary.
  ///
  /// In en, this message translates to:
  /// **'+{amount} temp'**
  String combatantTemporary(int amount);

  /// No description provided for @combatantHpBarLabel.
  ///
  /// In en, this message translates to:
  /// **'HP bar'**
  String get combatantHpBarLabel;

  /// No description provided for @combatantHpBarValue.
  ///
  /// In en, this message translates to:
  /// **'{temp, plural, =0{{current} of {max}} other{{current} of {max}, {temp} temporary}}'**
  String combatantHpBarValue(int current, int max, int temp);

  /// No description provided for @combatantHpOutOf.
  ///
  /// In en, this message translates to:
  /// **'/ {max} HP'**
  String combatantHpOutOf(int max);

  /// No description provided for @combatantTemporaryFigure.
  ///
  /// In en, this message translates to:
  /// **'Temporary: {amount}'**
  String combatantTemporaryFigure(int amount);

  /// No description provided for @combatantSheetNoClass.
  ///
  /// In en, this message translates to:
  /// **'No class'**
  String get combatantSheetNoClass;

  /// No description provided for @combatantSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{kind} · {classes} · Level {level}'**
  String combatantSheetSubtitle(String kind, String classes, int level);

  /// No description provided for @combatantSheetAc.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get combatantSheetAc;

  /// No description provided for @combatantSheetSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get combatantSheetSpeed;

  /// No description provided for @combatantSheetInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get combatantSheetInitiative;

  /// No description provided for @combatantSheetLoadError.
  ///
  /// In en, this message translates to:
  /// **'The creature sheet could not be loaded.'**
  String get combatantSheetLoadError;

  /// No description provided for @combatantSheetOpenFull.
  ///
  /// In en, this message translates to:
  /// **'View full sheet'**
  String get combatantSheetOpenFull;

  /// No description provided for @hpBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hit point change} other{Hit point change for {count} combatants}}'**
  String hpBlockTitle(int count);

  /// No description provided for @hpBlockHint.
  ///
  /// In en, this message translates to:
  /// **'-7, +5 or t8 and Enter'**
  String get hpBlockHint;

  /// No description provided for @hpBlockDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get hpBlockDamage;

  /// No description provided for @hpBlockHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get hpBlockHeal;

  /// No description provided for @hpBlockTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary'**
  String get hpBlockTemporary;

  /// No description provided for @hpBlockRules.
  ///
  /// In en, this message translates to:
  /// **'Damage uses up the temporary hit points first. Temporary hit points do not stack: the higher stays.'**
  String get hpBlockRules;

  /// No description provided for @hpBlockUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last change'**
  String get hpBlockUndo;

  /// No description provided for @hpBlockUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone: {description}'**
  String hpBlockUndone(String description);

  /// No description provided for @hpBlockErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type an amount.'**
  String get hpBlockErrorEmpty;

  /// No description provided for @hpBlockErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'Type -7 for damage, +5 to heal or t8 for temporary hit points (up to {max}).'**
  String hpBlockErrorFormat(int max);

  /// No description provided for @hpBlockDescribeDamage.
  ///
  /// In en, this message translates to:
  /// **'−{amount} damage to {who}'**
  String hpBlockDescribeDamage(int amount, String who);

  /// No description provided for @hpBlockDescribeHeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount} healing to {who}'**
  String hpBlockDescribeHeal(int amount, String who);

  /// No description provided for @hpBlockDescribeTemporary.
  ///
  /// In en, this message translates to:
  /// **'{amount} temporary to {who}'**
  String hpBlockDescribeTemporary(int amount, String who);

  /// No description provided for @addCombatantCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get addCombatantCancel;

  /// No description provided for @addCreatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Add monster'**
  String get addCreatureTitle;

  /// No description provided for @addCreatureSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name (any language) or type'**
  String get addCreatureSearch;

  /// No description provided for @addCreatureLoadError.
  ///
  /// In en, this message translates to:
  /// **'The compendium could not be loaded. Retry'**
  String get addCreatureLoadError;

  /// No description provided for @addCreatureNone.
  ///
  /// In en, this message translates to:
  /// **'No creature matches.'**
  String get addCreatureNone;

  /// No description provided for @addCreatureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{source} · {type} · CR {rating} · AC {armorClass} · {hitPoints} HP'**
  String addCreatureSubtitle(
    String source,
    String type,
    String rating,
    int armorClass,
    int hitPoints,
  );

  /// No description provided for @addCreatureCount.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get addCreatureCount;

  /// No description provided for @addCreatureLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get addCreatureLess;

  /// No description provided for @addCreatureMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get addCreatureMore;

  /// No description provided for @addCreatureAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addCreatureAdd;

  /// No description provided for @addCreatureAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String addCreatureAddCount(int count);

  /// No description provided for @addCharacterLoadError.
  ///
  /// In en, this message translates to:
  /// **'The party could not be loaded.'**
  String get addCharacterLoadError;

  /// No description provided for @addGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to the combat'**
  String get addGroupTitle;

  /// No description provided for @addGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'All the active characters are already in the combat.'**
  String get addGroupEmpty;

  /// No description provided for @addGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add} other{Add {count}}}'**
  String addGroupConfirm(int count);

  /// No description provided for @addCharacterNpcClasses.
  ///
  /// In en, this message translates to:
  /// **'NPC · {classes}'**
  String addCharacterNpcClasses(String classes);

  /// No description provided for @addCharacterPlayerClasses.
  ///
  /// In en, this message translates to:
  /// **'{player} · {classes}'**
  String addCharacterPlayerClasses(String player, String classes);

  /// No description provided for @addCharacterPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get addCharacterPlayer;

  /// No description provided for @initiativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Initiative of {name}'**
  String initiativeTitle(String name);

  /// No description provided for @initiativeBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus {bonus}'**
  String initiativeBonus(String bonus);

  /// No description provided for @initiativeClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get initiativeClear;

  /// No description provided for @initiativeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get initiativeCancel;

  /// No description provided for @initiativeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get initiativeSave;

  /// No description provided for @ownInitiativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll for initiative'**
  String get ownInitiativeTitle;

  /// No description provided for @ownInitiativeHint.
  ///
  /// In en, this message translates to:
  /// **'{name}: type your total (d20 {bonus}).'**
  String ownInitiativeHint(String name, String bonus);

  /// No description provided for @ownInitiativeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get ownInitiativeSend;

  /// No description provided for @ownInitiativeSent.
  ///
  /// In en, this message translates to:
  /// **'Initiative sent.'**
  String get ownInitiativeSent;

  /// No description provided for @combatantWaitingRoll.
  ///
  /// In en, this message translates to:
  /// **'Waiting for their roll'**
  String get combatantWaitingRoll;

  /// No description provided for @charactersWindowLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Retry'**
  String get charactersWindowLoadError;

  /// No description provided for @charactersWindowEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No characters'**
  String get charactersWindowEmptyTitle;

  /// No description provided for @charactersWindowEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The campaign has no active characters.'**
  String get charactersWindowEmptyMessage;

  /// No description provided for @charactersWindowPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get charactersWindowPlayers;

  /// No description provided for @charactersWindowNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get charactersWindowNpc;

  /// No description provided for @charactersWindowHeading.
  ///
  /// In en, this message translates to:
  /// **'{title} · {count}'**
  String charactersWindowHeading(String title, int count);

  /// No description provided for @charactersWindowNoClass.
  ///
  /// In en, this message translates to:
  /// **'No class'**
  String get charactersWindowNoClass;

  /// No description provided for @charactersWindowPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get charactersWindowPlayer;

  /// No description provided for @charactersWindowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{who} · {classes} · Level {level}'**
  String charactersWindowSubtitle(String who, String classes, int level);

  /// No description provided for @charactersWindowFighting.
  ///
  /// In en, this message translates to:
  /// **'Already in the combat'**
  String get charactersWindowFighting;

  /// No description provided for @charactersWindowAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the combat'**
  String get charactersWindowAdd;

  /// No description provided for @npcGeneratorSavedJoined.
  ///
  /// In en, this message translates to:
  /// **'Saved and added to the combat: {name}'**
  String npcGeneratorSavedJoined(String name);

  /// No description provided for @npcGeneratorSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {name}'**
  String npcGeneratorSaved(String name);

  /// No description provided for @npcGeneratorOpenSheet.
  ///
  /// In en, this message translates to:
  /// **'Open sheet'**
  String get npcGeneratorOpenSheet;

  /// No description provided for @npcGeneratorRacesError.
  ///
  /// In en, this message translates to:
  /// **'The races could not be loaded. Retry'**
  String get npcGeneratorRacesError;

  /// No description provided for @npcGeneratorNoRaces.
  ///
  /// In en, this message translates to:
  /// **'The campaign has no races available.'**
  String get npcGeneratorNoRaces;

  /// No description provided for @npcGeneratorName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get npcGeneratorName;

  /// No description provided for @npcGeneratorAgainLocked.
  ///
  /// In en, this message translates to:
  /// **'Another name'**
  String get npcGeneratorAgainLocked;

  /// No description provided for @npcGeneratorAgain.
  ///
  /// In en, this message translates to:
  /// **'Another name and another race'**
  String get npcGeneratorAgain;

  /// No description provided for @npcGeneratorRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get npcGeneratorRace;

  /// No description provided for @npcGeneratorUnlock.
  ///
  /// In en, this message translates to:
  /// **'Race locked: \"Another\" only changes the name'**
  String get npcGeneratorUnlock;

  /// No description provided for @npcGeneratorLock.
  ///
  /// In en, this message translates to:
  /// **'Lock the race'**
  String get npcGeneratorLock;

  /// No description provided for @npcGeneratorLater.
  ///
  /// In en, this message translates to:
  /// **'The class, the place and the rest are completed later, on its sheet.'**
  String get npcGeneratorLater;

  /// No description provided for @npcGeneratorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get npcGeneratorSave;

  /// No description provided for @npcGeneratorSaveJoin.
  ///
  /// In en, this message translates to:
  /// **'Save and add to the combat'**
  String get npcGeneratorSaveJoin;

  /// No description provided for @projectorImagesDesktopOnly.
  ///
  /// In en, this message translates to:
  /// **'The projector is only in the desktop app.'**
  String get projectorImagesDesktopOnly;

  /// No description provided for @projectorImagesOff.
  ///
  /// In en, this message translates to:
  /// **'The projector is off. Turn it on with \"Bring to the table\" on the map and then pick the image.'**
  String get projectorImagesOff;

  /// No description provided for @projectorImagesShown.
  ///
  /// In en, this message translates to:
  /// **'On the table: {name}'**
  String projectorImagesShown(String name);

  /// No description provided for @projectorImagesOpenError.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be opened. Was the file moved or deleted?'**
  String projectorImagesOpenError(String name);

  /// No description provided for @projectorImagesRemoved.
  ///
  /// In en, this message translates to:
  /// **'You took {name} off the table.'**
  String projectorImagesRemoved(String name);

  /// No description provided for @projectorImagesBack.
  ///
  /// In en, this message translates to:
  /// **'On the table again: {name}'**
  String projectorImagesBack(String name);

  /// No description provided for @projectorImagesRemoveError.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be taken off the table.'**
  String projectorImagesRemoveError(String name);

  /// No description provided for @projectorImagesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add image from the computer'**
  String get projectorImagesAdd;

  /// No description provided for @projectorImagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add portraits, objects or places to show them on the projector with a click.'**
  String get projectorImagesEmpty;

  /// No description provided for @projectorImagesTileHide.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off the table'**
  String projectorImagesTileHide(String name);

  /// No description provided for @projectorImagesTileShow.
  ///
  /// In en, this message translates to:
  /// **'Show {name} on the projector'**
  String projectorImagesTileShow(String name);

  /// No description provided for @projectorImagesHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get projectorImagesHide;

  /// No description provided for @projectorImagesShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get projectorImagesShow;

  /// No description provided for @projectorImagesRemoveFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from the list'**
  String get projectorImagesRemoveFromList;

  /// No description provided for @encounterRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get encounterRetry;

  /// No description provided for @catalogAllMasculine.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catalogAllMasculine;

  /// No description provided for @catalogAllFeminine.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catalogAllFeminine;

  /// No description provided for @catalogYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get catalogYes;

  /// No description provided for @catalogNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get catalogNo;

  /// No description provided for @catalogRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get catalogRetry;

  /// No description provided for @catalogNotFound.
  ///
  /// In en, this message translates to:
  /// **'This compendium entry was not found.'**
  String get catalogNotFound;

  /// No description provided for @catalogDetailTooltip.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get catalogDetailTooltip;

  /// No description provided for @catalogNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get catalogNoDescription;

  /// No description provided for @catalogDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get catalogDescription;

  /// No description provided for @catalogReferenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No description in the catalog.'**
  String get catalogReferenceEmpty;

  /// No description provided for @catalogAbilityBonuses.
  ///
  /// In en, this message translates to:
  /// **'Ability bonuses'**
  String get catalogAbilityBonuses;

  /// No description provided for @catalogSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get catalogSkills;

  /// No description provided for @catalogLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get catalogLanguages;

  /// No description provided for @catalogTraits.
  ///
  /// In en, this message translates to:
  /// **'Traits'**
  String get catalogTraits;

  /// No description provided for @catalogLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get catalogLevel;

  /// No description provided for @catalogLevelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String catalogLevelNumber(int level);

  /// No description provided for @catalogClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get catalogClass;

  /// No description provided for @catalogSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get catalogSubclass;

  /// No description provided for @catalogType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get catalogType;

  /// No description provided for @catalogSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get catalogSpeed;

  /// No description provided for @catalogRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get catalogRange;

  /// No description provided for @catalogDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get catalogDamage;

  /// No description provided for @catalogArmorClass.
  ///
  /// In en, this message translates to:
  /// **'Armor class'**
  String get catalogArmorClass;

  /// No description provided for @catalogSavingThrows.
  ///
  /// In en, this message translates to:
  /// **'Saving throws'**
  String get catalogSavingThrows;

  /// No description provided for @catalogSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get catalogSpells;

  /// No description provided for @catalogBackgroundLanguagesChoose.
  ///
  /// In en, this message translates to:
  /// **'Languages ({count})'**
  String catalogBackgroundLanguagesChoose(int count);

  /// No description provided for @catalogBackgroundChoiceTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get catalogBackgroundChoiceTools;

  /// No description provided for @catalogBackgroundChoiceCantrip.
  ///
  /// In en, this message translates to:
  /// **'Cantrip'**
  String get catalogBackgroundChoiceCantrip;

  /// No description provided for @catalogBackgroundChoiceFeats.
  ///
  /// In en, this message translates to:
  /// **'Feat'**
  String get catalogBackgroundChoiceFeats;

  /// No description provided for @catalogBackgroundChoiceTraitOptions.
  ///
  /// In en, this message translates to:
  /// **'Traits to choose'**
  String get catalogBackgroundChoiceTraitOptions;

  /// No description provided for @catalogBackgroundEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get catalogBackgroundEquipment;

  /// No description provided for @catalogBackgroundChoices.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get catalogBackgroundChoices;

  /// No description provided for @catalogBackgroundFeature.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get catalogBackgroundFeature;

  /// No description provided for @catalogBackgroundFeatureFallback.
  ///
  /// In en, this message translates to:
  /// **'Background feature'**
  String get catalogBackgroundFeatureFallback;

  /// No description provided for @catalogBackgroundPersonalityTraits.
  ///
  /// In en, this message translates to:
  /// **'Personality traits'**
  String get catalogBackgroundPersonalityTraits;

  /// No description provided for @catalogBackgroundIdeals.
  ///
  /// In en, this message translates to:
  /// **'Ideals'**
  String get catalogBackgroundIdeals;

  /// No description provided for @catalogBackgroundBonds.
  ///
  /// In en, this message translates to:
  /// **'Bonds'**
  String get catalogBackgroundBonds;

  /// No description provided for @catalogBackgroundFlaws.
  ///
  /// In en, this message translates to:
  /// **'Flaws'**
  String get catalogBackgroundFlaws;

  /// No description provided for @catalogBeastAbilityStr.
  ///
  /// In en, this message translates to:
  /// **'STR'**
  String get catalogBeastAbilityStr;

  /// No description provided for @catalogBeastAbilityDex.
  ///
  /// In en, this message translates to:
  /// **'DEX'**
  String get catalogBeastAbilityDex;

  /// No description provided for @catalogBeastAbilityCon.
  ///
  /// In en, this message translates to:
  /// **'CON'**
  String get catalogBeastAbilityCon;

  /// No description provided for @catalogBeastAbilityInt.
  ///
  /// In en, this message translates to:
  /// **'INT'**
  String get catalogBeastAbilityInt;

  /// No description provided for @catalogBeastAbilityWis.
  ///
  /// In en, this message translates to:
  /// **'WIS'**
  String get catalogBeastAbilityWis;

  /// No description provided for @catalogBeastAbilityCha.
  ///
  /// In en, this message translates to:
  /// **'CHA'**
  String get catalogBeastAbilityCha;

  /// No description provided for @catalogBeastSenseDarkvision.
  ///
  /// In en, this message translates to:
  /// **'Darkvision'**
  String get catalogBeastSenseDarkvision;

  /// No description provided for @catalogBeastSenseBlindsight.
  ///
  /// In en, this message translates to:
  /// **'Blindsight'**
  String get catalogBeastSenseBlindsight;

  /// No description provided for @catalogBeastSenseTremorsense.
  ///
  /// In en, this message translates to:
  /// **'Tremorsense'**
  String get catalogBeastSenseTremorsense;

  /// No description provided for @catalogBeastSenseTruesight.
  ///
  /// In en, this message translates to:
  /// **'Truesight'**
  String get catalogBeastSenseTruesight;

  /// No description provided for @catalogBeastTitle.
  ///
  /// In en, this message translates to:
  /// **'Creature'**
  String get catalogBeastTitle;

  /// No description provided for @catalogBeastChallengeShort.
  ///
  /// In en, this message translates to:
  /// **'CR {value}'**
  String catalogBeastChallengeShort(String value);

  /// No description provided for @catalogBeastArmorClassShort.
  ///
  /// In en, this message translates to:
  /// **'AC {value}'**
  String catalogBeastArmorClassShort(int value);

  /// No description provided for @catalogBeastHitPointsShort.
  ///
  /// In en, this message translates to:
  /// **'{value} HP'**
  String catalogBeastHitPointsShort(int value);

  /// No description provided for @catalogBeastChallenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get catalogBeastChallenge;

  /// No description provided for @catalogBeastChallengeValue.
  ///
  /// In en, this message translates to:
  /// **'CR {rating} ({xp} XP)'**
  String catalogBeastChallengeValue(String rating, int xp);

  /// No description provided for @catalogBeastNaturalArmor.
  ///
  /// In en, this message translates to:
  /// **'{ac} (natural armor)'**
  String catalogBeastNaturalArmor(int ac);

  /// No description provided for @catalogBeastHitPoints.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get catalogBeastHitPoints;

  /// No description provided for @catalogBeastVulnerabilities.
  ///
  /// In en, this message translates to:
  /// **'Vulnerabilities'**
  String get catalogBeastVulnerabilities;

  /// No description provided for @catalogBeastResistances.
  ///
  /// In en, this message translates to:
  /// **'Resistances'**
  String get catalogBeastResistances;

  /// No description provided for @catalogBeastDamageImmunities.
  ///
  /// In en, this message translates to:
  /// **'Damage immunities'**
  String get catalogBeastDamageImmunities;

  /// No description provided for @catalogBeastConditionImmunities.
  ///
  /// In en, this message translates to:
  /// **'Condition immunities'**
  String get catalogBeastConditionImmunities;

  /// No description provided for @catalogBeastSenses.
  ///
  /// In en, this message translates to:
  /// **'Senses'**
  String get catalogBeastSenses;

  /// No description provided for @catalogBeastPassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive Perception {value}'**
  String catalogBeastPassivePerception(int value);

  /// No description provided for @catalogBeastSaveDc.
  ///
  /// In en, this message translates to:
  /// **'DC {dc} {ability}'**
  String catalogBeastSaveDc(int dc, String ability);

  /// No description provided for @catalogBeastActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get catalogBeastActions;

  /// No description provided for @catalogBeastReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get catalogBeastReactions;

  /// No description provided for @catalogBeastLegendaryActions.
  ///
  /// In en, this message translates to:
  /// **'Legendary actions'**
  String get catalogBeastLegendaryActions;

  /// No description provided for @catalogBeastSrdNotice.
  ///
  /// In en, this message translates to:
  /// **'SRD 5.1 content (CC-BY 4.0). Beast texts are in English.'**
  String get catalogBeastSrdNotice;

  /// No description provided for @catalogBeastAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack {bonus}'**
  String catalogBeastAttack(String bonus);

  /// No description provided for @catalogBeastAttackRoll.
  ///
  /// In en, this message translates to:
  /// **'{name}: attack'**
  String catalogBeastAttackRoll(String name);

  /// No description provided for @catalogBeastDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage {dice}'**
  String catalogBeastDamage(String dice);

  /// No description provided for @catalogBeastDamageRoll.
  ///
  /// In en, this message translates to:
  /// **'{name}: damage'**
  String catalogBeastDamageRoll(String name);

  /// No description provided for @catalogClassAuxiliaryLevel.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary level (taken only once, after level 1)'**
  String get catalogClassAuxiliaryLevel;

  /// No description provided for @catalogClassRequirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get catalogClassRequirements;

  /// No description provided for @catalogClassCasting.
  ///
  /// In en, this message translates to:
  /// **'Casting'**
  String get catalogClassCasting;

  /// No description provided for @catalogClassCountsAsCaster.
  ///
  /// In en, this message translates to:
  /// **'Counts as one more level of your spellcasting class'**
  String get catalogClassCountsAsCaster;

  /// No description provided for @catalogClassHitDie.
  ///
  /// In en, this message translates to:
  /// **'Hit die'**
  String get catalogClassHitDie;

  /// No description provided for @catalogClassSpellcastingAbility.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting ability'**
  String get catalogClassSpellcastingAbility;

  /// No description provided for @catalogClassNoSpells.
  ///
  /// In en, this message translates to:
  /// **'Does not cast spells'**
  String get catalogClassNoSpells;

  /// No description provided for @catalogClassChosenAtLevel.
  ///
  /// In en, this message translates to:
  /// **'Chosen at level {level}'**
  String catalogClassChosenAtLevel(int level);

  /// No description provided for @catalogClassProficiencies.
  ///
  /// In en, this message translates to:
  /// **'Proficiencies'**
  String get catalogClassProficiencies;

  /// No description provided for @catalogClassStartingEquipment.
  ///
  /// In en, this message translates to:
  /// **'Starting equipment'**
  String get catalogClassStartingEquipment;

  /// No description provided for @catalogClassSpellcasting.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting'**
  String get catalogClassSpellcasting;

  /// No description provided for @catalogClassResources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get catalogClassResources;

  /// No description provided for @catalogClassMulticlassing.
  ///
  /// In en, this message translates to:
  /// **'Multiclassing'**
  String get catalogClassMulticlassing;

  /// No description provided for @catalogClassSubclasses.
  ///
  /// In en, this message translates to:
  /// **'Subclasses'**
  String get catalogClassSubclasses;

  /// No description provided for @catalogClassSubclassesFlavored.
  ///
  /// In en, this message translates to:
  /// **'Subclasses ({flavor})'**
  String catalogClassSubclassesFlavored(String flavor);

  /// No description provided for @catalogClassLevelTable.
  ///
  /// In en, this message translates to:
  /// **'Level table'**
  String get catalogClassLevelTable;

  /// No description provided for @catalogClassTrigger.
  ///
  /// In en, this message translates to:
  /// **'Activates: {trigger}'**
  String catalogClassTrigger(String trigger);

  /// No description provided for @catalogClassLevelTrigger.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · Activates: {trigger}'**
  String catalogClassLevelTrigger(int level, String trigger);

  /// No description provided for @catalogClassProgression.
  ///
  /// In en, this message translates to:
  /// **'Progression'**
  String get catalogClassProgression;

  /// No description provided for @catalogClassRituals.
  ///
  /// In en, this message translates to:
  /// **'Rituals'**
  String get catalogClassRituals;

  /// No description provided for @catalogClassMaxSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'Maximum spell level'**
  String get catalogClassMaxSpellLevel;

  /// No description provided for @catalogClassSpellLevelFrom.
  ///
  /// In en, this message translates to:
  /// **'level {spellLevel} from level {classLevel}'**
  String catalogClassSpellLevelFrom(int spellLevel, int classLevel);

  /// No description provided for @catalogClassHitPointCost.
  ///
  /// In en, this message translates to:
  /// **'HP cost'**
  String get catalogClassHitPointCost;

  /// No description provided for @catalogClassHitPointCostEntry.
  ///
  /// In en, this message translates to:
  /// **'Level {level}: {cost}'**
  String catalogClassHitPointCostEntry(int level, int cost);

  /// No description provided for @catalogClassFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get catalogClassFocus;

  /// No description provided for @catalogClassNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get catalogClassNone;

  /// No description provided for @catalogClassSkillCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} skill} other{{count} skills}}'**
  String catalogClassSkillCount(int count);

  /// No description provided for @catalogClassMaxByTable.
  ///
  /// In en, this message translates to:
  /// **'Maximum according to the level table'**
  String get catalogClassMaxByTable;

  /// No description provided for @catalogClassMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum: {value}'**
  String catalogClassMax(String value);

  /// No description provided for @catalogClassRecharge.
  ///
  /// In en, this message translates to:
  /// **'Recovers: {value}'**
  String catalogClassRecharge(String value);

  /// No description provided for @catalogClassProficiencyBonusShort.
  ///
  /// In en, this message translates to:
  /// **'PB'**
  String get catalogClassProficiencyBonusShort;

  /// No description provided for @catalogClassCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get catalogClassCantrips;

  /// No description provided for @catalogClassSlotLevel.
  ///
  /// In en, this message translates to:
  /// **'L{level}'**
  String catalogClassSlotLevel(int level);

  /// No description provided for @catalogFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get catalogFeatureTitle;

  /// No description provided for @catalogItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get catalogItemTitle;

  /// No description provided for @catalogItemRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get catalogItemRarity;

  /// No description provided for @catalogItemAttunement.
  ///
  /// In en, this message translates to:
  /// **'Attunement'**
  String get catalogItemAttunement;

  /// No description provided for @catalogItemAttunementRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get catalogItemAttunementRequired;

  /// No description provided for @catalogItemCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get catalogItemCost;

  /// No description provided for @catalogItemWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get catalogItemWeight;

  /// No description provided for @catalogItemVersatile.
  ///
  /// In en, this message translates to:
  /// **'Versatile'**
  String get catalogItemVersatile;

  /// No description provided for @catalogItemMinimumStrength.
  ///
  /// In en, this message translates to:
  /// **'Minimum Strength'**
  String get catalogItemMinimumStrength;

  /// No description provided for @catalogItemStealth.
  ///
  /// In en, this message translates to:
  /// **'Stealth'**
  String get catalogItemStealth;

  /// No description provided for @catalogItemDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get catalogItemDisadvantage;

  /// No description provided for @catalogItemProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get catalogItemProperties;

  /// No description provided for @catalogItemTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get catalogItemTool;

  /// No description provided for @catalogItemAmmunition.
  ///
  /// In en, this message translates to:
  /// **'Ammunition'**
  String get catalogItemAmmunition;

  /// No description provided for @catalogItemReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get catalogItemReload;

  /// No description provided for @catalogItemReloadShots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} shot} other{{count} shots}}'**
  String catalogItemReloadShots(int count);

  /// No description provided for @catalogItemMisfire.
  ///
  /// In en, this message translates to:
  /// **'Misfire'**
  String get catalogItemMisfire;

  /// No description provided for @catalogItemMisfireRange.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{1 on the d20} other{1–{max} on the d20}}'**
  String catalogItemMisfireRange(int max);

  /// No description provided for @catalogItemSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get catalogItemSpecial;

  /// No description provided for @catalogItemEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get catalogItemEffects;

  /// No description provided for @catalogItemArmorDex.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex mod.'**
  String catalogItemArmorDex(int base);

  /// No description provided for @catalogItemArmorDexMax.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex mod. (max. {max})'**
  String catalogItemArmorDexMax(int base, int max);

  /// No description provided for @catalogRaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get catalogRaceTitle;

  /// No description provided for @catalogRaceSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get catalogRaceSize;

  /// No description provided for @catalogRaceAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get catalogRaceAge;

  /// No description provided for @catalogRaceAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get catalogRaceAlignment;

  /// No description provided for @catalogRaceSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Size description'**
  String get catalogRaceSizeDescription;

  /// No description provided for @catalogRaceHeightWeight.
  ///
  /// In en, this message translates to:
  /// **'Height and weight'**
  String get catalogRaceHeightWeight;

  /// No description provided for @catalogRaceSubraces.
  ///
  /// In en, this message translates to:
  /// **'Subraces'**
  String get catalogRaceSubraces;

  /// No description provided for @catalogRaceSubraceOf.
  ///
  /// In en, this message translates to:
  /// **'Subrace of'**
  String get catalogRaceSubraceOf;

  /// No description provided for @catalogRaceNoOwnTraits.
  ///
  /// In en, this message translates to:
  /// **'No traits of its own.'**
  String get catalogRaceNoOwnTraits;

  /// No description provided for @catalogRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get catalogRuleTitle;

  /// No description provided for @catalogSpellTitle.
  ///
  /// In en, this message translates to:
  /// **'Spell'**
  String get catalogSpellTitle;

  /// No description provided for @catalogSpellReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction: {note}'**
  String catalogSpellReaction(String note);

  /// No description provided for @catalogSpellCastingTime.
  ///
  /// In en, this message translates to:
  /// **'Casting time'**
  String get catalogSpellCastingTime;

  /// No description provided for @catalogSpellDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get catalogSpellDuration;

  /// No description provided for @catalogSpellSave.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get catalogSpellSave;

  /// No description provided for @catalogSpellAttackType.
  ///
  /// In en, this message translates to:
  /// **'Attack type'**
  String get catalogSpellAttackType;

  /// No description provided for @catalogSpellConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get catalogSpellConcentration;

  /// No description provided for @catalogSpellRitual.
  ///
  /// In en, this message translates to:
  /// **'Ritual'**
  String get catalogSpellRitual;

  /// No description provided for @catalogSpellComponents.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get catalogSpellComponents;

  /// No description provided for @catalogSpellRitualOnlyFor.
  ///
  /// In en, this message translates to:
  /// **'Only for {classes}'**
  String catalogSpellRitualOnlyFor(String classes);

  /// No description provided for @catalogSpellClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get catalogSpellClasses;

  /// No description provided for @catalogSpellTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get catalogSpellTags;

  /// No description provided for @catalogSpellHigherLevel.
  ///
  /// In en, this message translates to:
  /// **'At higher levels'**
  String get catalogSpellHigherLevel;

  /// No description provided for @catalogRollTableRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll 1{dice}'**
  String catalogRollTableRoll(String dice);

  /// No description provided for @catalogRollTableZeroIsHundred.
  ///
  /// In en, this message translates to:
  /// **'00 counts as 100'**
  String get catalogRollTableZeroIsHundred;

  /// No description provided for @catalogRollTableTypeResult.
  ///
  /// In en, this message translates to:
  /// **'Type a result from 1 to {faces}.'**
  String catalogRollTableTypeResult(int faces);

  /// No description provided for @catalogRollTableResult.
  ///
  /// In en, this message translates to:
  /// **'Result {roll}'**
  String catalogRollTableResult(int roll);

  /// No description provided for @catalogRollTableResultRange.
  ///
  /// In en, this message translates to:
  /// **'Result {roll} ({range})'**
  String catalogRollTableResultRange(int roll, String range);

  /// No description provided for @catalogRollTableNoEntry.
  ///
  /// In en, this message translates to:
  /// **'The table has no entry for this result.'**
  String get catalogRollTableNoEntry;

  /// No description provided for @catalogRollTableSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the table'**
  String get catalogRollTableSearch;

  /// No description provided for @catalogRollTableNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No entry matches.'**
  String get catalogRollTableNoMatch;

  /// No description provided for @catalogCompendiumTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get catalogCompendiumTag;

  /// No description provided for @catalogCompendiumCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get catalogCompendiumCategory;

  /// No description provided for @catalogCompendiumGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get catalogCompendiumGroup;

  /// No description provided for @catalogCompendiumGroupSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get catalogCompendiumGroupSimple;

  /// No description provided for @catalogCompendiumGroupMartial.
  ///
  /// In en, this message translates to:
  /// **'Martial'**
  String get catalogCompendiumGroupMartial;

  /// No description provided for @catalogCompendiumGroupExotic.
  ///
  /// In en, this message translates to:
  /// **'Exotic'**
  String get catalogCompendiumGroupExotic;

  /// No description provided for @catalogCompendiumGroupFirearm.
  ///
  /// In en, this message translates to:
  /// **'Firearms'**
  String get catalogCompendiumGroupFirearm;

  /// No description provided for @catalogCompendiumGroupBomb.
  ///
  /// In en, this message translates to:
  /// **'Bombs'**
  String get catalogCompendiumGroupBomb;

  /// No description provided for @catalogCompendiumNoSpells.
  ///
  /// In en, this message translates to:
  /// **'No spells found.'**
  String get catalogCompendiumNoSpells;

  /// No description provided for @catalogCompendiumNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items found.'**
  String get catalogCompendiumNoItems;

  /// No description provided for @catalogCompendiumNoClasses.
  ///
  /// In en, this message translates to:
  /// **'No classes found.'**
  String get catalogCompendiumNoClasses;

  /// No description provided for @catalogCompendiumNoRaces.
  ///
  /// In en, this message translates to:
  /// **'No races found.'**
  String get catalogCompendiumNoRaces;

  /// No description provided for @catalogCompendiumNoBeasts.
  ///
  /// In en, this message translates to:
  /// **'No creatures found.'**
  String get catalogCompendiumNoBeasts;

  /// No description provided for @catalogCompendiumNoConditions.
  ///
  /// In en, this message translates to:
  /// **'No conditions found.'**
  String get catalogCompendiumNoConditions;

  /// No description provided for @catalogCompendiumNoTables.
  ///
  /// In en, this message translates to:
  /// **'There are no roll tables. They arrive with content packs.'**
  String get catalogCompendiumNoTables;

  /// No description provided for @catalogCompendiumNoRules.
  ///
  /// In en, this message translates to:
  /// **'There are no rules. They arrive with content packs.'**
  String get catalogCompendiumNoRules;

  /// No description provided for @catalogCompendiumHitDie.
  ///
  /// In en, this message translates to:
  /// **'Hit die d{die}'**
  String catalogCompendiumHitDie(int die);

  /// No description provided for @catalogCompendiumSpellcaster.
  ///
  /// In en, this message translates to:
  /// **'Spellcaster'**
  String get catalogCompendiumSpellcaster;

  /// No description provided for @catalogCompendiumSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed}'**
  String catalogCompendiumSpeed(String speed);

  /// No description provided for @catalogCompendiumEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} entry} other{{count} entries}}'**
  String catalogCompendiumEntryCount(int count);

  /// No description provided for @itemFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemFormName;

  /// No description provided for @itemFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get itemFormNameRequired;

  /// No description provided for @itemFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get itemFormCategory;

  /// No description provided for @itemFormSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory (optional)'**
  String get itemFormSubcategory;

  /// No description provided for @itemFormRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get itemFormRarity;

  /// No description provided for @itemFormNoRarity.
  ///
  /// In en, this message translates to:
  /// **'No rarity'**
  String get itemFormNoRarity;

  /// No description provided for @itemFormRequiresAttunement.
  ///
  /// In en, this message translates to:
  /// **'Requires attunement'**
  String get itemFormRequiresAttunement;

  /// No description provided for @itemFormWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (lb)'**
  String get itemFormWeight;

  /// No description provided for @itemFormCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get itemFormCombat;

  /// No description provided for @itemFormDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get itemFormDamage;

  /// No description provided for @itemFormDamageType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get itemFormDamageType;

  /// No description provided for @itemFormVersatile.
  ///
  /// In en, this message translates to:
  /// **'Versatile damage'**
  String get itemFormVersatile;

  /// No description provided for @itemFormProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties (comma-separated)'**
  String get itemFormProperties;

  /// No description provided for @itemFormRange.
  ///
  /// In en, this message translates to:
  /// **'Range (ft)'**
  String get itemFormRange;

  /// No description provided for @itemFormLongRange.
  ///
  /// In en, this message translates to:
  /// **'Long range'**
  String get itemFormLongRange;

  /// No description provided for @itemFormArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get itemFormArmor;

  /// No description provided for @itemFormBaseAc.
  ///
  /// In en, this message translates to:
  /// **'Base AC'**
  String get itemFormBaseAc;

  /// No description provided for @itemFormMaxDex.
  ///
  /// In en, this message translates to:
  /// **'Max. Dex'**
  String get itemFormMaxDex;

  /// No description provided for @itemFormMinStrength.
  ///
  /// In en, this message translates to:
  /// **'Min. Str'**
  String get itemFormMinStrength;

  /// No description provided for @itemFormAddsDexterity.
  ///
  /// In en, this message translates to:
  /// **'Adds the Dexterity modifier'**
  String get itemFormAddsDexterity;

  /// No description provided for @itemFormStealthDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage on Stealth'**
  String get itemFormStealthDisadvantage;

  /// No description provided for @itemFormModifiers.
  ///
  /// In en, this message translates to:
  /// **'Modifiers'**
  String get itemFormModifiers;

  /// No description provided for @itemFormModifiersHelp.
  ///
  /// In en, this message translates to:
  /// **'They apply to the character while the item is equipped (and attuned, if it requires it).'**
  String get itemFormModifiersHelp;

  /// No description provided for @itemFormAddModifier.
  ///
  /// In en, this message translates to:
  /// **'Add modifier'**
  String get itemFormAddModifier;

  /// No description provided for @itemFormText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get itemFormText;

  /// No description provided for @itemFormEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects (one per line)'**
  String get itemFormEffects;

  /// No description provided for @itemFormEffectsHint.
  ///
  /// In en, this message translates to:
  /// **'+1 to attack and damage'**
  String get itemFormEffectsHint;

  /// No description provided for @itemFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (one paragraph per line)'**
  String get itemFormDescription;

  /// No description provided for @itemFormInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Not a valid number'**
  String get itemFormInvalidNumber;

  /// No description provided for @itemFormModifierType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get itemFormModifierType;

  /// No description provided for @itemFormRemoveModifier.
  ///
  /// In en, this message translates to:
  /// **'Remove modifier'**
  String get itemFormRemoveModifier;

  /// No description provided for @itemFormAllSkills.
  ///
  /// In en, this message translates to:
  /// **'All skills'**
  String get itemFormAllSkills;

  /// No description provided for @itemFormAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get itemFormAll;

  /// No description provided for @itemFormTargetSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get itemFormTargetSkill;

  /// No description provided for @itemFormTargetSave.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get itemFormTargetSave;

  /// No description provided for @itemFormTargetAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get itemFormTargetAbility;

  /// No description provided for @itemFormScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get itemFormScore;

  /// No description provided for @itemFormValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get itemFormValue;

  /// No description provided for @itemFormCost.
  ///
  /// In en, this message translates to:
  /// **'Cost ({coin})'**
  String itemFormCost(String coin);

  /// No description provided for @itemFormValueRange.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and 30'**
  String itemFormValueRange(int min);

  /// No description provided for @attunementTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose which to drop'**
  String get attunementTitle;

  /// No description provided for @attunementBody.
  ///
  /// In en, this message translates to:
  /// **'You can only be attuned to {max} items at a time. Drop one to attune \"{name}\".'**
  String attunementBody(int max, String name);

  /// No description provided for @attunementCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get attunementCancel;

  /// No description provided for @attunementAttuned.
  ///
  /// In en, this message translates to:
  /// **'Item attuned.'**
  String get attunementAttuned;

  /// No description provided for @attunementReplaced.
  ///
  /// In en, this message translates to:
  /// **'{name} attuned; you dropped {dropped}.'**
  String attunementReplaced(String name, String dropped);

  /// No description provided for @levelUpChoicesReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces {replaced}'**
  String levelUpChoicesReplaces(String replaced);

  /// No description provided for @levelUpChoicesNamesReplacing.
  ///
  /// In en, this message translates to:
  /// **'{names} (replaces {replaced})'**
  String levelUpChoicesNamesReplacing(String names, String replaced);

  /// No description provided for @levelUpChoicesRaceBackground.
  ///
  /// In en, this message translates to:
  /// **'Race and background'**
  String get levelUpChoicesRaceBackground;

  /// No description provided for @levelUpChoicesClassLevel.
  ///
  /// In en, this message translates to:
  /// **'{className} · level {level}'**
  String levelUpChoicesClassLevel(String className, int level);

  /// No description provided for @levelUpChoicesLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelUpChoicesLevel(int level);

  /// No description provided for @levelUpChoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get levelUpChoicesTitle;

  /// No description provided for @levelUpChoicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not made any choices when levelling up yet.'**
  String get levelUpChoicesEmpty;

  /// No description provided for @levelUpViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get levelUpViewMore;

  /// No description provided for @levelUpViewLess.
  ///
  /// In en, this message translates to:
  /// **'View less'**
  String get levelUpViewLess;

  /// No description provided for @levelUpCost.
  ///
  /// In en, this message translates to:
  /// **'Cost: {cost}'**
  String levelUpCost(String cost);

  /// No description provided for @levelUpPrerequisite.
  ///
  /// In en, this message translates to:
  /// **'Requirement: {text}'**
  String levelUpPrerequisite(String text);

  /// No description provided for @levelUpRequirementsUnmet.
  ///
  /// In en, this message translates to:
  /// **'You do not meet the requirements.'**
  String get levelUpRequirementsUnmet;

  /// No description provided for @levelUpStepClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get levelUpStepClass;

  /// No description provided for @levelUpStepHitPoints.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get levelUpStepHitPoints;

  /// No description provided for @levelUpStepReview.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get levelUpStepReview;

  /// No description provided for @levelUpStepChoice.
  ///
  /// In en, this message translates to:
  /// **'Choice'**
  String get levelUpStepChoice;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUpTitle;

  /// No description provided for @levelUpTitleNamed.
  ///
  /// In en, this message translates to:
  /// **'Level up · {name}'**
  String levelUpTitleNamed(String name);

  /// No description provided for @levelUpStepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {title}'**
  String levelUpStepCounter(int step, int total, String title);

  /// No description provided for @levelUpBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get levelUpBack;

  /// No description provided for @levelUpConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get levelUpConfirm;

  /// No description provided for @levelUpNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get levelUpNext;

  /// No description provided for @levelUpHpConPlus.
  ///
  /// In en, this message translates to:
  /// **'+ Con {value}'**
  String levelUpHpConPlus(int value);

  /// No description provided for @levelUpHpConMinus.
  ///
  /// In en, this message translates to:
  /// **'− Con {value}'**
  String levelUpHpConMinus(int value);

  /// No description provided for @levelUpHpTotal.
  ///
  /// In en, this message translates to:
  /// **'{con} = +{total} HP'**
  String levelUpHpTotal(String con, int total);

  /// No description provided for @levelUpHpTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get levelUpHpTitle;

  /// No description provided for @levelUpHpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roll 1d{die} and write the result'**
  String levelUpHpSubtitle(int die);

  /// No description provided for @levelUpHpFixedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You gain the fixed value of the d{die}'**
  String levelUpHpFixedSubtitle(int die);

  /// No description provided for @levelUpHpFixedValue.
  ///
  /// In en, this message translates to:
  /// **'Fixed value: {value}'**
  String levelUpHpFixedValue(int value);

  /// No description provided for @levelUpHpModePending.
  ///
  /// In en, this message translates to:
  /// **'The DM must approve the hit point mode change first.'**
  String get levelUpHpModePending;

  /// No description provided for @levelUpHpRange.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and {die}'**
  String levelUpHpRange(int die);

  /// No description provided for @levelUpHpRollLabel.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get levelUpHpRollLabel;

  /// No description provided for @levelUpHpRollLabelLevel.
  ///
  /// In en, this message translates to:
  /// **'Hit points (level {level})'**
  String levelUpHpRollLabelLevel(int level);

  /// No description provided for @levelUpHpUseFixed.
  ///
  /// In en, this message translates to:
  /// **'Use the fixed value ({value})'**
  String levelUpHpUseFixed(int value);

  /// No description provided for @levelUpHpFixedHint.
  ///
  /// In en, this message translates to:
  /// **'The Player’s Handbook allows taking the fixed value (half the die + 1) instead of rolling.'**
  String get levelUpHpFixedHint;

  /// No description provided for @levelUpHpMinimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum 1 hit point per level.'**
  String get levelUpHpMinimum;

  /// No description provided for @levelUpRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get levelUpRetry;

  /// No description provided for @levelUpClassTitle.
  ///
  /// In en, this message translates to:
  /// **'You level up to level {level}'**
  String levelUpClassTitle(int level);

  /// No description provided for @levelUpClassPick.
  ///
  /// In en, this message translates to:
  /// **'Choose the class you gain the level in.'**
  String get levelUpClassPick;

  /// No description provided for @levelUpClassGain.
  ///
  /// In en, this message translates to:
  /// **'You gain a level of {name}.'**
  String levelUpClassGain(String name);

  /// No description provided for @levelUpClassAuxiliary.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary level'**
  String get levelUpClassAuxiliary;

  /// No description provided for @levelUpClassAuxiliaryNote.
  ///
  /// In en, this message translates to:
  /// **'A single level taken only once that counts towards your character level.'**
  String get levelUpClassAuxiliaryNote;

  /// No description provided for @levelUpClassFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features you gain'**
  String get levelUpClassFeatures;

  /// No description provided for @levelUpClassNoFeatures.
  ///
  /// In en, this message translates to:
  /// **'You gain no automatic features at this level.'**
  String get levelUpClassNoFeatures;

  /// No description provided for @levelUpFeatureLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelUpFeatureLevel(int level);

  /// No description provided for @levelUpFeatureSubclassLevel.
  ///
  /// In en, this message translates to:
  /// **'Subclass · level {level}'**
  String levelUpFeatureSubclassLevel(int level);

  /// No description provided for @levelUpFeatureNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get levelUpFeatureNoDescription;

  /// No description provided for @levelUpClassNew.
  ///
  /// In en, this message translates to:
  /// **'New class · level 1'**
  String get levelUpClassNew;

  /// No description provided for @levelUpClassLevels.
  ///
  /// In en, this message translates to:
  /// **'Level {from} → {to}'**
  String levelUpClassLevels(int from, int to);

  /// No description provided for @levelUpClassPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Requirements: {text}'**
  String levelUpClassPrerequisites(String text);

  /// No description provided for @levelUpChoiceReplaceOptional.
  ///
  /// In en, this message translates to:
  /// **'You can replace a previous choice (optional).'**
  String get levelUpChoiceReplaceOptional;

  /// No description provided for @levelUpChoiceReplaceTag.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Optional: replace one} other{Optional: replace up to {count}}}'**
  String levelUpChoiceReplaceTag(int count);

  /// No description provided for @levelUpChoiceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {needed}'**
  String levelUpChoiceCount(int count, int needed);

  /// No description provided for @levelUpChoiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language {number}'**
  String levelUpChoiceLanguage(int number);

  /// No description provided for @levelUpChoiceTool.
  ///
  /// In en, this message translates to:
  /// **'Tool {number}'**
  String levelUpChoiceTool(int number);

  /// No description provided for @levelUpChoiceOther.
  ///
  /// In en, this message translates to:
  /// **'Choice {number}'**
  String levelUpChoiceOther(int number);

  /// No description provided for @levelUpChoiceReplaceKnown.
  ///
  /// In en, this message translates to:
  /// **'Replace a known one'**
  String get levelUpChoiceReplaceKnown;

  /// No description provided for @levelUpChoiceReplaceHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: swap a previous choice for a new one (you pick one more).'**
  String get levelUpChoiceReplaceHint;

  /// No description provided for @levelUpChoiceNothingNew.
  ///
  /// In en, this message translates to:
  /// **'There is nothing new to choose at this level.'**
  String get levelUpChoiceNothingNew;

  /// No description provided for @levelUpChoiceNoOptions.
  ///
  /// In en, this message translates to:
  /// **'There are no options available.'**
  String get levelUpChoiceNoOptions;

  /// No description provided for @levelUpChoiceSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get levelUpChoiceSearch;

  /// No description provided for @levelUpChoiceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get levelUpChoiceAll;

  /// No description provided for @levelUpChoiceNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No option matches.'**
  String get levelUpChoiceNoMatch;

  /// No description provided for @levelUpImprovementTab.
  ///
  /// In en, this message translates to:
  /// **'Improvement'**
  String get levelUpImprovementTab;

  /// No description provided for @levelUpFeatTab.
  ///
  /// In en, this message translates to:
  /// **'Feat'**
  String get levelUpFeatTab;

  /// No description provided for @levelUpFeatOrOptionTab.
  ///
  /// In en, this message translates to:
  /// **'Feat or option'**
  String get levelUpFeatOrOptionTab;

  /// No description provided for @levelUpAsiHint.
  ///
  /// In en, this message translates to:
  /// **'+2 to one ability or +1 to two (maximum {max}).'**
  String levelUpAsiHint(int max);

  /// No description provided for @levelUpAsiTotal.
  ///
  /// In en, this message translates to:
  /// **'Points spent: {total} of {points}'**
  String levelUpAsiTotal(int total, int points);

  /// No description provided for @levelUpAsiCap.
  ///
  /// In en, this message translates to:
  /// **'max. {max}'**
  String levelUpAsiCap(int max);

  /// No description provided for @levelUpAsiRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove a point'**
  String get levelUpAsiRemove;

  /// No description provided for @levelUpAsiAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a point'**
  String get levelUpAsiAdd;

  /// No description provided for @levelUpFeatNone.
  ///
  /// In en, this message translates to:
  /// **'There are no feats available in this campaign.'**
  String get levelUpFeatNone;

  /// No description provided for @levelUpFeatGroupFeats.
  ///
  /// In en, this message translates to:
  /// **'Feats'**
  String get levelUpFeatGroupFeats;

  /// No description provided for @levelUpFeatGroupClassOptions.
  ///
  /// In en, this message translates to:
  /// **'Class options'**
  String get levelUpFeatGroupClassOptions;

  /// No description provided for @levelUpFeatGroupClassOptionsNamed.
  ///
  /// In en, this message translates to:
  /// **'Class options · {name}'**
  String levelUpFeatGroupClassOptionsNamed(String name);

  /// No description provided for @levelUpFeatRaises.
  ///
  /// In en, this message translates to:
  /// **'{name} raises +{amount} to:'**
  String levelUpFeatRaises(String name, int amount);

  /// No description provided for @levelUpFeatLosesSaves.
  ///
  /// In en, this message translates to:
  /// **'With {name} you lose proficiency in {count, plural, =1{1 saving throw} other{{count} saving throws}}:'**
  String levelUpFeatLosesSaves(String name, int count);

  /// No description provided for @levelUpReviewReplaces.
  ///
  /// In en, this message translates to:
  /// **'replaces {replaced}'**
  String levelUpReviewReplaces(String replaced);

  /// No description provided for @levelUpReviewUnset.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get levelUpReviewUnset;

  /// No description provided for @levelUpReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review your choices before levelling up to level {level}.'**
  String levelUpReviewSubtitle(int level);

  /// No description provided for @levelUpReviewNothingOptional.
  ///
  /// In en, this message translates to:
  /// **'Nothing (optional)'**
  String get levelUpReviewNothingOptional;

  /// No description provided for @levelUpReviewNoReplacement.
  ///
  /// In en, this message translates to:
  /// **'No replacement (optional)'**
  String get levelUpReviewNoReplacement;

  /// No description provided for @levelUpReviewPrepareNote.
  ///
  /// In en, this message translates to:
  /// **'On confirming, \"Prepare spells\" opens so you can review the spells prepared with your new level.'**
  String get levelUpReviewPrepareNote;

  /// No description provided for @levelUpReviewNewFeatures.
  ///
  /// In en, this message translates to:
  /// **'New features'**
  String get levelUpReviewNewFeatures;

  /// No description provided for @levelUpReviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get levelUpReviewEdit;

  /// No description provided for @wizardStepName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wizardStepName;

  /// No description provided for @wizardStepRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get wizardStepRace;

  /// No description provided for @wizardStepClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get wizardStepClass;

  /// No description provided for @wizardStepAbilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get wizardStepAbilities;

  /// No description provided for @wizardStepBackground.
  ///
  /// In en, this message translates to:
  /// **'Background and proficiencies'**
  String get wizardStepBackground;

  /// No description provided for @wizardStepPersonality.
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get wizardStepPersonality;

  /// No description provided for @wizardStepOrigin.
  ///
  /// In en, this message translates to:
  /// **'Race and background choices'**
  String get wizardStepOrigin;

  /// No description provided for @wizardStepStarterFeat.
  ///
  /// In en, this message translates to:
  /// **'Starter feat'**
  String get wizardStepStarterFeat;

  /// No description provided for @wizardStepEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get wizardStepEquipment;

  /// No description provided for @wizardStepSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get wizardStepSpells;

  /// No description provided for @wizardStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get wizardStepReview;

  /// No description provided for @wizardStepError.
  ///
  /// In en, this message translates to:
  /// **'{step}: {error}'**
  String wizardStepError(String step, String error);

  /// No description provided for @wizardTitle.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get wizardTitle;

  /// No description provided for @wizardDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the character?'**
  String get wizardDiscardTitle;

  /// No description provided for @wizardDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The data you entered will be lost.'**
  String get wizardDiscardBody;

  /// No description provided for @wizardDiscardKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get wizardDiscardKeep;

  /// No description provided for @wizardDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get wizardDiscardConfirm;

  /// No description provided for @wizardStepCounter.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {title}'**
  String wizardStepCounter(int step, int total, String title);

  /// No description provided for @wizardBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wizardBack;

  /// No description provided for @wizardCreate.
  ///
  /// In en, this message translates to:
  /// **'Create character'**
  String get wizardCreate;

  /// No description provided for @wizardNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get wizardNext;

  /// No description provided for @wizardAbilitiesPointsLeft.
  ///
  /// In en, this message translates to:
  /// **'Points left: {left} / {budget}'**
  String wizardAbilitiesPointsLeft(int left, int budget);

  /// No description provided for @wizardAbilitiesAssignArray.
  ///
  /// In en, this message translates to:
  /// **'Assign {values}, using each value only once.'**
  String wizardAbilitiesAssignArray(String values);

  /// No description provided for @wizardAbilitiesRollHelp.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} six times and write the totals, or use the virtual dice.'**
  String wizardAbilitiesRollHelp(String dice);

  /// No description provided for @wizardAbilitiesRollHelpDrop.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} six times, drop {drop, plural, =1{the lowest die} other{the {drop} lowest dice}} of each roll and write the totals, or use the virtual dice.'**
  String wizardAbilitiesRollHelpDrop(String dice, int drop);

  /// No description provided for @wizardAbilitiesSorted.
  ///
  /// In en, this message translates to:
  /// **'Sorted values: {values}. Assign each one only once.'**
  String wizardAbilitiesSorted(String values);

  /// No description provided for @wizardAbilitiesRacialApplied.
  ///
  /// In en, this message translates to:
  /// **'Racial bonuses applied: {bonuses}'**
  String wizardAbilitiesRacialApplied(String bonuses);

  /// No description provided for @wizardAbilitiesSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get wizardAbilitiesSubtract;

  /// No description provided for @wizardAbilitiesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get wizardAbilitiesAdd;

  /// No description provided for @wizardAbilitiesRaceBonus.
  ///
  /// In en, this message translates to:
  /// **' · race {bonus}'**
  String wizardAbilitiesRaceBonus(String bonus);

  /// No description provided for @wizardAbilitiesRollLabel.
  ///
  /// In en, this message translates to:
  /// **'Ability: roll {number}'**
  String wizardAbilitiesRollLabel(int number);

  /// No description provided for @wizardAbilitiesRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {number}'**
  String wizardAbilitiesRoll(int number);

  /// No description provided for @wizardAbilitiesRollRange.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max}'**
  String wizardAbilitiesRollRange(int min, int max);

  /// No description provided for @wizardAbilitiesRollAll.
  ///
  /// In en, this message translates to:
  /// **'Roll all six'**
  String get wizardAbilitiesRollAll;

  /// No description provided for @wizardRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get wizardRetry;

  /// No description provided for @wizardNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Character name'**
  String get wizardNameLabel;

  /// No description provided for @wizardAlignmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Alignment (optional)'**
  String get wizardAlignmentLabel;

  /// No description provided for @wizardAlignmentNone.
  ///
  /// In en, this message translates to:
  /// **'Undefined'**
  String get wizardAlignmentNone;

  /// No description provided for @wizardOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get wizardOwnerLabel;

  /// No description provided for @wizardOwnerNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC (no player)'**
  String get wizardOwnerNpc;

  /// No description provided for @wizardRaceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed}'**
  String wizardRaceSpeed(String speed);

  /// No description provided for @wizardSubrace.
  ///
  /// In en, this message translates to:
  /// **'Subrace'**
  String get wizardSubrace;

  /// No description provided for @wizardRacialBonuses.
  ///
  /// In en, this message translates to:
  /// **'Apply racial bonuses'**
  String get wizardRacialBonuses;

  /// No description provided for @wizardRacialBonusesHint.
  ///
  /// In en, this message translates to:
  /// **'They are added to the base scores.'**
  String get wizardRacialBonusesHint;

  /// No description provided for @wizardClassStartLevel.
  ///
  /// In en, this message translates to:
  /// **'Starting level: 1'**
  String get wizardClassStartLevel;

  /// No description provided for @wizardHpModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit points when leveling up'**
  String get wizardHpModeTitle;

  /// No description provided for @wizardClassHitDie.
  ///
  /// In en, this message translates to:
  /// **'Hit die d{die}'**
  String wizardClassHitDie(int die);

  /// No description provided for @wizardClassCasts.
  ///
  /// In en, this message translates to:
  /// **'Casts spells'**
  String get wizardClassCasts;

  /// No description provided for @wizardClassCastsWith.
  ///
  /// In en, this message translates to:
  /// **'Casts spells ({ability})'**
  String wizardClassCastsWith(String ability);

  /// No description provided for @wizardClassNoCast.
  ///
  /// In en, this message translates to:
  /// **'Does not cast spells'**
  String get wizardClassNoCast;

  /// No description provided for @wizardClassSaves.
  ///
  /// In en, this message translates to:
  /// **'Saving throws: {saves}'**
  String wizardClassSaves(String saves);

  /// No description provided for @wizardClassSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills to choose: {count}'**
  String wizardClassSkills(int count);

  /// No description provided for @wizardSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get wizardSubclass;

  /// No description provided for @wizardOriginNothing.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to choose.'**
  String get wizardOriginNothing;

  /// No description provided for @wizardStarterFeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter feat'**
  String get wizardStarterFeatTitle;

  /// No description provided for @wizardStarterFeatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The campaign allows starting with a starter feat. It is optional: you can continue without choosing one.'**
  String get wizardStarterFeatSubtitle;

  /// No description provided for @wizardStarterFeatNone.
  ///
  /// In en, this message translates to:
  /// **'There are no starter feats available for this character.'**
  String get wizardStarterFeatNone;

  /// No description provided for @wizardSpellsPickCantrips.
  ///
  /// In en, this message translates to:
  /// **'Choose cantrips'**
  String get wizardSpellsPickCantrips;

  /// No description provided for @wizardSpellsPickBook.
  ///
  /// In en, this message translates to:
  /// **'Choose spellbook spells'**
  String get wizardSpellsPickBook;

  /// No description provided for @wizardSpellsPick.
  ///
  /// In en, this message translates to:
  /// **'Choose spells'**
  String get wizardSpellsPick;

  /// No description provided for @wizardSpellsCounter.
  ///
  /// In en, this message translates to:
  /// **'{title} {count}/{max}'**
  String wizardSpellsCounter(String title, int count, int max);

  /// No description provided for @wizardSpellsDetail.
  ///
  /// In en, this message translates to:
  /// **'View detail'**
  String get wizardSpellsDetail;

  /// No description provided for @wizardSpellsCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get wizardSpellsCantrips;

  /// No description provided for @wizardSpellsBook.
  ///
  /// In en, this message translates to:
  /// **'Spellbook'**
  String get wizardSpellsBook;

  /// No description provided for @wizardSpellsSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get wizardSpellsSpells;

  /// No description provided for @wizardSpellsBookHint.
  ///
  /// In en, this message translates to:
  /// **'You copy these spells into your book; you prepare only some of them.'**
  String get wizardSpellsBookHint;

  /// No description provided for @wizardSpellsPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared {count}/{max}'**
  String wizardSpellsPrepared(int count, int max);

  /// No description provided for @wizardSpellsPreparedHint.
  ///
  /// In en, this message translates to:
  /// **'Wizard level + Intelligence modifier (minimum 1).'**
  String get wizardSpellsPreparedHint;

  /// No description provided for @wizardSpellsPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the spellbook spells first.'**
  String get wizardSpellsPickFirst;

  /// No description provided for @wizardPersonalityWrite.
  ///
  /// In en, this message translates to:
  /// **'Write two personality traits, an ideal, a bond and a flaw.'**
  String get wizardPersonalityWrite;

  /// No description provided for @wizardPersonalityRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll or choose from the tables of {name}, or write your own text.'**
  String wizardPersonalityRoll(String name);

  /// No description provided for @wizardPersonalityDetail.
  ///
  /// In en, this message translates to:
  /// **'Background detail'**
  String get wizardPersonalityDetail;

  /// No description provided for @wizardPersonalityRollDie.
  ///
  /// In en, this message translates to:
  /// **'Roll d{sides}'**
  String wizardPersonalityRollDie(int sides);

  /// No description provided for @wizardPersonalityTrait.
  ///
  /// In en, this message translates to:
  /// **'Trait {number}'**
  String wizardPersonalityTrait(int number);

  /// No description provided for @wizardBackgroundLabel.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get wizardBackgroundLabel;

  /// No description provided for @wizardBackgroundNone.
  ///
  /// In en, this message translates to:
  /// **'No background'**
  String get wizardBackgroundNone;

  /// No description provided for @wizardBackgroundSkills.
  ///
  /// In en, this message translates to:
  /// **'Background skills: {skills}'**
  String wizardBackgroundSkills(String skills);

  /// No description provided for @wizardBackgroundEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get wizardBackgroundEquipment;

  /// No description provided for @wizardClassSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Class skills'**
  String get wizardClassSkillsTitle;

  /// No description provided for @wizardClassSkillsCounter.
  ///
  /// In en, this message translates to:
  /// **'Class skills {count}/{max}'**
  String wizardClassSkillsCounter(int count, int max);

  /// No description provided for @wizardClassSkillsDeltaMinus.
  ///
  /// In en, this message translates to:
  /// **'Your starter feat takes {count} away from the class skills'**
  String wizardClassSkillsDeltaMinus(int count);

  /// No description provided for @wizardClassSkillsDeltaPlus.
  ///
  /// In en, this message translates to:
  /// **'Your starter feat adds {count} to the class skills'**
  String wizardClassSkillsDeltaPlus(int count);

  /// No description provided for @wizardSkillFromBackground.
  ///
  /// In en, this message translates to:
  /// **'From the background'**
  String get wizardSkillFromBackground;

  /// No description provided for @wizardSkillAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability: {ability}'**
  String wizardSkillAbility(String ability);

  /// No description provided for @wizardLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get wizardLanguagesTitle;

  /// No description provided for @wizardLanguagesNone.
  ///
  /// In en, this message translates to:
  /// **'Your race and background give you no additional languages'**
  String get wizardLanguagesNone;

  /// No description provided for @wizardLanguagesCounter.
  ///
  /// In en, this message translates to:
  /// **'Languages to choose {count}/{max}'**
  String wizardLanguagesCounter(int count, int max);

  /// No description provided for @wizardLanguagesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 language left to choose} other{You have {count} languages left to choose}}'**
  String wizardLanguagesRemaining(int count);

  /// No description provided for @wizardLanguagesStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get wizardLanguagesStandard;

  /// No description provided for @wizardLanguagesExotic.
  ///
  /// In en, this message translates to:
  /// **'Exotic'**
  String get wizardLanguagesExotic;

  /// No description provided for @wizardLanguageFromRace.
  ///
  /// In en, this message translates to:
  /// **'From the race'**
  String get wizardLanguageFromRace;

  /// No description provided for @wizardReviewPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get wizardReviewPlayer;

  /// No description provided for @wizardReviewNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get wizardReviewNpc;

  /// No description provided for @wizardReviewOtherPlayer.
  ///
  /// In en, this message translates to:
  /// **'Another player'**
  String get wizardReviewOtherPlayer;

  /// No description provided for @wizardReviewFor.
  ///
  /// In en, this message translates to:
  /// **'For: {owner}'**
  String wizardReviewFor(String owner);

  /// No description provided for @wizardReviewNoRacial.
  ///
  /// In en, this message translates to:
  /// **'No racial bonuses'**
  String get wizardReviewNoRacial;

  /// No description provided for @wizardReviewLevelOne.
  ///
  /// In en, this message translates to:
  /// **'Level 1'**
  String get wizardReviewLevelOne;

  /// No description provided for @wizardReviewBackground.
  ///
  /// In en, this message translates to:
  /// **'Background: {name}'**
  String wizardReviewBackground(String name);

  /// No description provided for @wizardReviewBackgroundNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get wizardReviewBackgroundNone;

  /// No description provided for @wizardReviewSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills: {skills}'**
  String wizardReviewSkills(String skills);

  /// No description provided for @wizardReviewLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages: {languages}'**
  String wizardReviewLanguages(String languages);

  /// No description provided for @wizardReviewPersonalityIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete (you can complete it on the sheet)'**
  String get wizardReviewPersonalityIncomplete;

  /// No description provided for @wizardReviewNoStarterFeat.
  ///
  /// In en, this message translates to:
  /// **'No starter feat'**
  String get wizardReviewNoStarterFeat;

  /// No description provided for @wizardReviewNoEquipment.
  ///
  /// In en, this message translates to:
  /// **'No starting equipment'**
  String get wizardReviewNoEquipment;

  /// No description provided for @wizardReviewTrinket.
  ///
  /// In en, this message translates to:
  /// **'Trinket: {name}'**
  String wizardReviewTrinket(String name);

  /// No description provided for @wizardReviewGold.
  ///
  /// In en, this message translates to:
  /// **'Starting gold: {amount} gp'**
  String wizardReviewGold(String amount);

  /// No description provided for @wizardReviewNoSpells.
  ///
  /// In en, this message translates to:
  /// **'No spells chosen'**
  String get wizardReviewNoSpells;

  /// No description provided for @wizardReviewInBook.
  ///
  /// In en, this message translates to:
  /// **'{name} (in the book)'**
  String wizardReviewInBook(String name);

  /// No description provided for @wizardReviewOriginLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {picks}'**
  String wizardReviewOriginLine(String name, String picks);

  /// No description provided for @wizardReviewNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get wizardReviewNotes;

  /// No description provided for @wizardReviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get wizardReviewEdit;

  /// No description provided for @wizardEquipmentIfProficient.
  ///
  /// In en, this message translates to:
  /// **'{text} (if proficient)'**
  String wizardEquipmentIfProficient(String text);

  /// No description provided for @wizardEquipmentOr.
  ///
  /// In en, this message translates to:
  /// **'{list} or {last}'**
  String wizardEquipmentOr(String list, String last);

  /// No description provided for @wizardEquipmentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {quantity}'**
  String wizardEquipmentQuantity(int quantity);

  /// No description provided for @wizardEquipmentInitial.
  ///
  /// In en, this message translates to:
  /// **'Starting equipment'**
  String get wizardEquipmentInitial;

  /// No description provided for @wizardEquipmentInitialHint.
  ///
  /// In en, this message translates to:
  /// **'What your class and background give you with the choices above.'**
  String get wizardEquipmentInitialHint;

  /// No description provided for @wizardEquipmentComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete the choices to see your equipment.'**
  String get wizardEquipmentComplete;

  /// No description provided for @wizardEquipmentFromClass.
  ///
  /// In en, this message translates to:
  /// **'From the class'**
  String get wizardEquipmentFromClass;

  /// No description provided for @wizardEquipmentFromBackground.
  ///
  /// In en, this message translates to:
  /// **'From the background'**
  String get wizardEquipmentFromBackground;

  /// No description provided for @wizardEquipmentGoldAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} gp'**
  String wizardEquipmentGoldAmount(String amount);

  /// No description provided for @wizardEquipmentGold.
  ///
  /// In en, this message translates to:
  /// **'Starting gold'**
  String get wizardEquipmentGold;

  /// No description provided for @wizardEquipmentChoices.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get wizardEquipmentChoices;

  /// No description provided for @wizardEquipmentChoicesCounter.
  ///
  /// In en, this message translates to:
  /// **'Choices {done} of {total}'**
  String wizardEquipmentChoicesCounter(int done, int total);

  /// No description provided for @wizardEquipmentPick.
  ///
  /// In en, this message translates to:
  /// **'Choose {count}: {category}'**
  String wizardEquipmentPick(int count, String category);

  /// No description provided for @wizardEquipmentPicked.
  ///
  /// In en, this message translates to:
  /// **'{names} ({count}/{max})'**
  String wizardEquipmentPicked(String names, int count, int max);

  /// No description provided for @wizardEquipmentDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wizardEquipmentDone;

  /// No description provided for @wizardEquipmentDoneCount.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String wizardEquipmentDoneCount(int count);

  /// No description provided for @wizardEquipmentNoKit.
  ///
  /// In en, this message translates to:
  /// **'You are not proficient with any kit yet.'**
  String get wizardEquipmentNoKit;

  /// No description provided for @wizardEquipmentCategoryCounter.
  ///
  /// In en, this message translates to:
  /// **'Choose {choose}: {picked} of {choose}'**
  String wizardEquipmentCategoryCounter(int choose, int picked);

  /// No description provided for @wizardEquipmentGoldRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice} and write the result'**
  String wizardEquipmentGoldRoll(String dice);

  /// No description provided for @wizardEquipmentGoldBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String wizardEquipmentGoldBetween(int min, int max);

  /// No description provided for @wizardEquipmentGoldRange.
  ///
  /// In en, this message translates to:
  /// **'The roll goes from {min} to {max}'**
  String wizardEquipmentGoldRange(int min, int max);

  /// No description provided for @wizardEquipmentGoldPreview.
  ///
  /// In en, this message translates to:
  /// **'× {multiplier} = {total} gp'**
  String wizardEquipmentGoldPreview(int multiplier, int total);

  /// No description provided for @wizardEquipmentKeepBackground.
  ///
  /// In en, this message translates to:
  /// **'Keep the background equipment'**
  String get wizardEquipmentKeepBackground;

  /// No description provided for @wizardEquipmentTrinket.
  ///
  /// In en, this message translates to:
  /// **'Trinket'**
  String get wizardEquipmentTrinket;

  /// No description provided for @wizardEquipmentTrinketHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: a curious object your character starts with.'**
  String get wizardEquipmentTrinketHint;

  /// No description provided for @wizardEquipmentTrinketRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll 1d100 and write the result'**
  String get wizardEquipmentTrinketRoll;

  /// No description provided for @wizardEquipmentTrinketBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max}'**
  String wizardEquipmentTrinketBetween(int min, int max);

  /// No description provided for @wizardEquipmentTrinketDescribe.
  ///
  /// In en, this message translates to:
  /// **'Describe your trinket'**
  String get wizardEquipmentTrinketDescribe;

  /// No description provided for @wizardEquipmentTrinketHelper.
  ///
  /// In en, this message translates to:
  /// **'It is added to the inventory as \"{name}\".'**
  String wizardEquipmentTrinketHelper(String name);

  /// No description provided for @wizardEquipmentTrinketNone.
  ///
  /// In en, this message translates to:
  /// **'No trinket'**
  String get wizardEquipmentTrinketNone;

  /// No description provided for @wizardEquipmentAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get wizardEquipmentAddItem;

  /// No description provided for @wizardEquipmentAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}'**
  String wizardEquipmentAdded(String name);

  /// No description provided for @wizardEquipmentIntroStructured.
  ///
  /// In en, this message translates to:
  /// **'Choose the starting equipment or roll the starting gold. You can add more items below.'**
  String get wizardEquipmentIntroStructured;

  /// No description provided for @wizardEquipmentIntroFree.
  ///
  /// In en, this message translates to:
  /// **'Optional: add the starting equipment now or do it later from the inventory.'**
  String get wizardEquipmentIntroFree;

  /// No description provided for @wizardEquipmentModeKit.
  ///
  /// In en, this message translates to:
  /// **'Class and background equipment'**
  String get wizardEquipmentModeKit;

  /// No description provided for @wizardEquipmentClass.
  ///
  /// In en, this message translates to:
  /// **'Class equipment'**
  String get wizardEquipmentClass;

  /// No description provided for @wizardEquipmentBackground.
  ///
  /// In en, this message translates to:
  /// **'Background equipment'**
  String get wizardEquipmentBackground;

  /// No description provided for @wizardEquipmentOthers.
  ///
  /// In en, this message translates to:
  /// **'Other items'**
  String get wizardEquipmentOthers;

  /// No description provided for @wizardEquipmentOthersHint.
  ///
  /// In en, this message translates to:
  /// **'Items you add yourself, besides the starting equipment.'**
  String get wizardEquipmentOthersHint;

  /// No description provided for @wizardEquipmentNoOthers.
  ///
  /// In en, this message translates to:
  /// **'No items added.'**
  String get wizardEquipmentNoOthers;

  /// No description provided for @wizardEquipmentSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get wizardEquipmentSubtract;

  /// No description provided for @wizardEquipmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get wizardEquipmentAdd;

  /// No description provided for @wizardEquipmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get wizardEquipmentRemove;

  /// No description provided for @wizardEquipmentAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another item'**
  String get wizardEquipmentAddAnother;

  /// No description provided for @criticalDamageRollCriticalLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} (critical)'**
  String criticalDamageRollCriticalLabel(String label);

  /// No description provided for @criticalDamageRollRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {expression}'**
  String criticalDamageRollRoll(String expression);

  /// No description provided for @criticalDamageRollCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get criticalDamageRollCritical;

  /// No description provided for @criticalDamageRollTooltip.
  ///
  /// In en, this message translates to:
  /// **'Critical hit: the dice are doubled'**
  String get criticalDamageRollTooltip;

  /// No description provided for @layOnHandsTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Whom do you heal?'**
  String get layOnHandsTargetTitle;

  /// No description provided for @layOnHandsTargetError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the party. Type the name below.'**
  String get layOnHandsTargetError;

  /// No description provided for @layOnHandsTargetOther.
  ///
  /// In en, this message translates to:
  /// **'Another creature'**
  String get layOnHandsTargetOther;

  /// No description provided for @layOnHandsTargetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get layOnHandsTargetConfirm;

  /// No description provided for @spellbookCantrip.
  ///
  /// In en, this message translates to:
  /// **'Cantrip'**
  String get spellbookCantrip;

  /// No description provided for @arcaneRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Arcane Recovery'**
  String get arcaneRecoveryTitle;

  /// No description provided for @arcaneRecoveryDialogSelected.
  ///
  /// In en, this message translates to:
  /// **'Levels selected: {sum} / {budget}'**
  String arcaneRecoveryDialogSelected(int sum, int budget);

  /// No description provided for @arcaneRecoveryDialogNoSlots.
  ///
  /// In en, this message translates to:
  /// **'You have no slots of level {max} or lower.'**
  String arcaneRecoveryDialogNoSlots(int max);

  /// No description provided for @arcaneRecoveryDialogSlot.
  ///
  /// In en, this message translates to:
  /// **'Level {level} (spent {used})'**
  String arcaneRecoveryDialogSlot(int level, int used);

  /// No description provided for @arcaneRecoveryDialogLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get arcaneRecoveryDialogLess;

  /// No description provided for @arcaneRecoveryDialogMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get arcaneRecoveryDialogMore;

  /// No description provided for @arcaneRecoveryDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get arcaneRecoveryDialogCancel;

  /// No description provided for @arcaneRecoveryDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get arcaneRecoveryDialogConfirm;

  /// No description provided for @catalogFormatAbilityStr.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get catalogFormatAbilityStr;

  /// No description provided for @catalogFormatAbilityDex.
  ///
  /// In en, this message translates to:
  /// **'Dexterity'**
  String get catalogFormatAbilityDex;

  /// No description provided for @catalogFormatAbilityCon.
  ///
  /// In en, this message translates to:
  /// **'Constitution'**
  String get catalogFormatAbilityCon;

  /// No description provided for @catalogFormatAbilityInt.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get catalogFormatAbilityInt;

  /// No description provided for @catalogFormatAbilityWis.
  ///
  /// In en, this message translates to:
  /// **'Wisdom'**
  String get catalogFormatAbilityWis;

  /// No description provided for @catalogFormatAbilityCha.
  ///
  /// In en, this message translates to:
  /// **'Charisma'**
  String get catalogFormatAbilityCha;

  /// No description provided for @catalogFormatRarityCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get catalogFormatRarityCommon;

  /// No description provided for @catalogFormatRarityUncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get catalogFormatRarityUncommon;

  /// No description provided for @catalogFormatRarityRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get catalogFormatRarityRare;

  /// No description provided for @catalogFormatRarityVeryRare.
  ///
  /// In en, this message translates to:
  /// **'Very rare'**
  String get catalogFormatRarityVeryRare;

  /// No description provided for @catalogFormatRarityLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get catalogFormatRarityLegendary;

  /// No description provided for @catalogFormatRarityArtifact.
  ///
  /// In en, this message translates to:
  /// **'Artifact'**
  String get catalogFormatRarityArtifact;

  /// No description provided for @catalogFormatRarityVaries.
  ///
  /// In en, this message translates to:
  /// **'Varies'**
  String get catalogFormatRarityVaries;

  /// No description provided for @catalogFormatCantrip.
  ///
  /// In en, this message translates to:
  /// **'Cantrip'**
  String get catalogFormatCantrip;

  /// No description provided for @catalogFormatSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String catalogFormatSpellLevel(int level);

  /// No description provided for @catalogFormatRuleCategoryVariant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get catalogFormatRuleCategoryVariant;

  /// No description provided for @catalogFormatRuleCategoryMulticlassing.
  ///
  /// In en, this message translates to:
  /// **'Multiclassing'**
  String get catalogFormatRuleCategoryMulticlassing;

  /// No description provided for @catalogFormatRuleCategoryEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get catalogFormatRuleCategoryEquipment;

  /// No description provided for @catalogFormatRuleCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get catalogFormatRuleCategoryGeneral;

  /// No description provided for @catalogFormatRuleCategoryCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get catalogFormatRuleCategoryCombat;

  /// No description provided for @catalogFormatRuleCategorySpellcasting.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting'**
  String get catalogFormatRuleCategorySpellcasting;

  /// No description provided for @catalogFormatRuleCategoryAdventuring.
  ///
  /// In en, this message translates to:
  /// **'Adventuring'**
  String get catalogFormatRuleCategoryAdventuring;

  /// No description provided for @catalogFormatProgressionFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get catalogFormatProgressionFull;

  /// No description provided for @catalogFormatProgressionHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get catalogFormatProgressionHalf;

  /// No description provided for @catalogFormatProgressionThird.
  ///
  /// In en, this message translates to:
  /// **'One third'**
  String get catalogFormatProgressionThird;

  /// No description provided for @catalogFormatProgressionPact.
  ///
  /// In en, this message translates to:
  /// **'Pact magic'**
  String get catalogFormatProgressionPact;

  /// No description provided for @catalogFormatProgressionTable.
  ///
  /// In en, this message translates to:
  /// **'Own table'**
  String get catalogFormatProgressionTable;

  /// No description provided for @catalogFormatProgressionHitPoints.
  ///
  /// In en, this message translates to:
  /// **'No slots: costs hit points'**
  String get catalogFormatProgressionHitPoints;

  /// No description provided for @catalogFormatProgressionRitualsOnly.
  ///
  /// In en, this message translates to:
  /// **'No slots: rituals only'**
  String get catalogFormatProgressionRitualsOnly;

  /// No description provided for @catalogFormatPreparationPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get catalogFormatPreparationPrepared;

  /// No description provided for @catalogFormatPreparationKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get catalogFormatPreparationKnown;

  /// No description provided for @catalogFormatRechargeLongRest.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get catalogFormatRechargeLongRest;

  /// No description provided for @catalogFormatRechargeShortRest.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get catalogFormatRechargeShortRest;

  /// No description provided for @catalogFormatRechargeDawn.
  ///
  /// In en, this message translates to:
  /// **'At dawn'**
  String get catalogFormatRechargeDawn;

  /// No description provided for @catalogFormatRechargeInitiative.
  ///
  /// In en, this message translates to:
  /// **'On rolling initiative'**
  String get catalogFormatRechargeInitiative;

  /// No description provided for @catalogFormatRechargeNone.
  ///
  /// In en, this message translates to:
  /// **'Does not recover'**
  String get catalogFormatRechargeNone;

  /// No description provided for @catalogFormatMaxProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency bonus'**
  String get catalogFormatMaxProficiency;

  /// No description provided for @catalogFormatMaxAbilityMod.
  ///
  /// In en, this message translates to:
  /// **'{ability} mod.'**
  String catalogFormatMaxAbilityMod(String ability);

  /// No description provided for @catalogFormatMaxClassLevel.
  ///
  /// In en, this message translates to:
  /// **'Class level'**
  String get catalogFormatMaxClassLevel;

  /// No description provided for @catalogFormatSpeedTags.
  ///
  /// In en, this message translates to:
  /// **'{speed} ({tags})'**
  String catalogFormatSpeedTags(String speed, String tags);

  /// No description provided for @measureFeet.
  ///
  /// In en, this message translates to:
  /// **'{value} ft'**
  String measureFeet(String value);

  /// No description provided for @measureMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String measureMeters(String value);

  /// No description provided for @measurePounds.
  ///
  /// In en, this message translates to:
  /// **'{value} lb'**
  String measurePounds(String value);

  /// No description provided for @measureKilograms.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String measureKilograms(String value);

  /// No description provided for @catalogFormatSpeedBurrow.
  ///
  /// In en, this message translates to:
  /// **'dig {distance}'**
  String catalogFormatSpeedBurrow(String distance);

  /// No description provided for @catalogFormatSpeedClimb.
  ///
  /// In en, this message translates to:
  /// **'climb {distance}'**
  String catalogFormatSpeedClimb(String distance);

  /// No description provided for @catalogFormatSpeedFly.
  ///
  /// In en, this message translates to:
  /// **'fly {distance}'**
  String catalogFormatSpeedFly(String distance);

  /// No description provided for @catalogFormatSpeedSwim.
  ///
  /// In en, this message translates to:
  /// **'swim {distance}'**
  String catalogFormatSpeedSwim(String distance);

  /// No description provided for @itemModifierKindAbilityBonus.
  ///
  /// In en, this message translates to:
  /// **'Ability bonus'**
  String get itemModifierKindAbilityBonus;

  /// No description provided for @itemModifierKindAbilitySet.
  ///
  /// In en, this message translates to:
  /// **'Set ability'**
  String get itemModifierKindAbilitySet;

  /// No description provided for @itemModifierKindSaveBonus.
  ///
  /// In en, this message translates to:
  /// **'Save bonus'**
  String get itemModifierKindSaveBonus;

  /// No description provided for @itemModifierKindSkillBonus.
  ///
  /// In en, this message translates to:
  /// **'Skill bonus'**
  String get itemModifierKindSkillBonus;

  /// No description provided for @itemModifierKindArmorClassBonus.
  ///
  /// In en, this message translates to:
  /// **'AC bonus'**
  String get itemModifierKindArmorClassBonus;

  /// No description provided for @itemModifierKindAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'Attack bonus'**
  String get itemModifierKindAttackBonus;

  /// No description provided for @itemModifierKindDamageBonus.
  ///
  /// In en, this message translates to:
  /// **'Damage bonus'**
  String get itemModifierKindDamageBonus;

  /// No description provided for @itemModifierKindSpeedBonus.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get itemModifierKindSpeedBonus;

  /// No description provided for @itemModifierKindHitPointsMaxBonus.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get itemModifierKindHitPointsMaxBonus;

  /// No description provided for @itemModifierKindInitiativeBonus.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get itemModifierKindInitiativeBonus;

  /// No description provided for @itemModifierAbilityBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} {ability}'**
  String itemModifierAbilityBonus(String value, String ability);

  /// No description provided for @itemModifierAbilityBonusAny.
  ///
  /// In en, this message translates to:
  /// **'{value} to an ability'**
  String itemModifierAbilityBonusAny(String value);

  /// No description provided for @itemModifierAbilitySet.
  ///
  /// In en, this message translates to:
  /// **'{ability} {value}'**
  String itemModifierAbilitySet(String ability, int value);

  /// No description provided for @itemModifierAbilitySetAny.
  ///
  /// In en, this message translates to:
  /// **'Ability {value}'**
  String itemModifierAbilitySetAny(int value);

  /// No description provided for @itemModifierSaveBonusAll.
  ///
  /// In en, this message translates to:
  /// **'{value} to all saves'**
  String itemModifierSaveBonusAll(String value);

  /// No description provided for @itemModifierSaveBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} to the {ability} save'**
  String itemModifierSaveBonus(String value, String ability);

  /// No description provided for @itemModifierSkillBonusAll.
  ///
  /// In en, this message translates to:
  /// **'{value} to all skills'**
  String itemModifierSkillBonusAll(String value);

  /// No description provided for @itemModifierSkillBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} {skill}'**
  String itemModifierSkillBonus(String value, String skill);

  /// No description provided for @itemModifierArmorClassBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} AC'**
  String itemModifierArmorClassBonus(String value);

  /// No description provided for @itemModifierAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} to attack rolls'**
  String itemModifierAttackBonus(String value);

  /// No description provided for @itemModifierDamageBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} to damage'**
  String itemModifierDamageBonus(String value);

  /// No description provided for @itemModifierSpeedBonus.
  ///
  /// In en, this message translates to:
  /// **'{distance} of speed'**
  String itemModifierSpeedBonus(String distance);

  /// No description provided for @itemModifierHitPointsMaxBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} max HP'**
  String itemModifierHitPointsMaxBonus(String value);

  /// No description provided for @itemModifierInitiativeBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} to initiative'**
  String itemModifierInitiativeBonus(String value);

  /// No description provided for @itemModifierResourceMaxBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} to the maximum uses of {resource}'**
  String itemModifierResourceMaxBonus(String value, String resource);

  /// No description provided for @itemModifierAnyResource.
  ///
  /// In en, this message translates to:
  /// **'a resource'**
  String get itemModifierAnyResource;

  /// No description provided for @itemFactsRarity.
  ///
  /// In en, this message translates to:
  /// **'Rarity'**
  String get itemFactsRarity;

  /// No description provided for @itemFactsAttunement.
  ///
  /// In en, this message translates to:
  /// **'Attunement'**
  String get itemFactsAttunement;

  /// No description provided for @itemFactsAttunementRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get itemFactsAttunementRequired;

  /// No description provided for @itemFactsWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get itemFactsWeight;

  /// No description provided for @itemFactsDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get itemFactsDamage;

  /// No description provided for @itemFactsVersatile.
  ///
  /// In en, this message translates to:
  /// **'Versatile'**
  String get itemFactsVersatile;

  /// No description provided for @itemFactsRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get itemFactsRange;

  /// No description provided for @itemFactsProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get itemFactsProperties;

  /// No description provided for @itemFactsArmorClass.
  ///
  /// In en, this message translates to:
  /// **'Armor class'**
  String get itemFactsArmorClass;

  /// No description provided for @itemFactsMinStrength.
  ///
  /// In en, this message translates to:
  /// **'Minimum strength'**
  String get itemFactsMinStrength;

  /// No description provided for @itemFactsStealth.
  ///
  /// In en, this message translates to:
  /// **'Stealth'**
  String get itemFactsStealth;

  /// No description provided for @itemFactsStealthDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get itemFactsStealthDisadvantage;

  /// No description provided for @itemFactsArmorDex.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex mod.'**
  String itemFactsArmorDex(int base);

  /// No description provided for @itemFactsArmorDexMax.
  ///
  /// In en, this message translates to:
  /// **'{base} + Dex mod. (max. {max})'**
  String itemFactsArmorDexMax(int base, int max);

  /// No description provided for @itemExtrasAttunement.
  ///
  /// In en, this message translates to:
  /// **'Attunement'**
  String get itemExtrasAttunement;

  /// No description provided for @itemExtrasArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC {value}'**
  String itemExtrasArmorClass(int value);

  /// No description provided for @catalogFormatExpandedList.
  ///
  /// In en, this message translates to:
  /// **'Expanded list: {subclass}'**
  String catalogFormatExpandedList(String subclass);

  /// No description provided for @classPanelsGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} (level {level})'**
  String classPanelsGroupTitle(String name, int level);

  /// No description provided for @concentrationWho.
  ///
  /// In en, this message translates to:
  /// **'{name}: '**
  String concentrationWho(String name);

  /// No description provided for @concentrationLost.
  ///
  /// In en, this message translates to:
  /// **'You lose concentration on {spell}.'**
  String concentrationLost(String spell);

  /// No description provided for @concentrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get concentrationTitle;

  /// No description provided for @concentrationTitleOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s concentration'**
  String concentrationTitleOf(String name);

  /// No description provided for @concentrationSavePrompt.
  ///
  /// In en, this message translates to:
  /// **'Did you pass the Constitution save (DC {dc})?\nYou are concentrating on {spell}.'**
  String concentrationSavePrompt(int dc, String spell);

  /// No description provided for @concentrationSaveRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll save'**
  String get concentrationSaveRoll;

  /// No description provided for @concentrationNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get concentrationNo;

  /// No description provided for @concentrationYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get concentrationYes;

  /// No description provided for @concentrationSaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Constitution save (DC {dc})'**
  String concentrationSaveLabel(int dc);

  /// No description provided for @concentrationHeld.
  ///
  /// In en, this message translates to:
  /// **'{total} against DC {dc}: you keep concentrating on {spell}.'**
  String concentrationHeld(int total, int dc, String spell);

  /// No description provided for @concentrationReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Change concentration'**
  String get concentrationReplaceTitle;

  /// No description provided for @concentrationReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'You will stop concentrating on {name}.'**
  String concentrationReplaceBody(String name);

  /// No description provided for @concentrationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get concentrationCancel;

  /// No description provided for @concentrationContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get concentrationContinue;

  /// No description provided for @recoveryArcane.
  ///
  /// In en, this message translates to:
  /// **'Arcane Recovery'**
  String get recoveryArcane;

  /// No description provided for @recoveryNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural Recovery'**
  String get recoveryNatural;

  /// No description provided for @recoveryReminderPrompt.
  ///
  /// In en, this message translates to:
  /// **'Use {label}?'**
  String recoveryReminderPrompt(String label);

  /// No description provided for @recoveryReminderUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get recoveryReminderUse;

  /// No description provided for @recoveryReminderApplied.
  ///
  /// In en, this message translates to:
  /// **'{label} applied.'**
  String recoveryReminderApplied(String label);

  /// No description provided for @slotTriggerRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice}'**
  String slotTriggerRoll(String dice);

  /// No description provided for @slotTriggerOpenTable.
  ///
  /// In en, this message translates to:
  /// **'Roll on {table}'**
  String slotTriggerOpenTable(String table);

  /// No description provided for @slotTriggerRestore.
  ///
  /// In en, this message translates to:
  /// **'Recover {name}'**
  String slotTriggerRestore(String name);

  /// No description provided for @slotTriggerRestored.
  ///
  /// In en, this message translates to:
  /// **'{name}: use recovered.'**
  String slotTriggerRestored(String name);

  /// No description provided for @slotTriggerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get slotTriggerDismiss;

  /// No description provided for @combatOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Nothing was changed.'**
  String get combatOffline;

  /// No description provided for @numberPromptMinOnly.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} up.'**
  String numberPromptMinOnly(int min);

  /// No description provided for @numberPromptRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between {min} and {max}.'**
  String numberPromptRange(int min, int max);

  /// No description provided for @numberPromptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get numberPromptCancel;

  /// No description provided for @numberPromptConfirm.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get numberPromptConfirm;

  /// No description provided for @featureInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'View feature'**
  String get featureInfoTooltip;

  /// No description provided for @combatRowsViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get combatRowsViewMore;

  /// No description provided for @combatRowsNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get combatRowsNoDescription;

  /// No description provided for @combatUndoChangedSince.
  ///
  /// In en, this message translates to:
  /// **'{name} has changed since: it cannot be undone.'**
  String combatUndoChangedSince(String name);

  /// No description provided for @combatUndoDone.
  ///
  /// In en, this message translates to:
  /// **'Undone: {message}.'**
  String combatUndoDone(String message);

  /// No description provided for @combatUndoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get combatUndoAction;

  /// No description provided for @combatUndoDamage.
  ///
  /// In en, this message translates to:
  /// **'−{amount} HP to {name}'**
  String combatUndoDamage(int amount, String name);

  /// No description provided for @combatUndoHeal.
  ///
  /// In en, this message translates to:
  /// **'+{amount} HP to {name}'**
  String combatUndoHeal(int amount, String name);

  /// No description provided for @combatUndoTemporary.
  ///
  /// In en, this message translates to:
  /// **'{change, select, gain{+{amount} temporary HP to {name}} other{−{amount} temporary HP to {name}}}'**
  String combatUndoTemporary(String change, int amount, String name);

  /// No description provided for @combatStatusConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get combatStatusConditions;

  /// No description provided for @combatStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get combatStatusTitle;

  /// No description provided for @combatStatusArmorClass.
  ///
  /// In en, this message translates to:
  /// **'Armor Class'**
  String get combatStatusArmorClass;

  /// No description provided for @combatStatusInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get combatStatusInitiative;

  /// No description provided for @combatStatusRollInitiative.
  ///
  /// In en, this message translates to:
  /// **'Roll initiative'**
  String get combatStatusRollInitiative;

  /// No description provided for @combatStatusSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get combatStatusSpeed;

  /// No description provided for @combatStatusPassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive Perception'**
  String get combatStatusPassivePerception;

  /// No description provided for @combatStatusProficiencyBonus.
  ///
  /// In en, this message translates to:
  /// **'Proficiency bonus'**
  String get combatStatusProficiencyBonus;

  /// No description provided for @combatStatusInspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get combatStatusInspiration;

  /// No description provided for @combatStatusInspirationRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove an inspiration point'**
  String get combatStatusInspirationRemove;

  /// No description provided for @combatStatusInspirationGive.
  ///
  /// In en, this message translates to:
  /// **'Give an inspiration point'**
  String get combatStatusInspirationGive;

  /// No description provided for @combatStatusInspirationSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend: advantage'**
  String get combatStatusInspirationSpend;

  /// No description provided for @combatStatusInspirationSpent.
  ///
  /// In en, this message translates to:
  /// **'Inspiration spent: your next roll has advantage.'**
  String get combatStatusInspirationSpent;

  /// No description provided for @attacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get attacksTitle;

  /// No description provided for @attacksHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Long press \"Roll attack\" for advantage or disadvantage.'**
  String get attacksHoldHint;

  /// No description provided for @attacksRollLabel.
  ///
  /// In en, this message translates to:
  /// **'Attack: {name}'**
  String attacksRollLabel(String name);

  /// No description provided for @attacksRollLabelPower.
  ///
  /// In en, this message translates to:
  /// **'Attack: {name} ({power})'**
  String attacksRollLabelPower(String name, String power);

  /// No description provided for @attacksModeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get attacksModeNormal;

  /// No description provided for @attacksModeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'With advantage'**
  String get attacksModeAdvantage;

  /// No description provided for @attacksModeDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'With disadvantage'**
  String get attacksModeDisadvantage;

  /// No description provided for @attacksRange.
  ///
  /// In en, this message translates to:
  /// **'Range {range}'**
  String attacksRange(String range);

  /// No description provided for @attacksRollAttack.
  ///
  /// In en, this message translates to:
  /// **'Roll attack'**
  String get attacksRollAttack;

  /// No description provided for @attacksDamageTitle.
  ///
  /// In en, this message translates to:
  /// **'Damage: {name}'**
  String attacksDamageTitle(String name);

  /// No description provided for @attacksNoDamage.
  ///
  /// In en, this message translates to:
  /// **'No damage'**
  String get attacksNoDamage;

  /// No description provided for @attacksNaturalWeapon.
  ///
  /// In en, this message translates to:
  /// **'Natural weapon · {notes}'**
  String attacksNaturalWeapon(String notes);

  /// No description provided for @attacksCriticalRange.
  ///
  /// In en, this message translates to:
  /// **'Critical on {range}-20'**
  String attacksCriticalRange(int range);

  /// No description provided for @attacksPowerTooltip.
  ///
  /// In en, this message translates to:
  /// **'{source}: −{penalty} to attack, +{bonus} to damage'**
  String attacksPowerTooltip(String source, int penalty, int bonus);

  /// No description provided for @attacksVersatile.
  ///
  /// In en, this message translates to:
  /// **'Versatile ({dice})'**
  String attacksVersatile(String dice);

  /// No description provided for @attacksCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get attacksCritical;

  /// No description provided for @attacksDamageLabel.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, critical{Damage: {name} (critical)} both{Damage: {name} (critical) ({power})} power{Damage: {name} ({power})} other{Damage: {name}}}'**
  String attacksDamageLabel(String mode, String name, String power);

  /// No description provided for @attacksRollDamage.
  ///
  /// In en, this message translates to:
  /// **'Roll damage'**
  String get attacksRollDamage;

  /// No description provided for @companionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} companions'**
  String companionCount(int count, int max);

  /// No description provided for @companionBudgetMax.
  ///
  /// In en, this message translates to:
  /// **'Total max. CR {value}'**
  String companionBudgetMax(String value);

  /// No description provided for @companionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add companion'**
  String get companionAdd;

  /// No description provided for @companionAnimalTitle.
  ///
  /// In en, this message translates to:
  /// **'Animal companion'**
  String get companionAnimalTitle;

  /// No description provided for @companionTitle.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get companionTitle;

  /// No description provided for @companionPickBeast.
  ///
  /// In en, this message translates to:
  /// **'{feature}: choose a beast ({filter}).'**
  String companionPickBeast(String feature, String filter);

  /// No description provided for @companionPickCreature.
  ///
  /// In en, this message translates to:
  /// **'{feature}: choose a creature from the list.'**
  String companionPickCreature(String feature);

  /// No description provided for @companionChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose companion'**
  String get companionChoose;

  /// No description provided for @companionJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joins the party.'**
  String companionJoined(String name);

  /// No description provided for @companionSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the DM for approval'**
  String get companionSentToDm;

  /// No description provided for @companionNowYours.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your companion.'**
  String companionNowYours(String name);

  /// No description provided for @companionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get companionRetry;

  /// No description provided for @companionBeastsOf.
  ///
  /// In en, this message translates to:
  /// **'Beasts: {filter}.'**
  String companionBeastsOf(String filter);

  /// No description provided for @companionNoBeasts.
  ///
  /// In en, this message translates to:
  /// **'No beasts match the filter.'**
  String get companionNoBeasts;

  /// No description provided for @companionCr.
  ///
  /// In en, this message translates to:
  /// **'CR {value}'**
  String companionCr(String value);

  /// No description provided for @companionAc.
  ///
  /// In en, this message translates to:
  /// **'AC {value}'**
  String companionAc(int value);

  /// No description provided for @companionHp.
  ///
  /// In en, this message translates to:
  /// **'{value} HP'**
  String companionHp(int value);

  /// No description provided for @companionBudgetLeft.
  ///
  /// In en, this message translates to:
  /// **'CR available: {value}.'**
  String companionBudgetLeft(String value);

  /// No description provided for @companionNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Companion name'**
  String get companionNameTitle;

  /// No description provided for @companionNameTitleOf.
  ///
  /// In en, this message translates to:
  /// **'Your {beast}'**
  String companionNameTitleOf(String beast);

  /// No description provided for @companionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get companionNameLabel;

  /// No description provided for @companionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get companionCancel;

  /// No description provided for @companionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get companionSave;

  /// No description provided for @companionAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get companionAmountInvalid;

  /// No description provided for @companionRenamed.
  ///
  /// In en, this message translates to:
  /// **'Companion renamed.'**
  String get companionRenamed;

  /// No description provided for @companionRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove companion'**
  String get companionRemoveTitle;

  /// No description provided for @companionRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{companion} stops accompanying {name}.'**
  String companionRemoveBody(String companion, String name);

  /// No description provided for @companionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get companionRemove;

  /// No description provided for @companionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Companion removed.'**
  String get companionRemoved;

  /// No description provided for @companionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Companion: {name}'**
  String companionCardTitle(String name);

  /// No description provided for @companionOptions.
  ///
  /// In en, this message translates to:
  /// **'Companion options'**
  String get companionOptions;

  /// No description provided for @companionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get companionRename;

  /// No description provided for @companionChangeBeast.
  ///
  /// In en, this message translates to:
  /// **'Change beast'**
  String get companionChangeBeast;

  /// No description provided for @companionChangeCreature.
  ///
  /// In en, this message translates to:
  /// **'Change creature'**
  String get companionChangeCreature;

  /// No description provided for @companionBeastMissing.
  ///
  /// In en, this message translates to:
  /// **'The beast is no longer in the catalog.'**
  String get companionBeastMissing;

  /// No description provided for @companionMaxHp.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s maximum HP'**
  String companionMaxHp(String name);

  /// No description provided for @companionDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage the companion'**
  String get companionDamage;

  /// No description provided for @companionAmount.
  ///
  /// In en, this message translates to:
  /// **'Damage / healing'**
  String get companionAmount;

  /// No description provided for @companionHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal the companion'**
  String get companionHeal;

  /// No description provided for @companionAcShort.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get companionAcShort;

  /// No description provided for @companionAcOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s AC'**
  String companionAcOf(String name);

  /// No description provided for @companionPassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive Perception'**
  String get companionPassivePerception;

  /// No description provided for @companionSaves.
  ///
  /// In en, this message translates to:
  /// **'Saving throws'**
  String get companionSaves;

  /// No description provided for @companionSaveOf.
  ///
  /// In en, this message translates to:
  /// **'{ability} save'**
  String companionSaveOf(String ability);

  /// No description provided for @companionSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get companionSkills;

  /// No description provided for @companionActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get companionActions;

  /// No description provided for @companionLevelFeatures.
  ///
  /// In en, this message translates to:
  /// **'Improvements by level'**
  String get companionLevelFeatures;

  /// No description provided for @companionLevelFeature.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String companionLevelFeature(int level);

  /// No description provided for @companionAttackOf.
  ///
  /// In en, this message translates to:
  /// **'{name}: attack'**
  String companionAttackOf(String name);

  /// No description provided for @companionDamageText.
  ///
  /// In en, this message translates to:
  /// **'damage {value}'**
  String companionDamageText(String value);

  /// No description provided for @companionDamageBonusOf.
  ///
  /// In en, this message translates to:
  /// **'{name}: damage bonus'**
  String companionDamageBonusOf(String name);

  /// No description provided for @restShortDone.
  ///
  /// In en, this message translates to:
  /// **'Short rest completed.'**
  String get restShortDone;

  /// No description provided for @restLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get restLongTitle;

  /// No description provided for @restLongMessage.
  ///
  /// In en, this message translates to:
  /// **'{variant, select, all{Hit points, spell slots and the resources that recharge on a long rest will be recovered, and all hit dice.} source{Hit points, spell slots and the resources that recharge on a long rest will be recovered, and all hit dice ({source}).} other{Hit points, spell slots and the resources that recharge on a long rest will be recovered.}}'**
  String restLongMessage(String variant, String source);

  /// No description provided for @restConfirm.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restConfirm;

  /// No description provided for @restLongDone.
  ///
  /// In en, this message translates to:
  /// **'Long rest completed.'**
  String get restLongDone;

  /// No description provided for @restRequestShortSent.
  ///
  /// In en, this message translates to:
  /// **'Short rest request sent to the DM.'**
  String get restRequestShortSent;

  /// No description provided for @restRequestLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a long rest'**
  String get restRequestLongTitle;

  /// No description provided for @restRequestLongMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount, select, all{The DM will receive the request. Once approved, hit points, spell slots, long rest resources and all hit dice will be recovered.} other{The DM will receive the request. Once approved, hit points, spell slots, long rest resources and half of the hit dice will be recovered.}}'**
  String restRequestLongMessage(String amount);

  /// No description provided for @restRequestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get restRequestConfirm;

  /// No description provided for @restRequestLongSent.
  ///
  /// In en, this message translates to:
  /// **'Long rest request sent to the DM.'**
  String get restRequestLongSent;

  /// No description provided for @restRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Rest request cancelled.'**
  String get restRequestCancelled;

  /// No description provided for @restApproved.
  ///
  /// In en, this message translates to:
  /// **'Rest approved'**
  String get restApproved;

  /// No description provided for @restNoLongerPending.
  ///
  /// In en, this message translates to:
  /// **'The rest request is no longer pending.'**
  String get restNoLongerPending;

  /// No description provided for @restTitle.
  ///
  /// In en, this message translates to:
  /// **'Rests'**
  String get restTitle;

  /// No description provided for @restShort.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get restShort;

  /// No description provided for @restLong.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get restLong;

  /// No description provided for @restRequestShort.
  ///
  /// In en, this message translates to:
  /// **'Request short rest'**
  String get restRequestShort;

  /// No description provided for @restRequestLong.
  ///
  /// In en, this message translates to:
  /// **'Request long rest'**
  String get restRequestLong;

  /// No description provided for @restWaitingForDm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the DM · {description}'**
  String restWaitingForDm(String description);

  /// No description provided for @restCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get restCancel;

  /// No description provided for @restNoHitDice.
  ///
  /// In en, this message translates to:
  /// **'This character has no hit dice.'**
  String get restNoHitDice;

  /// No description provided for @restHitDiceLine.
  ///
  /// In en, this message translates to:
  /// **'{className} (d{die})\n{remaining} of {total} left'**
  String restHitDiceLine(String className, int die, int remaining, int total);

  /// No description provided for @restLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get restLess;

  /// No description provided for @restMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get restMore;

  /// No description provided for @restRequestSheetPrompt.
  ///
  /// In en, this message translates to:
  /// **'How many hit dice do you want to spend to recover hit points?'**
  String get restRequestSheetPrompt;

  /// No description provided for @restRequestNoHitDice.
  ///
  /// In en, this message translates to:
  /// **'No hit dice: only short rest resources will recharge.'**
  String get restRequestNoHitDice;

  /// No description provided for @restRequestHealing.
  ///
  /// In en, this message translates to:
  /// **'Expected healing: {healing}'**
  String restRequestHealing(String healing);

  /// No description provided for @restRequestAfterApproval.
  ///
  /// In en, this message translates to:
  /// **'The rest is applied when the DM approves it.'**
  String get restRequestAfterApproval;

  /// No description provided for @restRequestSheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Request rest'**
  String get restRequestSheetConfirm;

  /// No description provided for @restDialogPrompt.
  ///
  /// In en, this message translates to:
  /// **'How many hit dice are spent to recover hit points?'**
  String get restDialogPrompt;

  /// No description provided for @combatSectionActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get combatSectionActions;

  /// No description provided for @combatSectionSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get combatSectionSpells;

  /// No description provided for @combatSectionResources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get combatSectionResources;

  /// No description provided for @combatSectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get combatSectionStatus;

  /// No description provided for @combatSectionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get combatSectionMore;

  /// No description provided for @combatViewConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get combatViewConditions;

  /// No description provided for @resourcesNoPactSlots.
  ///
  /// In en, this message translates to:
  /// **'No pact slots left.'**
  String get resourcesNoPactSlots;

  /// No description provided for @resourcesNoSlotsLevel.
  ///
  /// In en, this message translates to:
  /// **'No level {level} slots left.'**
  String resourcesNoSlotsLevel(int level);

  /// No description provided for @resourcesSlotsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{label}: {available} of {max} available'**
  String resourcesSlotsAvailable(String label, int available, int max);

  /// No description provided for @resourcesSlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spell slots'**
  String get resourcesSlotsTitle;

  /// No description provided for @resourcesSlotLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String resourcesSlotLevel(int level);

  /// No description provided for @resourcesPactLevel.
  ///
  /// In en, this message translates to:
  /// **'Pact (lvl. {level})'**
  String resourcesPactLevel(int level);

  /// No description provided for @resourcesPact.
  ///
  /// In en, this message translates to:
  /// **'Pact'**
  String get resourcesPact;

  /// No description provided for @resourcesPactRecovery.
  ///
  /// In en, this message translates to:
  /// **'They recover with a short or long rest.'**
  String get resourcesPactRecovery;

  /// No description provided for @resourcesSlotsHintDesktop.
  ///
  /// In en, this message translates to:
  /// **'Click to spend a slot; right click to recover it.'**
  String get resourcesSlotsHintDesktop;

  /// No description provided for @resourcesSlotsHintTouch.
  ///
  /// In en, this message translates to:
  /// **'Tap to spend a slot; long press to recover it.'**
  String get resourcesSlotsHintTouch;

  /// No description provided for @resourcesInitiativeDone.
  ///
  /// In en, this message translates to:
  /// **'Resources recovered on rolling initiative.'**
  String get resourcesInitiativeDone;

  /// No description provided for @resourcesInitiative.
  ///
  /// In en, this message translates to:
  /// **'Recover on rolling initiative'**
  String get resourcesInitiative;

  /// No description provided for @resourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resourcesTitle;

  /// No description provided for @resourcesBetweenTurns.
  ///
  /// In en, this message translates to:
  /// **'Between turns'**
  String get resourcesBetweenTurns;

  /// No description provided for @resourceTimingOutOfTurn.
  ///
  /// In en, this message translates to:
  /// **'Spent at the end of another creature\'s turn'**
  String get resourceTimingOutOfTurn;

  /// No description provided for @resourceTimingReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get resourceTimingReaction;

  /// No description provided for @resourceAllowsOwnAction.
  ///
  /// In en, this message translates to:
  /// **'Own action'**
  String get resourceAllowsOwnAction;

  /// No description provided for @resourceAllowsAllyAction.
  ///
  /// In en, this message translates to:
  /// **'Ally\'s action'**
  String get resourceAllowsAllyAction;

  /// No description provided for @resourcesNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get resourcesNoDescription;

  /// No description provided for @resourcesNoUses.
  ///
  /// In en, this message translates to:
  /// **'No uses of {name} left.'**
  String resourcesNoUses(String name);

  /// No description provided for @resourcesRechargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Recharge of {name}'**
  String resourcesRechargeTitle(String name);

  /// No description provided for @resourcesRechargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Result of the {dice} (recovers on {min} or more)'**
  String resourcesRechargeLabel(String dice, int min);

  /// No description provided for @resourcesRecharged.
  ///
  /// In en, this message translates to:
  /// **'{name} recharges.'**
  String resourcesRecharged(String name);

  /// No description provided for @resourcesNotRecharged.
  ///
  /// In en, this message translates to:
  /// **'{name} does not recharge this time.'**
  String resourcesNotRecharged(String name);

  /// No description provided for @resourcesPointsLeft.
  ///
  /// In en, this message translates to:
  /// **'Points left'**
  String get resourcesPointsLeft;

  /// No description provided for @resourcesViewOrigin.
  ///
  /// In en, this message translates to:
  /// **'View origin'**
  String get resourcesViewOrigin;

  /// No description provided for @resourcesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{name}: {available} of {max}'**
  String resourcesAvailable(String name, int available, int max);

  /// No description provided for @resourcesSpendOne.
  ///
  /// In en, this message translates to:
  /// **'Spend 1'**
  String get resourcesSpendOne;

  /// No description provided for @resourcesRestoreOne.
  ///
  /// In en, this message translates to:
  /// **'Recover 1'**
  String get resourcesRestoreOne;

  /// No description provided for @resourcesUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get resourcesUse;

  /// No description provided for @resourcesMaximum.
  ///
  /// In en, this message translates to:
  /// **'Maximum {max}'**
  String resourcesMaximum(int max);

  /// No description provided for @resourcesRollsPending.
  ///
  /// In en, this message translates to:
  /// **'Rolls waiting to be noted'**
  String get resourcesRollsPending;

  /// No description provided for @resourcesRolls.
  ///
  /// In en, this message translates to:
  /// **'Rolls: {rolls}'**
  String resourcesRolls(String rolls);

  /// No description provided for @resourcesRollDie.
  ///
  /// In en, this message translates to:
  /// **'Roll {dice}'**
  String resourcesRollDie(String dice);

  /// No description provided for @resourcesSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get resourcesSpend;

  /// No description provided for @resourcesSpentFromPanel.
  ///
  /// In en, this message translates to:
  /// **'Spent from the class panel'**
  String get resourcesSpentFromPanel;

  /// No description provided for @resourcesSpendTitle.
  ///
  /// In en, this message translates to:
  /// **'Spend {name}'**
  String resourcesSpendTitle(String name);

  /// No description provided for @resourcesSpendAmount.
  ///
  /// In en, this message translates to:
  /// **'Points to spend (1 to {max})'**
  String resourcesSpendAmount(int max);

  /// No description provided for @resourcesSpendHit.
  ///
  /// In en, this message translates to:
  /// **'Hit'**
  String get resourcesSpendHit;

  /// No description provided for @resourcesSpendMiss.
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get resourcesSpendMiss;

  /// No description provided for @resourcesSpendCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get resourcesSpendCancel;

  /// No description provided for @resourcesMissKept.
  ///
  /// In en, this message translates to:
  /// **'Miss: {name} keeps its points.'**
  String resourcesMissKept(String name);

  /// No description provided for @resourcesRegainHalf.
  ///
  /// In en, this message translates to:
  /// **'recovers half'**
  String get resourcesRegainHalf;

  /// No description provided for @resourcesRegainAmount.
  ///
  /// In en, this message translates to:
  /// **'recovers {amount}'**
  String resourcesRegainAmount(String amount);

  /// No description provided for @resourcesRechargeRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll recharge ({roll})'**
  String resourcesRechargeRoll(String roll);

  /// No description provided for @resourcesItemGone.
  ///
  /// In en, this message translates to:
  /// **'The item is no longer in the inventory.'**
  String get resourcesItemGone;

  /// No description provided for @resourcesUsed.
  ///
  /// In en, this message translates to:
  /// **'Used: {name}.'**
  String resourcesUsed(String name);

  /// No description provided for @resourcesConsumables.
  ///
  /// In en, this message translates to:
  /// **'Quick consumables'**
  String get resourcesConsumables;

  /// No description provided for @resourcesQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {quantity}'**
  String resourcesQuantity(int quantity);

  /// No description provided for @resourcesQuantityCharges.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {quantity} · Charges: {charges}'**
  String resourcesQuantityCharges(int quantity, int charges);

  /// No description provided for @spellsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get spellsTitle;

  /// No description provided for @spellsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get spellsShow;

  /// No description provided for @spellsPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare spells'**
  String get spellsPrepare;

  /// No description provided for @spellsCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips'**
  String get spellsCantrips;

  /// No description provided for @spellsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String spellsLevel(int level);

  /// No description provided for @spellsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading spells…'**
  String get spellsLoading;

  /// No description provided for @spellsAttackLabel.
  ///
  /// In en, this message translates to:
  /// **'Attack: {name}'**
  String spellsAttackLabel(String name);

  /// No description provided for @spellsDamageLabel.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, critical{Damage: {name} (critical)} both{Damage: {name} (level {level}) (critical)} level{Damage: {name} (level {level})} other{Damage: {name}}}'**
  String spellsDamageLabel(String mode, String name, int level);

  /// No description provided for @spellsHealLabel.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, level{Healing: {name} (level {level})} other{Healing: {name}}}'**
  String spellsHealLabel(String mode, String name, int level);

  /// No description provided for @spellsCostCantrip.
  ///
  /// In en, this message translates to:
  /// **'Cantrip'**
  String get spellsCostCantrip;

  /// No description provided for @spellsCostAtWill.
  ///
  /// In en, this message translates to:
  /// **'At will'**
  String get spellsCostAtWill;

  /// No description provided for @spellsCostUse.
  ///
  /// In en, this message translates to:
  /// **'{count}/{recharge}'**
  String spellsCostUse(int count, String recharge);

  /// No description provided for @spellsCostRitual.
  ///
  /// In en, this message translates to:
  /// **'Ritual'**
  String get spellsCostRitual;

  /// No description provided for @spellsCostHitPoints.
  ///
  /// In en, this message translates to:
  /// **'{cost} HP'**
  String spellsCostHitPoints(int cost);

  /// No description provided for @spellsCostSlot.
  ///
  /// In en, this message translates to:
  /// **'Level {level} slot'**
  String spellsCostSlot(int level);

  /// No description provided for @spellsNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No level {level} slots left.'**
  String spellsNoSlots(int level);

  /// No description provided for @spellsCastUse.
  ///
  /// In en, this message translates to:
  /// **'Use of {name} spent ({left} left)'**
  String spellsCastUse(String name, int left);

  /// No description provided for @spellsCastHitPoints.
  ///
  /// In en, this message translates to:
  /// **'{name} cast at level {level}: you lose {lost} HP'**
  String spellsCastHitPoints(String name, int level, int lost);

  /// No description provided for @spellsCastRitual.
  ///
  /// In en, this message translates to:
  /// **'{name} cast as a ritual (10 minutes more)'**
  String spellsCastRitual(String name);

  /// No description provided for @spellsCastAtWill.
  ///
  /// In en, this message translates to:
  /// **'{name} cast at will'**
  String spellsCastAtWill(String name);

  /// No description provided for @spellsCastCantrip.
  ///
  /// In en, this message translates to:
  /// **'{name} cast'**
  String spellsCastCantrip(String name);

  /// No description provided for @spellsCastSlot.
  ///
  /// In en, this message translates to:
  /// **'Level {level} slot spent'**
  String spellsCastSlot(int level);

  /// No description provided for @spellsCastSlotNamed.
  ///
  /// In en, this message translates to:
  /// **'Level {level} slot spent: {name}'**
  String spellsCastSlotNamed(int level, String name);

  /// No description provided for @spellsCastConcentrating.
  ///
  /// In en, this message translates to:
  /// **'{message}. Concentrating on {name}.'**
  String spellsCastConcentrating(String message, String name);

  /// No description provided for @spellsCastDone.
  ///
  /// In en, this message translates to:
  /// **'{message}.'**
  String spellsCastDone(String message);

  /// No description provided for @spellsConcentrating.
  ///
  /// In en, this message translates to:
  /// **'Concentrating on {name}.'**
  String spellsConcentrating(String name);

  /// No description provided for @spellsAttackRanged.
  ///
  /// In en, this message translates to:
  /// **'Ranged attack'**
  String get spellsAttackRanged;

  /// No description provided for @spellsAttackMelee.
  ///
  /// In en, this message translates to:
  /// **'Melee attack'**
  String get spellsAttackMelee;

  /// No description provided for @spellsAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get spellsAttack;

  /// No description provided for @spellsAttackSpell.
  ///
  /// In en, this message translates to:
  /// **'Spell attack: {name}'**
  String spellsAttackSpell(String name);

  /// No description provided for @spellsSaveOf.
  ///
  /// In en, this message translates to:
  /// **'{ability} save'**
  String spellsSaveOf(String ability);

  /// No description provided for @spellsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get spellsSave;

  /// No description provided for @spellsSaveDcTitle.
  ///
  /// In en, this message translates to:
  /// **'Save DC: {name}'**
  String spellsSaveDcTitle(String name);

  /// No description provided for @spellsSaveDcAbility.
  ///
  /// In en, this message translates to:
  /// **'DC {dc} ({ability})'**
  String spellsSaveDcAbility(int dc, String ability);

  /// No description provided for @spellsSaveDc.
  ///
  /// In en, this message translates to:
  /// **'DC {dc}'**
  String spellsSaveDc(int dc);

  /// No description provided for @spellsDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get spellsDamage;

  /// No description provided for @spellsDamageTitle.
  ///
  /// In en, this message translates to:
  /// **'Damage: {name}'**
  String spellsDamageTitle(String name);

  /// No description provided for @spellsTableCharacterLevel.
  ///
  /// In en, this message translates to:
  /// **'Spell table at character level {level}: {dice}'**
  String spellsTableCharacterLevel(int level, String dice);

  /// No description provided for @spellsTableLevel.
  ///
  /// In en, this message translates to:
  /// **'Spell table at level {level}: {dice}'**
  String spellsTableLevel(int level, String dice);

  /// No description provided for @spellsCriticalDoubled.
  ///
  /// In en, this message translates to:
  /// **'Critical: doubled dice ({damage})'**
  String spellsCriticalDoubled(String damage);

  /// No description provided for @spellsNoAbilityModifier.
  ///
  /// In en, this message translates to:
  /// **'No ability modifier'**
  String get spellsNoAbilityModifier;

  /// No description provided for @spellsHeal.
  ///
  /// In en, this message translates to:
  /// **'Heals'**
  String get spellsHeal;

  /// No description provided for @spellsHealTitle.
  ///
  /// In en, this message translates to:
  /// **'Healing: {name}'**
  String spellsHealTitle(String name);

  /// No description provided for @spellsAbilityModifier.
  ///
  /// In en, this message translates to:
  /// **'Ability modifier'**
  String get spellsAbilityModifier;

  /// No description provided for @spellsAbilityModifierOf.
  ///
  /// In en, this message translates to:
  /// **'{ability} modifier'**
  String spellsAbilityModifierOf(String ability);

  /// No description provided for @spellsConcentrated.
  ///
  /// In en, this message translates to:
  /// **'Concentrating'**
  String get spellsConcentrated;

  /// No description provided for @spellsConcentrate.
  ///
  /// In en, this message translates to:
  /// **'Concentrate'**
  String get spellsConcentrate;

  /// No description provided for @spellsNoUsesUntil.
  ///
  /// In en, this message translates to:
  /// **'No uses until {recharge}'**
  String spellsNoUsesUntil(String recharge);

  /// No description provided for @spellsCastAsRitual.
  ///
  /// In en, this message translates to:
  /// **'Cast as ritual'**
  String get spellsCastAsRitual;

  /// No description provided for @spellsCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get spellsCast;

  /// No description provided for @spellsNotPrepared.
  ///
  /// In en, this message translates to:
  /// **'Not prepared'**
  String get spellsNotPrepared;

  /// No description provided for @spellsConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get spellsConcentration;

  /// No description provided for @spellsRitual.
  ///
  /// In en, this message translates to:
  /// **'Ritual'**
  String get spellsRitual;

  /// No description provided for @spellsHitPointCost.
  ///
  /// In en, this message translates to:
  /// **'No slots: casting it at level {level} costs {cost} HP.'**
  String spellsHitPointCost(int level, int cost);

  /// No description provided for @spellsCastAtLevel.
  ///
  /// In en, this message translates to:
  /// **'Cast at level'**
  String get spellsCastAtLevel;

  /// No description provided for @spellsRollAttack.
  ///
  /// In en, this message translates to:
  /// **'Roll attack'**
  String get spellsRollAttack;

  /// No description provided for @spellsCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get spellsCritical;

  /// No description provided for @spellsRollDamage.
  ///
  /// In en, this message translates to:
  /// **'Roll damage'**
  String get spellsRollDamage;

  /// No description provided for @spellsRollHeal.
  ///
  /// In en, this message translates to:
  /// **'Roll healing'**
  String get spellsRollHeal;

  /// No description provided for @spellsAsRitual.
  ///
  /// In en, this message translates to:
  /// **'As ritual'**
  String get spellsAsRitual;

  /// No description provided for @vitalsNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes to save.'**
  String get vitalsNoChanges;

  /// No description provided for @vitalsSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the DM for approval'**
  String get vitalsSentToDm;

  /// No description provided for @vitalsMaxReset.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP: back to the calculation.'**
  String get vitalsMaxReset;

  /// No description provided for @vitalsMaxUpdated.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP updated.'**
  String get vitalsMaxUpdated;

  /// No description provided for @vitalsAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get vitalsAmountInvalid;

  /// No description provided for @vitalsTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP'**
  String get vitalsTemporary;

  /// No description provided for @vitalsHpShort.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get vitalsHpShort;

  /// No description provided for @vitalsHpSemantics.
  ///
  /// In en, this message translates to:
  /// **'{current} of {max} hit points'**
  String vitalsHpSemantics(int current, int max);

  /// No description provided for @vitalsAddTemporary.
  ///
  /// In en, this message translates to:
  /// **'Add temporary HP'**
  String get vitalsAddTemporary;

  /// No description provided for @vitalsTempShort.
  ///
  /// In en, this message translates to:
  /// **'+{amount} temp'**
  String vitalsTempShort(int amount);

  /// No description provided for @vitalsTemporaryValue.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP: {amount}'**
  String vitalsTemporaryValue(int amount);

  /// No description provided for @vitalsTempAdd.
  ///
  /// In en, this message translates to:
  /// **'+ temp'**
  String get vitalsTempAdd;

  /// No description provided for @vitalsDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get vitalsDamage;

  /// No description provided for @vitalsAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get vitalsAmount;

  /// No description provided for @vitalsHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get vitalsHeal;

  /// No description provided for @vitalsBarLabel.
  ///
  /// In en, this message translates to:
  /// **'HP bar'**
  String get vitalsBarLabel;

  /// No description provided for @vitalsBarValue.
  ///
  /// In en, this message translates to:
  /// **'{current} of {max}'**
  String vitalsBarValue(int current, int max);

  /// No description provided for @vitalsMaxRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 999.'**
  String get vitalsMaxRange;

  /// No description provided for @vitalsMaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum HP'**
  String get vitalsMaxTitle;

  /// No description provided for @vitalsMaxOverridden.
  ///
  /// In en, this message translates to:
  /// **'Value set by hand. \"Back to the calculation\" uses the one from class and level.'**
  String get vitalsMaxOverridden;

  /// No description provided for @vitalsMaxManual.
  ///
  /// In en, this message translates to:
  /// **'Set a value by hand instead of the calculated one.'**
  String get vitalsMaxManual;

  /// No description provided for @vitalsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vitalsCancel;

  /// No description provided for @vitalsMaxResetButton.
  ///
  /// In en, this message translates to:
  /// **'Back to the calculation'**
  String get vitalsMaxResetButton;

  /// No description provided for @vitalsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vitalsSave;

  /// No description provided for @vitalsDeathSuccesses.
  ///
  /// In en, this message translates to:
  /// **'Successes'**
  String get vitalsDeathSuccesses;

  /// No description provided for @vitalsDeathFailures.
  ///
  /// In en, this message translates to:
  /// **'Failures'**
  String get vitalsDeathFailures;

  /// No description provided for @vitalsDeathRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get vitalsDeathRoll;

  /// No description provided for @vitalsDeathSaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Death saving throw'**
  String get vitalsDeathSaveLabel;

  /// No description provided for @vitalsDeathNote.
  ///
  /// In en, this message translates to:
  /// **'Note your death saving throw'**
  String get vitalsDeathNote;

  /// No description provided for @vitalsDead.
  ///
  /// In en, this message translates to:
  /// **'Dead'**
  String get vitalsDead;

  /// No description provided for @vitalsDeadNote.
  ///
  /// In en, this message translates to:
  /// **'Healing does not bring them back: only the DM can return them to life.'**
  String get vitalsDeadNote;

  /// No description provided for @vitalsRevive.
  ///
  /// In en, this message translates to:
  /// **'Return to life'**
  String get vitalsRevive;

  /// No description provided for @vitalsRevived.
  ///
  /// In en, this message translates to:
  /// **'{name} is back to life.'**
  String vitalsRevived(String name);

  /// No description provided for @vitalsDeathFailuresToDie.
  ///
  /// In en, this message translates to:
  /// **'You die with {count} failures ({source}).'**
  String vitalsDeathFailuresToDie(int count, String source);

  /// No description provided for @vitalsNoStates.
  ///
  /// In en, this message translates to:
  /// **'No states'**
  String get vitalsNoStates;

  /// No description provided for @vitalsState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get vitalsState;

  /// No description provided for @vitalsConditionAdded.
  ///
  /// In en, this message translates to:
  /// **'{title} added'**
  String vitalsConditionAdded(String title);

  /// No description provided for @vitalsExhaustionTitle.
  ///
  /// In en, this message translates to:
  /// **'Exhaustion level'**
  String get vitalsExhaustionTitle;

  /// No description provided for @vitalsExhaustionCurrent.
  ///
  /// In en, this message translates to:
  /// **'Level {level} (current)'**
  String vitalsExhaustionCurrent(int level);

  /// No description provided for @vitalsExhaustionOption.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String vitalsExhaustionOption(int level);

  /// No description provided for @vitalsExhaustionSet.
  ///
  /// In en, this message translates to:
  /// **'{title}: level {level}'**
  String vitalsExhaustionSet(String title, int level);

  /// No description provided for @vitalsConditionRemoved.
  ///
  /// In en, this message translates to:
  /// **'{title} removed'**
  String vitalsConditionRemoved(String title);

  /// No description provided for @vitalsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vitalsRemove;

  /// No description provided for @vitalsConcentrationLost.
  ///
  /// In en, this message translates to:
  /// **'Concentration lost'**
  String get vitalsConcentrationLost;

  /// No description provided for @vitalsCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get vitalsCondition;

  /// No description provided for @vitalsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get vitalsAdd;

  /// No description provided for @vitalsAddCondition.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get vitalsAddCondition;

  /// No description provided for @conditionPickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The list of conditions could not be loaded.'**
  String get conditionPickerLoadFailed;

  /// No description provided for @conditionPickerRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get conditionPickerRetry;

  /// No description provided for @conditionPickerNone.
  ///
  /// In en, this message translates to:
  /// **'There are no more conditions available.'**
  String get conditionPickerNone;

  /// No description provided for @conditionPickerDescription.
  ///
  /// In en, this message translates to:
  /// **'View description'**
  String get conditionPickerDescription;

  /// No description provided for @conditionPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add condition'**
  String get conditionPickerTitle;

  /// No description provided for @conditionPickerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get conditionPickerCancel;

  /// No description provided for @skillRollsNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get skillRollsNormal;

  /// No description provided for @skillRollsAdvantage.
  ///
  /// In en, this message translates to:
  /// **'With advantage'**
  String get skillRollsAdvantage;

  /// No description provided for @skillRollsDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'With disadvantage'**
  String get skillRollsDisadvantage;

  /// No description provided for @pointBuyRemaining.
  ///
  /// In en, this message translates to:
  /// **'Points left: {remaining} / {budget}'**
  String pointBuyRemaining(int remaining, int budget);

  /// No description provided for @pointBuySubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get pointBuySubtract;

  /// No description provided for @pointBuyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get pointBuyAdd;

  /// No description provided for @pointBuyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pointBuyCancel;

  /// No description provided for @pointBuyApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get pointBuyApply;

  /// No description provided for @restRollsTitle.
  ///
  /// In en, this message translates to:
  /// **'Roll your dice'**
  String get restRollsTitle;

  /// No description provided for @restRollsHeading.
  ///
  /// In en, this message translates to:
  /// **'Rest rolls'**
  String get restRollsHeading;

  /// No description provided for @restRollsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roll the dice at the table and type each result, or use the virtual die.'**
  String get restRollsSubtitle;

  /// No description provided for @restRollsNone.
  ///
  /// In en, this message translates to:
  /// **'There are no pending rolls.'**
  String get restRollsNone;

  /// No description provided for @restRollsInstruction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Roll 1 {dice}.} other{Roll {count} {dice}.}}'**
  String restRollsInstruction(int count, String dice);

  /// No description provided for @restRollsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Roll {index} (1 to {sides})'**
  String restRollsFieldLabel(int index, int sides);

  /// No description provided for @restRollsFieldError.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {sides}'**
  String restRollsFieldError(int sides);

  /// No description provided for @restRollsDiceLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: roll {index}'**
  String restRollsDiceLabel(String name, int index);

  /// No description provided for @restRollsSave.
  ///
  /// In en, this message translates to:
  /// **'Save rolls'**
  String get restRollsSave;

  /// No description provided for @retrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'Change improvements and feats'**
  String get retrainingTitle;

  /// No description provided for @retrainingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retrainingRetry;

  /// No description provided for @retrainingEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not chosen any ability score improvement or feat when leveling up yet.'**
  String get retrainingEmpty;

  /// No description provided for @retrainingCurrentFeat.
  ///
  /// In en, this message translates to:
  /// **'Feat: {name}'**
  String retrainingCurrentFeat(String name);

  /// No description provided for @retrainingCurrentFeatAbility.
  ///
  /// In en, this message translates to:
  /// **'Feat: {name} (+1 {ability})'**
  String retrainingCurrentFeatAbility(String name, String ability);

  /// No description provided for @retrainingCurrentAsi.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {ability}'**
  String retrainingCurrentAsi(int amount, String ability);

  /// No description provided for @retrainingLevelHeading.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of {className}'**
  String retrainingLevelHeading(int level, String className);

  /// No description provided for @retrainingCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get retrainingCancel;

  /// No description provided for @retrainingChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get retrainingChange;

  /// No description provided for @retrainingKindAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability score improvement'**
  String get retrainingKindAbility;

  /// No description provided for @retrainingKindFeat.
  ///
  /// In en, this message translates to:
  /// **'Feat'**
  String get retrainingKindFeat;

  /// No description provided for @retrainingSpread.
  ///
  /// In en, this message translates to:
  /// **'Spread {points} points ({left} left).'**
  String retrainingSpread(int points, int left);

  /// No description provided for @retrainingFeatRaises.
  ///
  /// In en, this message translates to:
  /// **'{name} raises +{amount} to:'**
  String retrainingFeatRaises(String name, int amount);

  /// No description provided for @retrainingSave.
  ///
  /// In en, this message translates to:
  /// **'Save change'**
  String get retrainingSave;

  /// No description provided for @retrainingRemovePoint.
  ///
  /// In en, this message translates to:
  /// **'Remove a point'**
  String get retrainingRemovePoint;

  /// No description provided for @retrainingAddPoint.
  ///
  /// In en, this message translates to:
  /// **'Add a point'**
  String get retrainingAddPoint;

  /// No description provided for @retrainingSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the DM for approval'**
  String get retrainingSentToDm;

  /// No description provided for @retrainingSaved.
  ///
  /// In en, this message translates to:
  /// **'Change saved.'**
  String get retrainingSaved;

  /// No description provided for @invalidChoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace what you no longer meet'**
  String get invalidChoicesTitle;

  /// No description provided for @invalidChoicesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get invalidChoicesRetry;

  /// No description provided for @invalidChoicesIntro.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, packAll{The DM has disabled the content pack of the following. Choose another option for each one.} packSome{You no longer meet the requirements of the following or it belongs to a pack disabled in the campaign. Choose another option for each one.} content{A new version of a content pack removed or changed some of the following. Choose another option for each one.} linked{A choice that others depend on changed. Choose again the ones that no longer fit under the new answer.} other{Your ability scores have changed and you no longer meet the requirements of the following. Choose another option for each one.}}'**
  String invalidChoicesIntro(String kind);

  /// No description provided for @invalidChoicesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get invalidChoicesConfirm;

  /// No description provided for @invalidChoicesNoValid.
  ///
  /// In en, this message translates to:
  /// **'There is no valid option: it will be removed without a replacement.'**
  String get invalidChoicesNoValid;

  /// No description provided for @invalidChoicesFeatRaises.
  ///
  /// In en, this message translates to:
  /// **'{name} raises +{amount} to:'**
  String invalidChoicesFeatRaises(String name, int amount);

  /// No description provided for @proficienciesArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get proficienciesArmor;

  /// No description provided for @proficienciesWeapons.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get proficienciesWeapons;

  /// No description provided for @proficienciesTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get proficienciesTools;

  /// No description provided for @proficienciesLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get proficienciesLanguages;

  /// No description provided for @proficienciesSourceManual.
  ///
  /// In en, this message translates to:
  /// **'added by hand'**
  String get proficienciesSourceManual;

  /// No description provided for @proficienciesExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get proficienciesExpertise;

  /// No description provided for @proficienciesProficient.
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get proficienciesProficient;

  /// No description provided for @proficienciesOrigin.
  ///
  /// In en, this message translates to:
  /// **'Source: {origin}'**
  String proficienciesOrigin(String origin);

  /// No description provided for @proficienciesInInventory.
  ///
  /// In en, this message translates to:
  /// **'In the inventory'**
  String get proficienciesInInventory;

  /// No description provided for @proficienciesNotCarried.
  ///
  /// In en, this message translates to:
  /// **'You do not have it'**
  String get proficienciesNotCarried;

  /// No description provided for @proficienciesViewDescription.
  ///
  /// In en, this message translates to:
  /// **'View description'**
  String get proficienciesViewDescription;

  /// No description provided for @proficienciesKindTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get proficienciesKindTool;

  /// No description provided for @proficienciesKindLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get proficienciesKindLanguage;

  /// No description provided for @spellPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add spells'**
  String get spellPickerTitle;

  /// No description provided for @spellPickerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get spellPickerDone;

  /// No description provided for @spellPickerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add ({count})'**
  String spellPickerAdd(int count);

  /// No description provided for @spellPickerAddLimited.
  ///
  /// In en, this message translates to:
  /// **'Add ({count}/{limit})'**
  String spellPickerAddLimited(int count, int limit);

  /// No description provided for @spellPickerLimit.
  ///
  /// In en, this message translates to:
  /// **'At most {limit} more.'**
  String spellPickerLimit(int limit);

  /// No description provided for @spellPickerClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get spellPickerClass;

  /// No description provided for @spellPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search spell'**
  String get spellPickerSearch;

  /// No description provided for @spellPickerLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get spellPickerLevel;

  /// No description provided for @spellPickerAllLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get spellPickerAllLevels;

  /// No description provided for @spellPickerRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get spellPickerRetry;

  /// No description provided for @spellPickerNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No spell matches the search.'**
  String get spellPickerNoMatch;

  /// No description provided for @spellPickerConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get spellPickerConcentration;

  /// No description provided for @prepareSpellsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare your spells'**
  String get prepareSpellsTitle;

  /// No description provided for @prepareSpellsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get prepareSpellsRetry;

  /// No description provided for @prepareSpellsNone.
  ///
  /// In en, this message translates to:
  /// **'This character does not prepare spells.'**
  String get prepareSpellsNone;

  /// No description provided for @prepareSpellsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep yesterday\'s'**
  String get prepareSpellsKeep;

  /// No description provided for @prepareSpellsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get prepareSpellsConfirm;

  /// No description provided for @prepareSpellsCounter.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String prepareSpellsCounter(int count, int max);

  /// No description provided for @prepareSpellsAlways.
  ///
  /// In en, this message translates to:
  /// **'Always prepared'**
  String get prepareSpellsAlways;

  /// No description provided for @prepareSpellsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search spell'**
  String get prepareSpellsSearch;

  /// No description provided for @prepareSpellsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No spell matches.'**
  String get prepareSpellsNoMatch;

  /// No description provided for @prepareSpellsConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get prepareSpellsConcentration;

  /// No description provided for @prepareSpellsRitual.
  ///
  /// In en, this message translates to:
  /// **'Ritual'**
  String get prepareSpellsRitual;

  /// No description provided for @originChoicesSourceSubrace.
  ///
  /// In en, this message translates to:
  /// **'Subrace'**
  String get originChoicesSourceSubrace;

  /// No description provided for @originChoicesSourceBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get originChoicesSourceBackground;

  /// No description provided for @originChoicesSourceCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get originChoicesSourceCampaign;

  /// No description provided for @originChoicesSourceClass.
  ///
  /// In en, this message translates to:
  /// **'Class · level 1'**
  String get originChoicesSourceClass;

  /// No description provided for @originChoicesSourceRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get originChoicesSourceRace;

  /// No description provided for @originChoicesLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language {number}'**
  String originChoicesLanguage(int number);

  /// No description provided for @originChoicesTool.
  ///
  /// In en, this message translates to:
  /// **'Tool {number}'**
  String originChoicesTool(int number);

  /// No description provided for @originChoicesValue.
  ///
  /// In en, this message translates to:
  /// **'Value {number}'**
  String originChoicesValue(int number);

  /// No description provided for @originChoicesResistance.
  ///
  /// In en, this message translates to:
  /// **'Damage resistance: {type}.'**
  String originChoicesResistance(String type);

  /// No description provided for @originChoicesOptional.
  ///
  /// In en, this message translates to:
  /// **'{source} · optional'**
  String originChoicesOptional(String source);

  /// No description provided for @originChoicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {choose}'**
  String originChoicesCount(int count, int choose);

  /// No description provided for @originChoicesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get originChoicesSearch;

  /// No description provided for @originChoicesNoOptions.
  ///
  /// In en, this message translates to:
  /// **'There are no options available.'**
  String get originChoicesNoOptions;

  /// No description provided for @originChoicesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No option matches.'**
  String get originChoicesNoMatch;

  /// No description provided for @originChoicesFeatRaises.
  ///
  /// In en, this message translates to:
  /// **'{name} raises +{amount} to:'**
  String originChoicesFeatRaises(String name, int amount);

  /// No description provided for @originChoicesRemovedSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{With {name} you lose proficiency in 1 saving throw:} other{With {name} you lose proficiency in {count} saving throws:}}'**
  String originChoicesRemovedSaves(String name, int count);

  /// No description provided for @originChoicesSkillsFewer.
  ///
  /// In en, this message translates to:
  /// **'{name}: you choose {count} fewer class skill(s)'**
  String originChoicesSkillsFewer(String name, int count);

  /// No description provided for @originChoicesSkillsMore.
  ///
  /// In en, this message translates to:
  /// **'{name}: you choose {count} more class skill(s)'**
  String originChoicesSkillsMore(String name, int count);

  /// No description provided for @itemEnhancementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item enhancements'**
  String get itemEnhancementsTitle;

  /// No description provided for @itemEnhancementsLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{feature}: up to 1 enhancement per item.} other{{feature}: up to {count} enhancements per item.}}'**
  String itemEnhancementsLimit(String feature, int count);

  /// No description provided for @itemEnhancementsEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance item'**
  String get itemEnhancementsEnhance;

  /// No description provided for @itemEnhancementsGrafts.
  ///
  /// In en, this message translates to:
  /// **'Grafts'**
  String get itemEnhancementsGrafts;

  /// No description provided for @itemEnhancementsGraft.
  ///
  /// In en, this message translates to:
  /// **'{state, select, equipped{{name} · {slot} · equipped} other{{name} · {slot}}}'**
  String itemEnhancementsGraft(String name, String slot, String state);

  /// No description provided for @itemEnhancementsGraftRule.
  ///
  /// In en, this message translates to:
  /// **'Only one graft equipped per slot.'**
  String get itemEnhancementsGraftRule;

  /// No description provided for @itemEnhancementsNothing.
  ///
  /// In en, this message translates to:
  /// **'You have no weapons, armor or shields to enhance.'**
  String get itemEnhancementsNothing;

  /// No description provided for @itemEnhancementsWhich.
  ///
  /// In en, this message translates to:
  /// **'Which item do you enhance?'**
  String get itemEnhancementsWhich;

  /// No description provided for @itemEnhancementsSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the DM for approval'**
  String get itemEnhancementsSentToDm;

  /// No description provided for @itemEnhancementsSaved.
  ///
  /// In en, this message translates to:
  /// **'Enhancements of {item} saved.'**
  String itemEnhancementsSaved(String item);

  /// No description provided for @itemEnhancementsAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get itemEnhancementsAttack;

  /// No description provided for @itemEnhancementsDamageLabel.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get itemEnhancementsDamageLabel;

  /// No description provided for @itemEnhancementsArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get itemEnhancementsArmorClass;

  /// No description provided for @itemEnhancementsChange.
  ///
  /// In en, this message translates to:
  /// **'Change enhancements'**
  String get itemEnhancementsChange;

  /// No description provided for @itemEnhancementsDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage {value}'**
  String itemEnhancementsDamage(String value);

  /// No description provided for @itemEnhancementsProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties: {list}'**
  String itemEnhancementsProperties(String list);

  /// No description provided for @itemEnhancementsBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'{label} of {item}'**
  String itemEnhancementsBreakdownTitle(String label, String item);

  /// No description provided for @itemEnhancementsRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires {names}'**
  String itemEnhancementsRequires(String names);

  /// No description provided for @itemEnhancementsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enhancements of {item}'**
  String itemEnhancementsDialogTitle(String item);

  /// No description provided for @itemEnhancementsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String itemEnhancementsCount(int count, int max);

  /// No description provided for @itemEnhancementsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String itemEnhancementsLevel(int level);

  /// No description provided for @itemEnhancementsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get itemEnhancementsCancel;

  /// No description provided for @itemEnhancementsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get itemEnhancementsSave;

  /// No description provided for @sheetOverrideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Value changed manually'**
  String get sheetOverrideTooltip;

  /// No description provided for @sheetExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get sheetExpertise;

  /// No description provided for @sheetProficient.
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get sheetProficient;

  /// No description provided for @sheetNotProficient.
  ///
  /// In en, this message translates to:
  /// **'Not proficient'**
  String get sheetNotProficient;

  /// No description provided for @sheetDcValue.
  ///
  /// In en, this message translates to:
  /// **'DC {dc}'**
  String sheetDcValue(int dc);

  /// No description provided for @sheetAbilityCheck.
  ///
  /// In en, this message translates to:
  /// **'{ability} check'**
  String sheetAbilityCheck(String ability);

  /// No description provided for @sheetSaveRoll.
  ///
  /// In en, this message translates to:
  /// **'{ability} saving throw'**
  String sheetSaveRoll(String ability);

  /// No description provided for @sheetSummaryAbilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get sheetSummaryAbilities;

  /// No description provided for @sheetSummaryCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get sheetSummaryCombat;

  /// No description provided for @sheetSummaryArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get sheetSummaryArmorClass;

  /// No description provided for @sheetSummaryInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get sheetSummaryInitiative;

  /// No description provided for @sheetSummarySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get sheetSummarySpeed;

  /// No description provided for @sheetSummaryMaxHp.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get sheetSummaryMaxHp;

  /// No description provided for @sheetSummaryPassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive Perception'**
  String get sheetSummaryPassivePerception;

  /// No description provided for @sheetSummaryProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency'**
  String get sheetSummaryProficiency;

  /// No description provided for @sheetSummaryCurrentHp.
  ///
  /// In en, this message translates to:
  /// **'Current HP'**
  String get sheetSummaryCurrentHp;

  /// No description provided for @sheetSummaryTempHp.
  ///
  /// In en, this message translates to:
  /// **'Temporary HP'**
  String get sheetSummaryTempHp;

  /// No description provided for @sheetSummaryInspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get sheetSummaryInspiration;

  /// No description provided for @sheetSummaryYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get sheetSummaryYes;

  /// No description provided for @sheetSummaryNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get sheetSummaryNo;

  /// No description provided for @sheetSummaryHeightWeight.
  ///
  /// In en, this message translates to:
  /// **'Height and weight'**
  String get sheetSummaryHeightWeight;

  /// No description provided for @sheetSummarySize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sheetSummarySize;

  /// No description provided for @sheetSummaryClassDc.
  ///
  /// In en, this message translates to:
  /// **'Class DC'**
  String get sheetSummaryClassDc;

  /// No description provided for @sheetSummaryCompanion.
  ///
  /// In en, this message translates to:
  /// **'Animal companion'**
  String get sheetSummaryCompanion;

  /// No description provided for @sheetSummarySaves.
  ///
  /// In en, this message translates to:
  /// **'Saving throws'**
  String get sheetSummarySaves;

  /// No description provided for @sheetSummaryItemEffects.
  ///
  /// In en, this message translates to:
  /// **'Item effects'**
  String get sheetSummaryItemEffects;

  /// No description provided for @sheetDefensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Defenses'**
  String get sheetDefensesTitle;

  /// No description provided for @sheetDefensesResistances.
  ///
  /// In en, this message translates to:
  /// **'Resistances'**
  String get sheetDefensesResistances;

  /// No description provided for @sheetDefensesImmunities.
  ///
  /// In en, this message translates to:
  /// **'Immunities'**
  String get sheetDefensesImmunities;

  /// No description provided for @sheetDefensesConditions.
  ///
  /// In en, this message translates to:
  /// **'Condition immunities'**
  String get sheetDefensesConditions;

  /// No description provided for @sheetDefensesLostSaves.
  ///
  /// In en, this message translates to:
  /// **'No saving throw proficiency'**
  String get sheetDefensesLostSaves;

  /// No description provided for @sheetDefensesLostSkills.
  ///
  /// In en, this message translates to:
  /// **'No skill proficiency'**
  String get sheetDefensesLostSkills;

  /// No description provided for @sheetInvalidNoticePack.
  ///
  /// In en, this message translates to:
  /// **'There are choices from a disabled pack'**
  String get sheetInvalidNoticePack;

  /// No description provided for @sheetInvalidNoticeRequirements.
  ///
  /// In en, this message translates to:
  /// **'There are choices that no longer meet their requirements'**
  String get sheetInvalidNoticeRequirements;

  /// No description provided for @sheetInvalidNoticeContent.
  ///
  /// In en, this message translates to:
  /// **'There are choices whose content was removed or changed in a pack update'**
  String get sheetInvalidNoticeContent;

  /// No description provided for @sheetInvalidNoticeReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get sheetInvalidNoticeReplace;

  /// No description provided for @sheetBreathTitle.
  ///
  /// In en, this message translates to:
  /// **'Breath weapon'**
  String get sheetBreathTitle;

  /// No description provided for @sheetBreathDamage.
  ///
  /// In en, this message translates to:
  /// **'{dice} {type} damage'**
  String sheetBreathDamage(String dice, String type);

  /// No description provided for @sheetBreathSave.
  ///
  /// In en, this message translates to:
  /// **'{ability} saving throw'**
  String sheetBreathSave(String ability);

  /// No description provided for @sheetBreathDcTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} DC'**
  String sheetBreathDcTitle(String name);

  /// No description provided for @sheetSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get sheetSkillsTitle;

  /// No description provided for @sheetSkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to roll; long-press for advantage or disadvantage.'**
  String get sheetSkillsHint;

  /// No description provided for @sheetSkillsPassives.
  ///
  /// In en, this message translates to:
  /// **'Passives'**
  String get sheetSkillsPassives;

  /// No description provided for @sheetSkillsPerception.
  ///
  /// In en, this message translates to:
  /// **'Perception'**
  String get sheetSkillsPerception;

  /// No description provided for @sheetSkillsInvestigation.
  ///
  /// In en, this message translates to:
  /// **'Investigation'**
  String get sheetSkillsInvestigation;

  /// No description provided for @sheetSkillsInsight.
  ///
  /// In en, this message translates to:
  /// **'Insight'**
  String get sheetSkillsInsight;

  /// No description provided for @sheetSkillsPassiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Passive {skill}'**
  String sheetSkillsPassiveTitle(String skill);

  /// No description provided for @sheetTraitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a race and a class in the editor to see their traits.'**
  String get sheetTraitsEmpty;

  /// No description provided for @sheetTraitsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sheetTraitsRetry;

  /// No description provided for @sheetTraitsRacial.
  ///
  /// In en, this message translates to:
  /// **'Racial traits'**
  String get sheetTraitsRacial;

  /// No description provided for @sheetTraitsRacialNone.
  ///
  /// In en, this message translates to:
  /// **'No racial traits.'**
  String get sheetTraitsRacialNone;

  /// No description provided for @sheetFeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Feats'**
  String get sheetFeatsTitle;

  /// No description provided for @sheetFeatsNone.
  ///
  /// In en, this message translates to:
  /// **'No feats.'**
  String get sheetFeatsNone;

  /// No description provided for @sheetFeatsOrigin.
  ///
  /// In en, this message translates to:
  /// **'Race or background'**
  String get sheetFeatsOrigin;

  /// No description provided for @sheetFeatsClassLevel.
  ///
  /// In en, this message translates to:
  /// **'{className} · level {level}'**
  String sheetFeatsClassLevel(String className, int level);

  /// No description provided for @sheetFeatsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetFeatsLevel(int level);

  /// No description provided for @sheetFeatsAbility.
  ///
  /// In en, this message translates to:
  /// **'+1 {ability}'**
  String sheetFeatsAbility(String ability);

  /// No description provided for @sheetFeatsRequirement.
  ///
  /// In en, this message translates to:
  /// **'Requirement: {text}'**
  String sheetFeatsRequirement(String text);

  /// No description provided for @sheetFeatsMissing.
  ///
  /// In en, this message translates to:
  /// **'This feat is no longer in the catalog.'**
  String get sheetFeatsMissing;

  /// No description provided for @sheetFeaturesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 not available yet} other{{count} not available yet}}'**
  String sheetFeaturesUnavailable(int count);

  /// No description provided for @sheetFeaturesClassTitle.
  ///
  /// In en, this message translates to:
  /// **'{className} features (level {level})'**
  String sheetFeaturesClassTitle(String className, int level);

  /// No description provided for @sheetFeaturesNone.
  ///
  /// In en, this message translates to:
  /// **'No features available.'**
  String get sheetFeaturesNone;

  /// No description provided for @sheetFeaturesLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetFeaturesLevel(int level);

  /// No description provided for @sheetFeaturesSubclassLevel.
  ///
  /// In en, this message translates to:
  /// **'{subclass} · level {level}'**
  String sheetFeaturesSubclassLevel(String subclass, int level);

  /// No description provided for @sheetSpellsSpell.
  ///
  /// In en, this message translates to:
  /// **'Spell'**
  String get sheetSpellsSpell;

  /// No description provided for @sheetSpellsUses.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{{left} of 1 use per long rest} other{{left} of {max} uses per long rest}}'**
  String sheetSpellsUses(int left, int max);

  /// No description provided for @sheetSpellsConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get sheetSpellsConcentration;

  /// No description provided for @sheetSpellsSlots.
  ///
  /// In en, this message translates to:
  /// **'Spell slots'**
  String get sheetSpellsSlots;

  /// No description provided for @sheetSpellsPact.
  ///
  /// In en, this message translates to:
  /// **'Pact magic'**
  String get sheetSpellsPact;

  /// No description provided for @sheetSpellsSlotLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetSpellsSlotLevel(int level);

  /// No description provided for @sheetSpellsSlotUsed.
  ///
  /// In en, this message translates to:
  /// **'Used {used} / {max}'**
  String sheetSpellsSlotUsed(int used, int max);

  /// No description provided for @sheetSpellsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get sheetSpellsTitle;

  /// No description provided for @sheetSpellsNone.
  ///
  /// In en, this message translates to:
  /// **'This character has no spells.'**
  String get sheetSpellsNone;

  /// No description provided for @sheetSpellsRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get sheetSpellsRace;

  /// No description provided for @sheetSpellsAlwaysPrepared.
  ///
  /// In en, this message translates to:
  /// **'Always prepared'**
  String get sheetSpellsAlwaysPrepared;

  /// No description provided for @sheetSpellsPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get sheetSpellsPrepared;

  /// No description provided for @sheetSpellsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sheetSpellsOther;

  /// No description provided for @sheetSpellcastingDc.
  ///
  /// In en, this message translates to:
  /// **'DC'**
  String get sheetSpellcastingDc;

  /// No description provided for @sheetSpellcastingAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get sheetSpellcastingAttack;

  /// No description provided for @sheetSpellcastingCantripDc.
  ///
  /// In en, this message translates to:
  /// **'Cantrip DC'**
  String get sheetSpellcastingCantripDc;

  /// No description provided for @sheetSpellcastingCantripAttack.
  ///
  /// In en, this message translates to:
  /// **'Cantrip attack'**
  String get sheetSpellcastingCantripAttack;

  /// No description provided for @sheetSpellcastingDcTitle.
  ///
  /// In en, this message translates to:
  /// **'Spell DC ({className})'**
  String sheetSpellcastingDcTitle(String className);

  /// No description provided for @sheetSpellcastingAttackTitle.
  ///
  /// In en, this message translates to:
  /// **'Spell attack ({className})'**
  String sheetSpellcastingAttackTitle(String className);

  /// No description provided for @sheetSpellcastingCantripDcTitle.
  ///
  /// In en, this message translates to:
  /// **'Cantrip DC ({className})'**
  String sheetSpellcastingCantripDcTitle(String className);

  /// No description provided for @sheetSpellcastingCantripAttackTitle.
  ///
  /// In en, this message translates to:
  /// **'Cantrip attack ({className})'**
  String sheetSpellcastingCantripAttackTitle(String className);

  /// No description provided for @sheetSpellcastingCrit.
  ///
  /// In en, this message translates to:
  /// **'Critical on {range}-20'**
  String sheetSpellcastingCrit(int range);

  /// No description provided for @sheetSpellcastingSaveAutoFail.
  ///
  /// In en, this message translates to:
  /// **'Saves fail on 1-{value}'**
  String sheetSpellcastingSaveAutoFail(int value);

  /// No description provided for @sheetSpellcastingPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared max. {count}'**
  String sheetSpellcastingPrepared(int count);

  /// No description provided for @sheetSpellcastingKnown.
  ///
  /// In en, this message translates to:
  /// **'Known max. {count}'**
  String sheetSpellcastingKnown(int count);

  /// No description provided for @sheetSpellcastingCantrips.
  ///
  /// In en, this message translates to:
  /// **'Cantrips max. {count}'**
  String sheetSpellcastingCantrips(int count);

  /// No description provided for @sheetEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit sheet'**
  String get sheetEditorTitle;

  /// No description provided for @sheetEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sheetEditorSave;

  /// No description provided for @sheetEditorApprovalNotice.
  ///
  /// In en, this message translates to:
  /// **'Changes to an active character are sent to the DM for approval.'**
  String get sheetEditorApprovalNotice;

  /// No description provided for @sheetEditorIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get sheetEditorIdentity;

  /// No description provided for @sheetEditorName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sheetEditorName;

  /// No description provided for @sheetEditorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get sheetEditorNameRequired;

  /// No description provided for @sheetEditorHitPoints.
  ///
  /// In en, this message translates to:
  /// **'Hit points'**
  String get sheetEditorHitPoints;

  /// No description provided for @sheetEditorMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get sheetEditorMoney;

  /// No description provided for @sheetEditorMoneyLabel.
  ///
  /// In en, this message translates to:
  /// **'Money ({coin})'**
  String sheetEditorMoneyLabel(String coin);

  /// No description provided for @sheetEditorMoneyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get sheetEditorMoneyInvalid;

  /// No description provided for @sheetEditorNotesSection.
  ///
  /// In en, this message translates to:
  /// **'Notes and story'**
  String get sheetEditorNotesSection;

  /// No description provided for @sheetEditorNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sheetEditorNotes;

  /// No description provided for @sheetEditorBackstory.
  ///
  /// In en, this message translates to:
  /// **'Character backstory'**
  String get sheetEditorBackstory;

  /// No description provided for @sheetEditorPersonality.
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get sheetEditorPersonality;

  /// No description provided for @sheetEditorTraits.
  ///
  /// In en, this message translates to:
  /// **'Personality traits'**
  String get sheetEditorTraits;

  /// No description provided for @sheetEditorIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get sheetEditorIdeal;

  /// No description provided for @sheetEditorBond.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get sheetEditorBond;

  /// No description provided for @sheetEditorFlaw.
  ///
  /// In en, this message translates to:
  /// **'Flaw'**
  String get sheetEditorFlaw;

  /// No description provided for @sheetEditorBackgroundDetail.
  ///
  /// In en, this message translates to:
  /// **'Background detail'**
  String get sheetEditorBackgroundDetail;

  /// No description provided for @sheetEditorMaxChars.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters'**
  String sheetEditorMaxChars(int max);

  /// No description provided for @sheetEditorRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get sheetEditorRace;

  /// No description provided for @sheetEditorSubrace.
  ///
  /// In en, this message translates to:
  /// **'Subrace'**
  String get sheetEditorSubrace;

  /// No description provided for @sheetEditorRacialBonuses.
  ///
  /// In en, this message translates to:
  /// **'Apply racial bonuses'**
  String get sheetEditorRacialBonuses;

  /// No description provided for @sheetEditorBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get sheetEditorBackground;

  /// No description provided for @sheetEditorAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get sheetEditorAlignment;

  /// No description provided for @sheetEditorLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get sheetEditorLoading;

  /// No description provided for @sheetEditorUnchosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get sheetEditorUnchosen;

  /// No description provided for @sheetEditorBaseScores.
  ///
  /// In en, this message translates to:
  /// **'Base scores'**
  String get sheetEditorBaseScores;

  /// No description provided for @sheetEditorScoreRange.
  ///
  /// In en, this message translates to:
  /// **'1 to 30'**
  String get sheetEditorScoreRange;

  /// No description provided for @sheetEditorClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get sheetEditorClasses;

  /// No description provided for @sheetEditorAddClass.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get sheetEditorAddClass;

  /// No description provided for @sheetEditorTotalLevel.
  ///
  /// In en, this message translates to:
  /// **'Total level: {level}'**
  String sheetEditorTotalLevel(int level);

  /// No description provided for @sheetEditorLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Raising the level from here does not ask for the features, feats, spells or hit points of the new level. For that, use \"Level up\" on the sheet.'**
  String get sheetEditorLevelHint;

  /// No description provided for @sheetEditorClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get sheetEditorClass;

  /// No description provided for @sheetEditorLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get sheetEditorLevel;

  /// No description provided for @sheetEditorRemoveClass.
  ///
  /// In en, this message translates to:
  /// **'Remove class'**
  String get sheetEditorRemoveClass;

  /// No description provided for @sheetEditorSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get sheetEditorSubclass;

  /// No description provided for @sheetEditorNoSubclass.
  ///
  /// In en, this message translates to:
  /// **'No subclass'**
  String get sheetEditorNoSubclass;

  /// No description provided for @sheetEditorImprovements.
  ///
  /// In en, this message translates to:
  /// **'Improvements and feats'**
  String get sheetEditorImprovements;

  /// No description provided for @sheetEditorImprovementFeat.
  ///
  /// In en, this message translates to:
  /// **'{name} (+1 {ability})'**
  String sheetEditorImprovementFeat(String name, String ability);

  /// No description provided for @sheetEditorImprovementAsi.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {ability}'**
  String sheetEditorImprovementAsi(int amount, String ability);

  /// No description provided for @sheetEditorImprovementClass.
  ///
  /// In en, this message translates to:
  /// **'{className} {level}'**
  String sheetEditorImprovementClass(String className, int level);

  /// No description provided for @sheetEditorImprovementLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String sheetEditorImprovementLevel(int level);

  /// No description provided for @sheetEditorImprovementLine.
  ///
  /// In en, this message translates to:
  /// **'{where}: {summary}'**
  String sheetEditorImprovementLine(String where, String summary);

  /// No description provided for @sheetEditorRetrain.
  ///
  /// In en, this message translates to:
  /// **'Change improvements and feats'**
  String get sheetEditorRetrain;

  /// No description provided for @sheetEditorProficiencies.
  ///
  /// In en, this message translates to:
  /// **'Proficiencies'**
  String get sheetEditorProficiencies;

  /// No description provided for @sheetEditorSaves.
  ///
  /// In en, this message translates to:
  /// **'Saving throws'**
  String get sheetEditorSaves;

  /// No description provided for @sheetEditorSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get sheetEditorSkills;

  /// No description provided for @sheetEditorExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise'**
  String get sheetEditorExpertise;

  /// No description provided for @sheetEditorSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get sheetEditorSpells;

  /// No description provided for @sheetEditorNoSpells.
  ///
  /// In en, this message translates to:
  /// **'No spells.'**
  String get sheetEditorNoSpells;

  /// No description provided for @sheetEditorAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get sheetEditorAlways;

  /// No description provided for @sheetEditorPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get sheetEditorPrepared;

  /// No description provided for @sheetEditorNotPrepared.
  ///
  /// In en, this message translates to:
  /// **'Not prepared'**
  String get sheetEditorNotPrepared;

  /// No description provided for @sheetEditorRemoveSpell.
  ///
  /// In en, this message translates to:
  /// **'Remove spell'**
  String get sheetEditorRemoveSpell;

  /// No description provided for @sheetEditorFindSpells.
  ///
  /// In en, this message translates to:
  /// **'Find spells'**
  String get sheetEditorFindSpells;

  /// No description provided for @sheetEditorAddCasterFirst.
  ///
  /// In en, this message translates to:
  /// **'First add a class that casts spells.'**
  String get sheetEditorAddCasterFirst;

  /// No description provided for @sheetEditorHpMaxAdd.
  ///
  /// In en, this message translates to:
  /// **'Set the maximum hit points'**
  String get sheetEditorHpMaxAdd;

  /// No description provided for @sheetEditorHpMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum hit points'**
  String get sheetEditorHpMax;

  /// No description provided for @sheetEditorHpNow.
  ///
  /// In en, this message translates to:
  /// **'Now: {hp}'**
  String sheetEditorHpNow(int hp);

  /// No description provided for @sheetEditorHpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0'**
  String get sheetEditorHpInvalid;

  /// No description provided for @sheetEditorOverrides.
  ///
  /// In en, this message translates to:
  /// **'Modified values'**
  String get sheetEditorOverrides;

  /// No description provided for @sheetEditorOverridesHint.
  ///
  /// In en, this message translates to:
  /// **'They replace the sheet\'s calculated value. The note explains why.'**
  String get sheetEditorOverridesHint;

  /// No description provided for @sheetEditorOverrideField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get sheetEditorOverrideField;

  /// No description provided for @sheetEditorOverrideRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove modified value'**
  String get sheetEditorOverrideRemove;

  /// No description provided for @sheetEditorOverrideValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get sheetEditorOverrideValue;

  /// No description provided for @sheetEditorOverrideAbilityHint.
  ///
  /// In en, this message translates to:
  /// **'1 Strength · 2 Dexterity · 3 Constitution · 4 Intelligence · 5 Wisdom · 6 Charisma'**
  String get sheetEditorOverrideAbilityHint;

  /// No description provided for @sheetEditorOverrideInt.
  ///
  /// In en, this message translates to:
  /// **'Whole number'**
  String get sheetEditorOverrideInt;

  /// No description provided for @sheetEditorOverrideNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get sheetEditorOverrideNote;

  /// No description provided for @sheetEditorOverrideAdd.
  ///
  /// In en, this message translates to:
  /// **'Add modified value'**
  String get sheetEditorOverrideAdd;

  /// No description provided for @sheetEditorErrorClassMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a class in every row or remove the empty row.'**
  String get sheetEditorErrorClassMissing;

  /// No description provided for @sheetEditorErrorClassRepeated.
  ///
  /// In en, this message translates to:
  /// **'Do not repeat the same class.'**
  String get sheetEditorErrorClassRepeated;

  /// No description provided for @sheetEditorErrorLevel.
  ///
  /// In en, this message translates to:
  /// **'The total level cannot exceed 20.'**
  String get sheetEditorErrorLevel;

  /// No description provided for @sheetEditorErrorOverrideRepeated.
  ///
  /// In en, this message translates to:
  /// **'Do not repeat the same modified value.'**
  String get sheetEditorErrorOverrideRepeated;

  /// No description provided for @sheetEditorErrorManualHp.
  ///
  /// In en, this message translates to:
  /// **'The manual hit point mode requires a modified value of \"Maximum hit points\".'**
  String get sheetEditorErrorManualHp;

  /// No description provided for @sheetEditorNoChanges.
  ///
  /// In en, this message translates to:
  /// **'There are no changes to save.'**
  String get sheetEditorNoChanges;

  /// No description provided for @sheetEditorSaved.
  ///
  /// In en, this message translates to:
  /// **'Sheet saved.'**
  String get sheetEditorSaved;

  /// No description provided for @sheetEditorSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the DM for approval'**
  String get sheetEditorSentToDm;

  /// No description provided for @dnd5eTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get dnd5eTabSummary;

  /// No description provided for @dnd5eTabSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get dnd5eTabSkills;

  /// No description provided for @dnd5eTabTraits.
  ///
  /// In en, this message translates to:
  /// **'Traits'**
  String get dnd5eTabTraits;

  /// No description provided for @dnd5eTabSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get dnd5eTabSpells;

  /// No description provided for @dnd5eCompendiumTabSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get dnd5eCompendiumTabSpells;

  /// No description provided for @dnd5eCompendiumTabItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get dnd5eCompendiumTabItems;

  /// No description provided for @dnd5eCompendiumTabClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get dnd5eCompendiumTabClasses;

  /// No description provided for @dnd5eCompendiumTabRaces.
  ///
  /// In en, this message translates to:
  /// **'Races'**
  String get dnd5eCompendiumTabRaces;

  /// No description provided for @dnd5eCompendiumTabBeasts.
  ///
  /// In en, this message translates to:
  /// **'Creatures'**
  String get dnd5eCompendiumTabBeasts;

  /// No description provided for @dnd5eCompendiumTabConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get dnd5eCompendiumTabConditions;

  /// No description provided for @dnd5eCompendiumTabRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get dnd5eCompendiumTabRules;

  /// No description provided for @dnd5eCompendiumTabTables.
  ///
  /// In en, this message translates to:
  /// **'Tables'**
  String get dnd5eCompendiumTabTables;

  /// No description provided for @dnd5eAttributionText.
  ///
  /// In en, this message translates to:
  /// **'Content from the System Reference Document 5.1, under the Creative Commons Attribution 4.0 International license (CC-BY 4.0).'**
  String get dnd5eAttributionText;

  /// No description provided for @dnd5eAttributionLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'CC-BY 4.0 license'**
  String get dnd5eAttributionLicenseTitle;

  /// No description provided for @dnd5eLevelUpAction.
  ///
  /// In en, this message translates to:
  /// **'Level up to {level}'**
  String dnd5eLevelUpAction(int level);

  /// No description provided for @dnd5eTableIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Combat and map'**
  String get dnd5eTableIdleTitle;

  /// No description provided for @dnd5eNoticeRest.
  ///
  /// In en, this message translates to:
  /// **'The DM has declared a rest'**
  String get dnd5eNoticeRest;

  /// No description provided for @dnd5eItemFilterSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get dnd5eItemFilterSimple;

  /// No description provided for @dnd5eItemFilterMartial.
  ///
  /// In en, this message translates to:
  /// **'Martial'**
  String get dnd5eItemFilterMartial;

  /// No description provided for @dnd5eItemFilterLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get dnd5eItemFilterLight;

  /// No description provided for @dnd5eItemFilterMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get dnd5eItemFilterMedium;

  /// No description provided for @dnd5eItemFilterHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get dnd5eItemFilterHeavy;

  /// No description provided for @dnd5eItemFilterStandardGear.
  ///
  /// In en, this message translates to:
  /// **'Standard gear'**
  String get dnd5eItemFilterStandardGear;

  /// No description provided for @dnd5eItemFilterPacks.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get dnd5eItemFilterPacks;

  /// No description provided for @dnd5eItemFilterKits.
  ///
  /// In en, this message translates to:
  /// **'Kits'**
  String get dnd5eItemFilterKits;

  /// No description provided for @dnd5eItemFilterArcaneFoci.
  ///
  /// In en, this message translates to:
  /// **'Arcane foci'**
  String get dnd5eItemFilterArcaneFoci;

  /// No description provided for @dnd5eItemFilterDruidicFoci.
  ///
  /// In en, this message translates to:
  /// **'Druidic foci'**
  String get dnd5eItemFilterDruidicFoci;

  /// No description provided for @dnd5eItemFilterHolySymbols.
  ///
  /// In en, this message translates to:
  /// **'Holy symbols'**
  String get dnd5eItemFilterHolySymbols;

  /// No description provided for @dnd5eItemFilterArtisan.
  ///
  /// In en, this message translates to:
  /// **'Artisan tools'**
  String get dnd5eItemFilterArtisan;

  /// No description provided for @dnd5eItemFilterInstruments.
  ///
  /// In en, this message translates to:
  /// **'Instruments'**
  String get dnd5eItemFilterInstruments;

  /// No description provided for @dnd5eItemFilterGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get dnd5eItemFilterGames;

  /// No description provided for @dnd5eItemFilterOtherTools.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dnd5eItemFilterOtherTools;

  /// No description provided for @dnd5eItemFilterMounts.
  ///
  /// In en, this message translates to:
  /// **'Mounts and animals'**
  String get dnd5eItemFilterMounts;

  /// No description provided for @dnd5eItemFilterTack.
  ///
  /// In en, this message translates to:
  /// **'Tack and vehicles'**
  String get dnd5eItemFilterTack;

  /// No description provided for @dnd5eItemFilterWaterborne.
  ///
  /// In en, this message translates to:
  /// **'Waterborne vehicles'**
  String get dnd5eItemFilterWaterborne;

  /// No description provided for @dnd5eItemFilterPotions.
  ///
  /// In en, this message translates to:
  /// **'Potions'**
  String get dnd5eItemFilterPotions;

  /// No description provided for @dnd5eItemFilterScrolls.
  ///
  /// In en, this message translates to:
  /// **'Scrolls'**
  String get dnd5eItemFilterScrolls;

  /// No description provided for @dnd5eItemFilterRings.
  ///
  /// In en, this message translates to:
  /// **'Rings'**
  String get dnd5eItemFilterRings;

  /// No description provided for @dnd5eItemFilterWands.
  ///
  /// In en, this message translates to:
  /// **'Wands'**
  String get dnd5eItemFilterWands;

  /// No description provided for @dnd5eItemFilterStaves.
  ///
  /// In en, this message translates to:
  /// **'Staves'**
  String get dnd5eItemFilterStaves;

  /// No description provided for @dnd5eItemFilterRods.
  ///
  /// In en, this message translates to:
  /// **'Rods'**
  String get dnd5eItemFilterRods;

  /// No description provided for @dnd5eItemFilterWondrous.
  ///
  /// In en, this message translates to:
  /// **'Wondrous items'**
  String get dnd5eItemFilterWondrous;

  /// No description provided for @actionTypeAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get actionTypeAction;

  /// No description provided for @actionTypeBonusAction.
  ///
  /// In en, this message translates to:
  /// **'Bonus action'**
  String get actionTypeBonusAction;

  /// No description provided for @actionTypeReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get actionTypeReaction;

  /// No description provided for @actionTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get actionTypeOther;

  /// No description provided for @actionTypeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Action type: {name}'**
  String actionTypeSemantics(String name);

  /// No description provided for @actionTypeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} minute} other{{count} minutes}}'**
  String actionTypeMinutes(int count);

  /// No description provided for @actionTypeHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} hour} other{{count} hours}}'**
  String actionTypeHours(int count);

  /// No description provided for @spellCategoryHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get spellCategoryHealing;

  /// No description provided for @spellCategoryDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get spellCategoryDamage;

  /// No description provided for @spellCategoryControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get spellCategoryControl;

  /// No description provided for @spellCategoryBuff.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get spellCategoryBuff;

  /// No description provided for @spellCategoryDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get spellCategoryDefense;

  /// No description provided for @spellCategoryUtility.
  ///
  /// In en, this message translates to:
  /// **'Utility'**
  String get spellCategoryUtility;

  /// No description provided for @spellCategorySummoning.
  ///
  /// In en, this message translates to:
  /// **'Summoning'**
  String get spellCategorySummoning;

  /// No description provided for @characterActivityResourceLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {max} left'**
  String characterActivityResourceLeft(int left, int max);

  /// No description provided for @characterActivityCastRitual.
  ///
  /// In en, this message translates to:
  /// **'As a ritual'**
  String get characterActivityCastRitual;

  /// No description provided for @characterActivityCastSlot.
  ///
  /// In en, this message translates to:
  /// **'Spell with a level {level} slot'**
  String characterActivityCastSlot(int level);

  /// No description provided for @characterActivityCast.
  ///
  /// In en, this message translates to:
  /// **'Spell'**
  String get characterActivityCast;

  /// No description provided for @combatMathNatural20.
  ///
  /// In en, this message translates to:
  /// **'Natural 20! You regain 1 HP.'**
  String get combatMathNatural20;

  /// No description provided for @combatMathNatural1Dead.
  ///
  /// In en, this message translates to:
  /// **'Natural 1: two failures. You have died.'**
  String get combatMathNatural1Dead;

  /// No description provided for @combatMathNatural1.
  ///
  /// In en, this message translates to:
  /// **'Natural 1: two failures.'**
  String get combatMathNatural1;

  /// No description provided for @combatMathSuccessStable.
  ///
  /// In en, this message translates to:
  /// **'Success ({natural}): you stabilize.'**
  String combatMathSuccessStable(int natural);

  /// No description provided for @combatMathSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success ({natural}).'**
  String combatMathSuccess(int natural);

  /// No description provided for @combatMathFailureDead.
  ///
  /// In en, this message translates to:
  /// **'Failure ({natural}). You have died.'**
  String combatMathFailureDead(int natural);

  /// No description provided for @combatMathFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure ({natural}).'**
  String combatMathFailure(int natural);

  /// No description provided for @companionModelsSizeTiny.
  ///
  /// In en, this message translates to:
  /// **'Tiny'**
  String get companionModelsSizeTiny;

  /// No description provided for @companionModelsSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get companionModelsSizeSmall;

  /// No description provided for @companionModelsSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get companionModelsSizeMedium;

  /// No description provided for @companionModelsSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get companionModelsSizeLarge;

  /// No description provided for @companionModelsSizeHuge.
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get companionModelsSizeHuge;

  /// No description provided for @companionModelsSizeGargantuan.
  ///
  /// In en, this message translates to:
  /// **'Gargantuan'**
  String get companionModelsSizeGargantuan;

  /// No description provided for @companionModelsFilterRating.
  ///
  /// In en, this message translates to:
  /// **'CR {rating} or less'**
  String companionModelsFilterRating(String rating);

  /// No description provided for @companionModelsFilterSize.
  ///
  /// In en, this message translates to:
  /// **'size {sizes}'**
  String companionModelsFilterSize(String sizes);

  /// No description provided for @companionModelsFilterOr.
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get companionModelsFilterOr;

  /// No description provided for @characterFormatAbilityAbbrStr.
  ///
  /// In en, this message translates to:
  /// **'Str'**
  String get characterFormatAbilityAbbrStr;

  /// No description provided for @characterFormatAbilityAbbrDex.
  ///
  /// In en, this message translates to:
  /// **'Dex'**
  String get characterFormatAbilityAbbrDex;

  /// No description provided for @characterFormatAbilityAbbrCon.
  ///
  /// In en, this message translates to:
  /// **'Con'**
  String get characterFormatAbilityAbbrCon;

  /// No description provided for @characterFormatAbilityAbbrInt.
  ///
  /// In en, this message translates to:
  /// **'Int'**
  String get characterFormatAbilityAbbrInt;

  /// No description provided for @characterFormatAbilityAbbrWis.
  ///
  /// In en, this message translates to:
  /// **'Wis'**
  String get characterFormatAbilityAbbrWis;

  /// No description provided for @characterFormatAbilityAbbrCha.
  ///
  /// In en, this message translates to:
  /// **'Cha'**
  String get characterFormatAbilityAbbrCha;

  /// No description provided for @characterFormatSkillAcrobatics.
  ///
  /// In en, this message translates to:
  /// **'Acrobatics'**
  String get characterFormatSkillAcrobatics;

  /// No description provided for @characterFormatSkillAnimalHandling.
  ///
  /// In en, this message translates to:
  /// **'Animal Handling'**
  String get characterFormatSkillAnimalHandling;

  /// No description provided for @characterFormatSkillArcana.
  ///
  /// In en, this message translates to:
  /// **'Arcana'**
  String get characterFormatSkillArcana;

  /// No description provided for @characterFormatSkillAthletics.
  ///
  /// In en, this message translates to:
  /// **'Athletics'**
  String get characterFormatSkillAthletics;

  /// No description provided for @characterFormatSkillDeception.
  ///
  /// In en, this message translates to:
  /// **'Deception'**
  String get characterFormatSkillDeception;

  /// No description provided for @characterFormatSkillHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get characterFormatSkillHistory;

  /// No description provided for @characterFormatSkillInsight.
  ///
  /// In en, this message translates to:
  /// **'Insight'**
  String get characterFormatSkillInsight;

  /// No description provided for @characterFormatSkillIntimidation.
  ///
  /// In en, this message translates to:
  /// **'Intimidation'**
  String get characterFormatSkillIntimidation;

  /// No description provided for @characterFormatSkillInvestigation.
  ///
  /// In en, this message translates to:
  /// **'Investigation'**
  String get characterFormatSkillInvestigation;

  /// No description provided for @characterFormatSkillMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get characterFormatSkillMedicine;

  /// No description provided for @characterFormatSkillNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get characterFormatSkillNature;

  /// No description provided for @characterFormatSkillPerception.
  ///
  /// In en, this message translates to:
  /// **'Perception'**
  String get characterFormatSkillPerception;

  /// No description provided for @characterFormatSkillPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get characterFormatSkillPerformance;

  /// No description provided for @characterFormatSkillPersuasion.
  ///
  /// In en, this message translates to:
  /// **'Persuasion'**
  String get characterFormatSkillPersuasion;

  /// No description provided for @characterFormatSkillReligion.
  ///
  /// In en, this message translates to:
  /// **'Religion'**
  String get characterFormatSkillReligion;

  /// No description provided for @characterFormatSkillSleightOfHand.
  ///
  /// In en, this message translates to:
  /// **'Sleight of Hand'**
  String get characterFormatSkillSleightOfHand;

  /// No description provided for @characterFormatSkillStealth.
  ///
  /// In en, this message translates to:
  /// **'Stealth'**
  String get characterFormatSkillStealth;

  /// No description provided for @characterFormatSkillSurvival.
  ///
  /// In en, this message translates to:
  /// **'Survival'**
  String get characterFormatSkillSurvival;

  /// No description provided for @characterFormatAlignmentLawfulGood.
  ///
  /// In en, this message translates to:
  /// **'Lawful good'**
  String get characterFormatAlignmentLawfulGood;

  /// No description provided for @characterFormatAlignmentNeutralGood.
  ///
  /// In en, this message translates to:
  /// **'Neutral good'**
  String get characterFormatAlignmentNeutralGood;

  /// No description provided for @characterFormatAlignmentChaoticGood.
  ///
  /// In en, this message translates to:
  /// **'Chaotic good'**
  String get characterFormatAlignmentChaoticGood;

  /// No description provided for @characterFormatAlignmentLawfulNeutral.
  ///
  /// In en, this message translates to:
  /// **'Lawful neutral'**
  String get characterFormatAlignmentLawfulNeutral;

  /// No description provided for @characterFormatAlignmentNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get characterFormatAlignmentNeutral;

  /// No description provided for @characterFormatAlignmentChaoticNeutral.
  ///
  /// In en, this message translates to:
  /// **'Chaotic neutral'**
  String get characterFormatAlignmentChaoticNeutral;

  /// No description provided for @characterFormatAlignmentLawfulEvil.
  ///
  /// In en, this message translates to:
  /// **'Lawful evil'**
  String get characterFormatAlignmentLawfulEvil;

  /// No description provided for @characterFormatAlignmentNeutralEvil.
  ///
  /// In en, this message translates to:
  /// **'Neutral evil'**
  String get characterFormatAlignmentNeutralEvil;

  /// No description provided for @characterFormatAlignmentChaoticEvil.
  ///
  /// In en, this message translates to:
  /// **'Chaotic evil'**
  String get characterFormatAlignmentChaoticEvil;

  /// No description provided for @characterFormatIdealLawful.
  ///
  /// In en, this message translates to:
  /// **'Lawful'**
  String get characterFormatIdealLawful;

  /// No description provided for @characterFormatIdealChaotic.
  ///
  /// In en, this message translates to:
  /// **'Chaotic'**
  String get characterFormatIdealChaotic;

  /// No description provided for @characterFormatIdealGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get characterFormatIdealGood;

  /// No description provided for @characterFormatIdealEvil.
  ///
  /// In en, this message translates to:
  /// **'Evil'**
  String get characterFormatIdealEvil;

  /// No description provided for @characterFormatIdealAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get characterFormatIdealAny;

  /// No description provided for @characterFormatOverrideHitPointsMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum hit points'**
  String get characterFormatOverrideHitPointsMax;

  /// No description provided for @characterFormatOverrideArmorClass.
  ///
  /// In en, this message translates to:
  /// **'Armor class'**
  String get characterFormatOverrideArmorClass;

  /// No description provided for @characterFormatOverrideSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get characterFormatOverrideSpeed;

  /// No description provided for @characterFormatOverrideInitiative.
  ///
  /// In en, this message translates to:
  /// **'Initiative'**
  String get characterFormatOverrideInitiative;

  /// No description provided for @characterFormatOverrideProficiencyBonus.
  ///
  /// In en, this message translates to:
  /// **'Proficiency bonus'**
  String get characterFormatOverrideProficiencyBonus;

  /// No description provided for @characterFormatOverridePassivePerception.
  ///
  /// In en, this message translates to:
  /// **'Passive perception'**
  String get characterFormatOverridePassivePerception;

  /// No description provided for @characterFormatOverrideSpellSaveDc.
  ///
  /// In en, this message translates to:
  /// **'Spell save DC'**
  String get characterFormatOverrideSpellSaveDc;

  /// No description provided for @characterFormatOverrideSpellAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'Spell attack'**
  String get characterFormatOverrideSpellAttackBonus;

  /// No description provided for @characterFormatOverrideAbilityScore.
  ///
  /// In en, this message translates to:
  /// **'{ability} score'**
  String characterFormatOverrideAbilityScore(String ability);

  /// No description provided for @characterFormatOverrideSave.
  ///
  /// In en, this message translates to:
  /// **'{ability} saving throw'**
  String characterFormatOverrideSave(String ability);

  /// No description provided for @characterFormatOverrideSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill: {skill}'**
  String characterFormatOverrideSkill(String skill);

  /// No description provided for @characterFormatOverrideSpellcastingAbility.
  ///
  /// In en, this message translates to:
  /// **'Spellcasting ability ({className})'**
  String characterFormatOverrideSpellcastingAbility(String className);

  /// No description provided for @characterFormatRitualActive.
  ///
  /// In en, this message translates to:
  /// **'Ritual active: {spell}'**
  String characterFormatRitualActive(String spell);

  /// No description provided for @characterFormatSpeedSwim.
  ///
  /// In en, this message translates to:
  /// **'Swim'**
  String get characterFormatSpeedSwim;

  /// No description provided for @characterFormatSpeedClimb.
  ///
  /// In en, this message translates to:
  /// **'Climb'**
  String get characterFormatSpeedClimb;

  /// No description provided for @characterFormatSpeedFly.
  ///
  /// In en, this message translates to:
  /// **'Fly'**
  String get characterFormatSpeedFly;

  /// No description provided for @characterFormatProficiencyLightArmor.
  ///
  /// In en, this message translates to:
  /// **'Light armor'**
  String get characterFormatProficiencyLightArmor;

  /// No description provided for @characterFormatProficiencyMediumArmor.
  ///
  /// In en, this message translates to:
  /// **'Medium armor'**
  String get characterFormatProficiencyMediumArmor;

  /// No description provided for @characterFormatProficiencyHeavyArmor.
  ///
  /// In en, this message translates to:
  /// **'Heavy armor'**
  String get characterFormatProficiencyHeavyArmor;

  /// No description provided for @characterFormatProficiencyAllArmor.
  ///
  /// In en, this message translates to:
  /// **'All armor'**
  String get characterFormatProficiencyAllArmor;

  /// No description provided for @characterFormatProficiencyShields.
  ///
  /// In en, this message translates to:
  /// **'Shields'**
  String get characterFormatProficiencyShields;

  /// No description provided for @characterFormatProficiencyExoticArmor.
  ///
  /// In en, this message translates to:
  /// **'Exotic armor'**
  String get characterFormatProficiencyExoticArmor;

  /// No description provided for @characterFormatProficiencySimpleWeapons.
  ///
  /// In en, this message translates to:
  /// **'Simple weapons'**
  String get characterFormatProficiencySimpleWeapons;

  /// No description provided for @characterFormatProficiencyMartialWeapons.
  ///
  /// In en, this message translates to:
  /// **'Martial weapons'**
  String get characterFormatProficiencyMartialWeapons;

  /// No description provided for @characterFormatProficiencyExoticWeapons.
  ///
  /// In en, this message translates to:
  /// **'Exotic weapons'**
  String get characterFormatProficiencyExoticWeapons;

  /// No description provided for @characterFormatProficiencySimpleFirearms.
  ///
  /// In en, this message translates to:
  /// **'Simple firearms'**
  String get characterFormatProficiencySimpleFirearms;

  /// No description provided for @characterFormatProficiencyMartialFirearms.
  ///
  /// In en, this message translates to:
  /// **'Martial firearms'**
  String get characterFormatProficiencyMartialFirearms;

  /// No description provided for @characterFormatProficiencyExoticFirearms.
  ///
  /// In en, this message translates to:
  /// **'Exotic firearms'**
  String get characterFormatProficiencyExoticFirearms;

  /// No description provided for @characterFormatProficiencyBombs.
  ///
  /// In en, this message translates to:
  /// **'Bombs'**
  String get characterFormatProficiencyBombs;

  /// No description provided for @characterHeaderNoClass.
  ///
  /// In en, this message translates to:
  /// **'No class'**
  String get characterHeaderNoClass;

  /// No description provided for @characterHeaderNoRace.
  ///
  /// In en, this message translates to:
  /// **'No race'**
  String get characterHeaderNoRace;

  /// No description provided for @characterHeaderLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String characterHeaderLevel(int level);

  /// No description provided for @characterHeaderMissingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Missing from the catalog: {missing}. The sheet keeps its data.'**
  String characterHeaderMissingTooltip(String missing);

  /// No description provided for @characterHeaderMissingBadge.
  ///
  /// In en, this message translates to:
  /// **'Content unavailable'**
  String get characterHeaderMissingBadge;

  /// No description provided for @characterHeaderBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get characterHeaderBackground;

  /// No description provided for @characterHeaderAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get characterHeaderAlignment;

  /// No description provided for @classThemeAdventurer.
  ///
  /// In en, this message translates to:
  /// **'Adventurer'**
  String get classThemeAdventurer;

  /// No description provided for @heightWeightRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get heightWeightRoll;

  /// No description provided for @heightWeightRaceTable.
  ///
  /// In en, this message translates to:
  /// **'Race table: {table}'**
  String heightWeightRaceTable(String table);

  /// No description provided for @heightWeightNoTable.
  ///
  /// In en, this message translates to:
  /// **'This race has no height and weight table; type them by hand.'**
  String get heightWeightNoTable;

  /// No description provided for @heightWeightTableRow.
  ///
  /// In en, this message translates to:
  /// **'base {height} + {heightDice}; {weight} lb × {weightDice}'**
  String heightWeightTableRow(
    String height,
    String heightDice,
    int weight,
    String weightDice,
  );

  /// No description provided for @heightWeightRollSummary.
  ///
  /// In en, this message translates to:
  /// **'Height {heightDice} = {heightRoll} → {height} · Weight {weightDice} = {weightRoll} → {weight} lb'**
  String heightWeightRollSummary(
    String heightDice,
    int heightRoll,
    String height,
    String weightDice,
    int weightRoll,
    int weight,
  );

  /// No description provided for @levelUpControllerEnterValues.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Enter 1 value} other{Enter {count} values}}'**
  String levelUpControllerEnterValues(int count);

  /// No description provided for @levelUpControllerChooseOptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose 1 option} other{Choose {count} options}}'**
  String levelUpControllerChooseOptions(int count);

  /// No description provided for @levelUpControllerNotEligible.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String levelUpControllerNotEligible(String name, String reason);

  /// No description provided for @levelUpControllerRequirementsFallback.
  ///
  /// In en, this message translates to:
  /// **'you do not meet the requirements'**
  String get levelUpControllerRequirementsFallback;

  /// No description provided for @levelUpControllerDependsOnOther.
  ///
  /// In en, this message translates to:
  /// **'{name}: depends on another choice of this level'**
  String levelUpControllerDependsOnOther(String name);

  /// No description provided for @levelUpControllerTheirMaximum.
  ///
  /// In en, this message translates to:
  /// **'their maximum'**
  String get levelUpControllerTheirMaximum;

  /// No description provided for @levelUpControllerSpreadPoints.
  ///
  /// In en, this message translates to:
  /// **'Spread {points} points (none can go above {cap})'**
  String levelUpControllerSpreadPoints(int points, String cap);

  /// No description provided for @levelUpControllerChooseFeat.
  ///
  /// In en, this message translates to:
  /// **'Choose a feat'**
  String get levelUpControllerChooseFeat;

  /// No description provided for @levelUpControllerChooseAbility.
  ///
  /// In en, this message translates to:
  /// **'Choose the ability that {name} raises'**
  String levelUpControllerChooseAbility(String name);

  /// No description provided for @levelUpControllerCannotRaise.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot raise {ability} above {max}'**
  String levelUpControllerCannotRaise(String name, String ability, int max);

  /// No description provided for @levelUpControllerChooseSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose the saving throw you lose with {name}} other{Choose the {count} saving throws you lose with {name}}}'**
  String levelUpControllerChooseSaves(int count, String name);

  /// No description provided for @levelUpControllerLoadingPlan.
  ///
  /// In en, this message translates to:
  /// **'Loading the level up plan…'**
  String get levelUpControllerLoadingPlan;

  /// No description provided for @levelUpControllerCannotLevelClass.
  ///
  /// In en, this message translates to:
  /// **'You cannot level up in this class.'**
  String get levelUpControllerCannotLevelClass;

  /// No description provided for @levelUpControllerEnterDie.
  ///
  /// In en, this message translates to:
  /// **'Enter the die result (1-{die})'**
  String levelUpControllerEnterDie(int die);

  /// No description provided for @levelUpControllerNoGrantedLevel.
  ///
  /// In en, this message translates to:
  /// **'You have no level granted by the DM.'**
  String get levelUpControllerNoGrantedLevel;

  /// No description provided for @characterModelsHpModeAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get characterModelsHpModeAverage;

  /// No description provided for @characterModelsHpModeManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get characterModelsHpModeManual;

  /// No description provided for @characterModelsProficiencyTypeSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get characterModelsProficiencyTypeSkill;

  /// No description provided for @characterModelsProficiencyTypeSavingThrow.
  ///
  /// In en, this message translates to:
  /// **'Saving throw'**
  String get characterModelsProficiencyTypeSavingThrow;

  /// No description provided for @characterModelsProficiencyTypeArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get characterModelsProficiencyTypeArmor;

  /// No description provided for @characterModelsProficiencyTypeWeapon.
  ///
  /// In en, this message translates to:
  /// **'Weapon'**
  String get characterModelsProficiencyTypeWeapon;

  /// No description provided for @characterModelsProficiencyTypeTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get characterModelsProficiencyTypeTool;

  /// No description provided for @characterModelsProficiencyTypeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get characterModelsProficiencyTypeLanguage;

  /// No description provided for @characterModelsProficiencySourceClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get characterModelsProficiencySourceClass;

  /// No description provided for @characterModelsProficiencySourceRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get characterModelsProficiencySourceRace;

  /// No description provided for @characterModelsProficiencySourceBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get characterModelsProficiencySourceBackground;

  /// No description provided for @characterModelsProficiencySourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get characterModelsProficiencySourceManual;

  /// No description provided for @characterModelsPreparationCreation.
  ///
  /// In en, this message translates to:
  /// **'First preparation'**
  String get characterModelsPreparationCreation;

  /// No description provided for @characterModelsPreparationLongRest.
  ///
  /// In en, this message translates to:
  /// **'After the long rest'**
  String get characterModelsPreparationLongRest;

  /// No description provided for @characterModelsPreparationLevelUp.
  ///
  /// In en, this message translates to:
  /// **'New level'**
  String get characterModelsPreparationLevelUp;

  /// No description provided for @characterModelsMissingClass.
  ///
  /// In en, this message translates to:
  /// **'class or subclass'**
  String get characterModelsMissingClass;

  /// No description provided for @characterModelsMissingRace.
  ///
  /// In en, this message translates to:
  /// **'race'**
  String get characterModelsMissingRace;

  /// No description provided for @characterModelsMissingSpells.
  ///
  /// In en, this message translates to:
  /// **'spells'**
  String get characterModelsMissingSpells;

  /// No description provided for @characterModelsMissingBackground.
  ///
  /// In en, this message translates to:
  /// **'background'**
  String get characterModelsMissingBackground;

  /// No description provided for @characterModelsMissingContent.
  ///
  /// In en, this message translates to:
  /// **'content'**
  String get characterModelsMissingContent;

  /// No description provided for @characterModelsInvalidPackDisabled.
  ///
  /// In en, this message translates to:
  /// **'This content belongs to a content pack that is disabled in the campaign.'**
  String get characterModelsInvalidPackDisabled;

  /// No description provided for @characterModelsInvalidRequirements.
  ///
  /// In en, this message translates to:
  /// **'You no longer meet its requirements.'**
  String get characterModelsInvalidRequirements;

  /// No description provided for @characterModelsInvalidContentRemoved.
  ///
  /// In en, this message translates to:
  /// **'A new version of its content pack removed it.'**
  String get characterModelsInvalidContentRemoved;

  /// No description provided for @characterModelsInvalidContentChanged.
  ///
  /// In en, this message translates to:
  /// **'A new version of its content pack changed it after you chose it.'**
  String get characterModelsInvalidContentChanged;

  /// No description provided for @payloadFormatName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get payloadFormatName;

  /// No description provided for @payloadFormatRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get payloadFormatRace;

  /// No description provided for @payloadFormatSubrace.
  ///
  /// In en, this message translates to:
  /// **'Subrace'**
  String get payloadFormatSubrace;

  /// No description provided for @payloadFormatBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get payloadFormatBackground;

  /// No description provided for @payloadFormatAlignment.
  ///
  /// In en, this message translates to:
  /// **'Alignment'**
  String get payloadFormatAlignment;

  /// No description provided for @payloadFormatApplyRacialBonuses.
  ///
  /// In en, this message translates to:
  /// **'Apply racial bonuses'**
  String get payloadFormatApplyRacialBonuses;

  /// No description provided for @payloadFormatHpMode.
  ///
  /// In en, this message translates to:
  /// **'Hit point mode'**
  String get payloadFormatHpMode;

  /// No description provided for @payloadFormatBaseAbilities.
  ///
  /// In en, this message translates to:
  /// **'Base scores'**
  String get payloadFormatBaseAbilities;

  /// No description provided for @payloadFormatClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get payloadFormatClasses;

  /// No description provided for @payloadFormatProficiencies.
  ///
  /// In en, this message translates to:
  /// **'Proficiencies'**
  String get payloadFormatProficiencies;

  /// No description provided for @payloadFormatSpells.
  ///
  /// In en, this message translates to:
  /// **'Spells'**
  String get payloadFormatSpells;

  /// No description provided for @payloadFormatOverrides.
  ///
  /// In en, this message translates to:
  /// **'Modified values'**
  String get payloadFormatOverrides;

  /// No description provided for @payloadFormatNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get payloadFormatNotes;

  /// No description provided for @payloadFormatBackstory.
  ///
  /// In en, this message translates to:
  /// **'Background (story)'**
  String get payloadFormatBackstory;

  /// No description provided for @payloadFormatPersonalityTraits.
  ///
  /// In en, this message translates to:
  /// **'Personality traits'**
  String get payloadFormatPersonalityTraits;

  /// No description provided for @payloadFormatIdeals.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get payloadFormatIdeals;

  /// No description provided for @payloadFormatBonds.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get payloadFormatBonds;

  /// No description provided for @payloadFormatFlaws.
  ///
  /// In en, this message translates to:
  /// **'Flaw'**
  String get payloadFormatFlaws;

  /// No description provided for @payloadFormatBackgroundDetail.
  ///
  /// In en, this message translates to:
  /// **'Background detail'**
  String get payloadFormatBackgroundDetail;

  /// No description provided for @payloadFormatHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (inches)'**
  String get payloadFormatHeight;

  /// No description provided for @payloadFormatWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (pounds)'**
  String get payloadFormatWeight;

  /// No description provided for @payloadFormatMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get payloadFormatMoney;

  /// No description provided for @payloadFormatNoneFeminine.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get payloadFormatNoneFeminine;

  /// No description provided for @payloadFormatNoneMasculine.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get payloadFormatNoneMasculine;

  /// No description provided for @payloadFormatYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get payloadFormatYes;

  /// No description provided for @payloadFormatNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get payloadFormatNo;

  /// No description provided for @payloadFormatExpertise.
  ///
  /// In en, this message translates to:
  /// **'{name} (expertise)'**
  String payloadFormatExpertise(String name);

  /// No description provided for @payloadFormatPrepared.
  ///
  /// In en, this message translates to:
  /// **'{name} (prepared)'**
  String payloadFormatPrepared(String name);

  /// No description provided for @changeDetailsRetrain.
  ///
  /// In en, this message translates to:
  /// **'Improvement or feat'**
  String get changeDetailsRetrain;

  /// No description provided for @changeDetailsBeast.
  ///
  /// In en, this message translates to:
  /// **'Beast'**
  String get changeDetailsBeast;

  /// No description provided for @changeDetailsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get changeDetailsName;

  /// No description provided for @changeDetailsItemFallback.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get changeDetailsItemFallback;

  /// No description provided for @changeDetailsItemName.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get changeDetailsItemName;

  /// No description provided for @changeDetailsCatalogItem.
  ///
  /// In en, this message translates to:
  /// **'Catalog item'**
  String get changeDetailsCatalogItem;

  /// No description provided for @changeDetailsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get changeDetailsCategory;

  /// No description provided for @changeDetailsDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get changeDetailsDamage;

  /// No description provided for @changeDetailsArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC'**
  String get changeDetailsArmorClass;

  /// No description provided for @changeDetailsProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get changeDetailsProperties;

  /// No description provided for @changeDetailsAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'Attack bonus'**
  String get changeDetailsAttackBonus;

  /// No description provided for @changeDetailsDamageBonus.
  ///
  /// In en, this message translates to:
  /// **'Damage bonus'**
  String get changeDetailsDamageBonus;

  /// No description provided for @changeDetailsAttunement.
  ///
  /// In en, this message translates to:
  /// **'Attunement'**
  String get changeDetailsAttunement;

  /// No description provided for @changeDetailsRequiresAttunement.
  ///
  /// In en, this message translates to:
  /// **'Requires attunement'**
  String get changeDetailsRequiresAttunement;

  /// No description provided for @changeDetailsWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get changeDetailsWeight;

  /// No description provided for @changeDetailsCatalogPrice.
  ///
  /// In en, this message translates to:
  /// **'Catalog price'**
  String get changeDetailsCatalogPrice;

  /// No description provided for @changeDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get changeDetailsDescription;

  /// No description provided for @changeDetailsEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get changeDetailsEffects;

  /// No description provided for @changeDetailsEnhancements.
  ///
  /// In en, this message translates to:
  /// **'{item} upgrades'**
  String changeDetailsEnhancements(String item);

  /// No description provided for @wizardControllerMethodManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wizardControllerMethodManual;

  /// No description provided for @wizardControllerHelpManual.
  ///
  /// In en, this message translates to:
  /// **'Type each score, from {min} to {max}.'**
  String wizardControllerHelpManual(int min, int max);

  /// No description provided for @wizardControllerKindTraits.
  ///
  /// In en, this message translates to:
  /// **'Personality traits'**
  String get wizardControllerKindTraits;

  /// No description provided for @wizardControllerKindIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get wizardControllerKindIdeal;

  /// No description provided for @wizardControllerKindBond.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get wizardControllerKindBond;

  /// No description provided for @wizardControllerKindFlaw.
  ///
  /// In en, this message translates to:
  /// **'Flaw'**
  String get wizardControllerKindFlaw;

  /// No description provided for @wizardControllerOriginClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get wizardControllerOriginClass;

  /// No description provided for @wizardControllerOriginBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get wizardControllerOriginBackground;

  /// No description provided for @wizardControllerOriginStepLabelBoth.
  ///
  /// In en, this message translates to:
  /// **'Origin and class choices'**
  String get wizardControllerOriginStepLabelBoth;

  /// No description provided for @wizardControllerOriginStepLabelClass.
  ///
  /// In en, this message translates to:
  /// **'Class choices'**
  String get wizardControllerOriginStepLabelClass;

  /// No description provided for @wizardControllerOriginStepLabelRace.
  ///
  /// In en, this message translates to:
  /// **'Race and background choices'**
  String get wizardControllerOriginStepLabelRace;

  /// No description provided for @wizardControllerOriginStepTitleBoth.
  ///
  /// In en, this message translates to:
  /// **'Your origin and your class'**
  String get wizardControllerOriginStepTitleBoth;

  /// No description provided for @wizardControllerOriginStepTitleClass.
  ///
  /// In en, this message translates to:
  /// **'Your class'**
  String get wizardControllerOriginStepTitleClass;

  /// No description provided for @wizardControllerOriginStepTitleRace.
  ///
  /// In en, this message translates to:
  /// **'Your origin'**
  String get wizardControllerOriginStepTitleRace;

  /// No description provided for @wizardControllerOriginStepSubtitleBoth.
  ///
  /// In en, this message translates to:
  /// **'Your race, your background and your class ask you to decide the following.'**
  String get wizardControllerOriginStepSubtitleBoth;

  /// No description provided for @wizardControllerOriginStepSubtitleClass.
  ///
  /// In en, this message translates to:
  /// **'Your class asks you to decide the following from level 1.'**
  String get wizardControllerOriginStepSubtitleClass;

  /// No description provided for @wizardControllerOriginStepSubtitleRace.
  ///
  /// In en, this message translates to:
  /// **'Your race and your background ask you to decide the following.'**
  String get wizardControllerOriginStepSubtitleRace;

  /// No description provided for @wizardControllerChooseFeat.
  ///
  /// In en, this message translates to:
  /// **'{name}: choose a feat'**
  String wizardControllerChooseFeat(String name);

  /// No description provided for @wizardControllerChooseAbility.
  ///
  /// In en, this message translates to:
  /// **'{name}: choose the ability that {feat} raises'**
  String wizardControllerChooseAbility(String name, String feat);

  /// No description provided for @wizardControllerMissingChoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}: 1 choice missing} other{{name}: {count} choices missing}}'**
  String wizardControllerMissingChoices(String name, int count);

  /// No description provided for @wizardControllerChooseSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}: choose the saving throw you lose with {feat}} other{{name}: choose the {count} saving throws you lose with {feat}}}'**
  String wizardControllerChooseSaves(String name, int count, String feat);

  /// No description provided for @wizardControllerStarterSkills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{With this feat you choose 1 class skill: adjust them in Background} other{With this feat you choose {count} class skills: adjust them in Background}}'**
  String wizardControllerStarterSkills(int count);

  /// No description provided for @wizardControllerLoadingChoices.
  ///
  /// In en, this message translates to:
  /// **'Loading the choices…'**
  String get wizardControllerLoadingChoices;

  /// No description provided for @wizardControllerTrinketRange.
  ///
  /// In en, this message translates to:
  /// **'The trinket roll goes from {min} to {max}'**
  String wizardControllerTrinketRange(int min, int max);

  /// No description provided for @wizardControllerMissingTraits.
  ///
  /// In en, this message translates to:
  /// **'the traits'**
  String get wizardControllerMissingTraits;

  /// No description provided for @wizardControllerMissingOneTrait.
  ///
  /// In en, this message translates to:
  /// **'one trait'**
  String get wizardControllerMissingOneTrait;

  /// No description provided for @wizardControllerMissingIdeal.
  ///
  /// In en, this message translates to:
  /// **'the ideal'**
  String get wizardControllerMissingIdeal;

  /// No description provided for @wizardControllerMissingBond.
  ///
  /// In en, this message translates to:
  /// **'the bond'**
  String get wizardControllerMissingBond;

  /// No description provided for @wizardControllerMissingFlaw.
  ///
  /// In en, this message translates to:
  /// **'the flaw'**
  String get wizardControllerMissingFlaw;

  /// No description provided for @wizardControllerMissingBackgroundDetail.
  ///
  /// In en, this message translates to:
  /// **'the background detail'**
  String get wizardControllerMissingBackgroundDetail;

  /// No description provided for @wizardControllerAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get wizardControllerAnd;

  /// No description provided for @wizardControllerPersonalityIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete personality: {list} missing. You can complete it later on the sheet.'**
  String wizardControllerPersonalityIncomplete(String list);

  /// No description provided for @wizardControllerEnterGoldRoll.
  ///
  /// In en, this message translates to:
  /// **'Enter the result of the gold roll'**
  String get wizardControllerEnterGoldRoll;

  /// No description provided for @wizardControllerGoldRange.
  ///
  /// In en, this message translates to:
  /// **'The roll goes from {min} to {max}'**
  String wizardControllerGoldRange(int min, int max);

  /// No description provided for @wizardControllerCompleteEquipment.
  ///
  /// In en, this message translates to:
  /// **'Complete all equipment choices'**
  String get wizardControllerCompleteEquipment;

  /// No description provided for @wizardControllerEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get wizardControllerEnterName;

  /// No description provided for @wizardControllerNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'The name allows at most 100 characters'**
  String get wizardControllerNameTooLong;

  /// No description provided for @wizardControllerChooseRace.
  ///
  /// In en, this message translates to:
  /// **'Choose a race'**
  String get wizardControllerChooseRace;

  /// No description provided for @wizardControllerLoadingRace.
  ///
  /// In en, this message translates to:
  /// **'Loading the race…'**
  String get wizardControllerLoadingRace;

  /// No description provided for @wizardControllerChooseSubrace.
  ///
  /// In en, this message translates to:
  /// **'Choose a subrace'**
  String get wizardControllerChooseSubrace;

  /// No description provided for @wizardControllerChooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class'**
  String get wizardControllerChooseClass;

  /// No description provided for @wizardControllerLoadingClass.
  ///
  /// In en, this message translates to:
  /// **'Loading the class…'**
  String get wizardControllerLoadingClass;

  /// No description provided for @wizardControllerChooseSubclass.
  ///
  /// In en, this message translates to:
  /// **'Choose a subclass'**
  String get wizardControllerChooseSubclass;

  /// No description provided for @wizardControllerChooseSkills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Choose 1 skill} other{Choose {count} skills}}'**
  String wizardControllerChooseSkills(int count);

  /// No description provided for @wizardControllerNoLanguages.
  ///
  /// In en, this message translates to:
  /// **'Your race and background give you no additional languages'**
  String get wizardControllerNoLanguages;

  /// No description provided for @wizardControllerMaxLanguages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{At most 1 language to choose} other{At most {count} languages to choose}}'**
  String wizardControllerMaxLanguages(int count);

  /// No description provided for @wizardControllerKindTooLong.
  ///
  /// In en, this message translates to:
  /// **'{kind}: at most {max} characters'**
  String wizardControllerKindTooLong(String kind, int max);

  /// No description provided for @wizardControllerDetailTooLong.
  ///
  /// In en, this message translates to:
  /// **'The background detail allows at most {max} characters'**
  String wizardControllerDetailTooLong(int max);

  /// No description provided for @wizardControllerMaxCantrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{At most 1 cantrip} other{At most {count} cantrips}}'**
  String wizardControllerMaxCantrips(int count);

  /// No description provided for @wizardControllerMaxSpells.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{At most 1 spell} other{At most {count} spells}}'**
  String wizardControllerMaxSpells(int count);

  /// No description provided for @wizardControllerMaxPrepared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Prepare at most 1 spell} other{Prepare at most {count} spells}}'**
  String wizardControllerMaxPrepared(int count);

  /// No description provided for @wizardControllerOverBudget.
  ///
  /// In en, this message translates to:
  /// **'You went over {budget} points'**
  String wizardControllerOverBudget(int budget);

  /// No description provided for @wizardControllerAssignSix.
  ///
  /// In en, this message translates to:
  /// **'Assign the six scores'**
  String get wizardControllerAssignSix;

  /// No description provided for @wizardControllerEnterSixRolls.
  ///
  /// In en, this message translates to:
  /// **'Enter the six rolls ({min} to {max})'**
  String wizardControllerEnterSixRolls(int min, int max);

  /// No description provided for @wizardControllerScoresRange.
  ///
  /// In en, this message translates to:
  /// **'Scores go from {min} to {max}'**
  String wizardControllerScoresRange(int min, int max);

  /// No description provided for @wizardControllerRaceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the race. Try again.'**
  String get wizardControllerRaceLoadFailed;

  /// No description provided for @wizardControllerClassLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the class. Try again.'**
  String get wizardControllerClassLoadFailed;

  /// No description provided for @wizardControllerTrinketName.
  ///
  /// In en, this message translates to:
  /// **'Trinket'**
  String get wizardControllerTrinketName;

  /// No description provided for @panelUses.
  ///
  /// In en, this message translates to:
  /// **'{current} / {max} uses'**
  String panelUses(int current, int max);

  /// No description provided for @panelPoolSelf.
  ///
  /// In en, this message translates to:
  /// **'Use on self'**
  String get panelPoolSelf;

  /// No description provided for @panelPoolOther.
  ///
  /// In en, this message translates to:
  /// **'Use on another'**
  String get panelPoolOther;

  /// No description provided for @panelRollDie.
  ///
  /// In en, this message translates to:
  /// **'Roll {die}'**
  String panelRollDie(String die);

  /// No description provided for @panelActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get panelActive;

  /// No description provided for @diceNatural.
  ///
  /// In en, this message translates to:
  /// **'Natural d20: {value}'**
  String diceNatural(int value);

  /// No description provided for @diceCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical!'**
  String get diceCritical;

  /// No description provided for @diceFumble.
  ///
  /// In en, this message translates to:
  /// **'Fumble!'**
  String get diceFumble;

  /// No description provided for @rollCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical!'**
  String get rollCritical;

  /// No description provided for @rollFumble.
  ///
  /// In en, this message translates to:
  /// **'Fumble'**
  String get rollFumble;

  /// No description provided for @diceDeathSaveRevive.
  ///
  /// In en, this message translates to:
  /// **'You regain 1 HP!'**
  String get diceDeathSaveRevive;

  /// No description provided for @diceDeathSaveDoubleFailure.
  ///
  /// In en, this message translates to:
  /// **'Two failures'**
  String get diceDeathSaveDoubleFailure;

  /// No description provided for @diceErrorAdvantageOnlyD20.
  ///
  /// In en, this message translates to:
  /// **'Advantage and disadvantage only apply to a d20.'**
  String get diceErrorAdvantageOnlyD20;

  /// No description provided for @diceAdvantageNote.
  ///
  /// In en, this message translates to:
  /// **'Advantage and disadvantage apply to the first 1d20 of the expression.'**
  String get diceAdvantageNote;

  /// No description provided for @dmFeedHitPoints.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after} / {max} HP ({delta})'**
  String dmFeedHitPoints(int before, int after, int max, String delta);

  /// No description provided for @restKindShort.
  ///
  /// In en, this message translates to:
  /// **'short'**
  String get restKindShort;

  /// No description provided for @restKindLong.
  ///
  /// In en, this message translates to:
  /// **'long'**
  String get restKindLong;

  /// No description provided for @restDescriptionShort.
  ///
  /// In en, this message translates to:
  /// **'short rest'**
  String get restDescriptionShort;

  /// No description provided for @restDescriptionLong.
  ///
  /// In en, this message translates to:
  /// **'long rest'**
  String get restDescriptionLong;

  /// No description provided for @restDescriptionShortDice.
  ///
  /// In en, this message translates to:
  /// **'short rest ({count, plural, =1{1 die} other{{count} dice}})'**
  String restDescriptionShortDice(int count);

  /// No description provided for @itemCategoryPluralWeapon.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get itemCategoryPluralWeapon;

  /// No description provided for @itemCategoryPluralArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get itemCategoryPluralArmor;

  /// No description provided for @itemCategoryPluralShield.
  ///
  /// In en, this message translates to:
  /// **'Shields'**
  String get itemCategoryPluralShield;

  /// No description provided for @itemCategoryPluralAdventuringGear.
  ///
  /// In en, this message translates to:
  /// **'Adventuring gear'**
  String get itemCategoryPluralAdventuringGear;

  /// No description provided for @itemCategoryPluralTool.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get itemCategoryPluralTool;

  /// No description provided for @itemCategoryPluralMount.
  ///
  /// In en, this message translates to:
  /// **'Mounts and vehicles'**
  String get itemCategoryPluralMount;

  /// No description provided for @itemCategoryPluralConsumable.
  ///
  /// In en, this message translates to:
  /// **'Consumables'**
  String get itemCategoryPluralConsumable;

  /// No description provided for @itemCategoryPluralMagicItem.
  ///
  /// In en, this message translates to:
  /// **'Magic items'**
  String get itemCategoryPluralMagicItem;

  /// No description provided for @itemCategoryPluralOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get itemCategoryPluralOther;

  /// No description provided for @itemCategoryWeapon.
  ///
  /// In en, this message translates to:
  /// **'Weapon'**
  String get itemCategoryWeapon;

  /// No description provided for @itemCategoryArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get itemCategoryArmor;

  /// No description provided for @itemCategoryShield.
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get itemCategoryShield;

  /// No description provided for @itemCategoryAdventuringGear.
  ///
  /// In en, this message translates to:
  /// **'Adventuring gear'**
  String get itemCategoryAdventuringGear;

  /// No description provided for @itemCategoryTool.
  ///
  /// In en, this message translates to:
  /// **'Tool'**
  String get itemCategoryTool;

  /// No description provided for @itemCategoryMount.
  ///
  /// In en, this message translates to:
  /// **'Mount or vehicle'**
  String get itemCategoryMount;

  /// No description provided for @itemCategoryConsumable.
  ///
  /// In en, this message translates to:
  /// **'Consumable'**
  String get itemCategoryConsumable;

  /// No description provided for @itemCategoryMagicItem.
  ///
  /// In en, this message translates to:
  /// **'Magic item'**
  String get itemCategoryMagicItem;

  /// No description provided for @itemCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get itemCategoryOther;

  /// No description provided for @shopPresetSmithy.
  ///
  /// In en, this message translates to:
  /// **'Smithy'**
  String get shopPresetSmithy;

  /// No description provided for @shopPresetArmory.
  ///
  /// In en, this message translates to:
  /// **'Armory'**
  String get shopPresetArmory;

  /// No description provided for @shopPresetGeneralStore.
  ///
  /// In en, this message translates to:
  /// **'General store'**
  String get shopPresetGeneralStore;

  /// No description provided for @shopPresetAlchemist.
  ///
  /// In en, this message translates to:
  /// **'Alchemist'**
  String get shopPresetAlchemist;

  /// No description provided for @shopCatalogFilterSimpleWeapons.
  ///
  /// In en, this message translates to:
  /// **'Simple weapons'**
  String get shopCatalogFilterSimpleWeapons;

  /// No description provided for @shopCatalogFilterMartialWeapons.
  ///
  /// In en, this message translates to:
  /// **'Martial weapons'**
  String get shopCatalogFilterMartialWeapons;

  /// No description provided for @shopCatalogFilterArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get shopCatalogFilterArmor;

  /// No description provided for @shopCatalogFilterAdventuringGear.
  ///
  /// In en, this message translates to:
  /// **'Adventuring gear'**
  String get shopCatalogFilterAdventuringGear;

  /// No description provided for @shopCatalogFilterTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get shopCatalogFilterTools;

  /// No description provided for @shopCatalogFilterMounts.
  ///
  /// In en, this message translates to:
  /// **'Mounts and vehicles'**
  String get shopCatalogFilterMounts;

  /// No description provided for @shopCatalogFilterPotions.
  ///
  /// In en, this message translates to:
  /// **'Potions'**
  String get shopCatalogFilterPotions;

  /// No description provided for @appearancePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample character'**
  String get appearancePreviewTitle;

  /// No description provided for @appearancePreviewClass.
  ///
  /// In en, this message translates to:
  /// **'Wizard · level 5'**
  String get appearancePreviewClass;

  /// No description provided for @appearancePreviewArmorShort.
  ///
  /// In en, this message translates to:
  /// **'AC '**
  String get appearancePreviewArmorShort;

  /// No description provided for @appearancePreviewArmorTitle.
  ///
  /// In en, this message translates to:
  /// **'Armor class'**
  String get appearancePreviewArmorTitle;

  /// No description provided for @appearancePreviewBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get appearancePreviewBase;

  /// No description provided for @appearancePreviewDexterity.
  ///
  /// In en, this message translates to:
  /// **'Dexterity'**
  String get appearancePreviewDexterity;

  /// No description provided for @appearancePreviewRing.
  ///
  /// In en, this message translates to:
  /// **'Ring of protection'**
  String get appearancePreviewRing;

  /// No description provided for @appearancePreviewHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get appearancePreviewHp;

  /// No description provided for @appearancePreviewHealing.
  ///
  /// In en, this message translates to:
  /// **'+8 healing'**
  String get appearancePreviewHealing;

  /// No description provided for @appearancePreviewDamage.
  ///
  /// In en, this message translates to:
  /// **'−5 damage'**
  String get appearancePreviewDamage;

  /// No description provided for @appearancePreviewMagic.
  ///
  /// In en, this message translates to:
  /// **'magic'**
  String get appearancePreviewMagic;

  /// No description provided for @appearancePreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Cast spell'**
  String get appearancePreviewAction;

  /// No description provided for @contentPackCountClasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String contentPackCountClasses(int count);

  /// No description provided for @contentPackCountSubclasses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subclass} other{{count} subclasses}}'**
  String contentPackCountSubclasses(int count);

  /// No description provided for @contentPackCountFeatures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class feature} other{{count} class features}}'**
  String contentPackCountFeatures(int count);

  /// No description provided for @contentPackCountSpells.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spell} other{{count} spells}}'**
  String contentPackCountSpells(int count);

  /// No description provided for @contentPackCountRaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 race} other{{count} races}}'**
  String contentPackCountRaces(int count);

  /// No description provided for @contentPackCountSubraces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subrace} other{{count} subraces}}'**
  String contentPackCountSubraces(int count);

  /// No description provided for @contentPackCountRaceExtensions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 extended race} other{{count} extended races}}'**
  String contentPackCountRaceExtensions(int count);

  /// No description provided for @contentPackCountTraits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 racial trait} other{{count} racial traits}}'**
  String contentPackCountTraits(int count);

  /// No description provided for @contentPackCountBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 background} other{{count} backgrounds}}'**
  String contentPackCountBackgrounds(int count);

  /// No description provided for @contentPackCountFeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 feat} other{{count} feats}}'**
  String contentPackCountFeats(int count);

  /// No description provided for @contentPackCountConditions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 condition} other{{count} conditions}}'**
  String contentPackCountConditions(int count);

  /// No description provided for @contentPackCountTrinkets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trinket} other{{count} trinkets}}'**
  String contentPackCountTrinkets(int count);

  /// No description provided for @inventoryAttuned.
  ///
  /// In en, this message translates to:
  /// **'Attuned {count}/{max}'**
  String inventoryAttuned(int count, int max);

  /// No description provided for @inventoryAttunementRemoved.
  ///
  /// In en, this message translates to:
  /// **'Attunement removed.'**
  String get inventoryAttunementRemoved;

  /// No description provided for @inventoryChipAttuned.
  ///
  /// In en, this message translates to:
  /// **'Attuned'**
  String get inventoryChipAttuned;

  /// No description provided for @inventoryMenuUnattune.
  ///
  /// In en, this message translates to:
  /// **'Remove attunement'**
  String get inventoryMenuUnattune;

  /// No description provided for @inventoryMenuAttune.
  ///
  /// In en, this message translates to:
  /// **'Attune'**
  String get inventoryMenuAttune;

  /// No description provided for @sellAttuned.
  ///
  /// In en, this message translates to:
  /// **'You cannot sell an attuned item.'**
  String get sellAttuned;

  /// No description provided for @combatPanelError.
  ///
  /// In en, this message translates to:
  /// **'This class panel could not be read.'**
  String get combatPanelError;

  /// No description provided for @panelEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get panelEnd;

  /// No description provided for @panelItemChallenge.
  ///
  /// In en, this message translates to:
  /// **'CR {value}'**
  String panelItemChallenge(String value);

  /// No description provided for @panelItemSpellLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {value}'**
  String panelItemSpellLevel(String value);

  /// No description provided for @panelSlotNone.
  ///
  /// In en, this message translates to:
  /// **'You have no spell slots available.'**
  String get panelSlotNone;

  /// No description provided for @panelSlotLevelChip.
  ///
  /// In en, this message translates to:
  /// **'Level {level} ({available})'**
  String panelSlotLevelChip(int level, int available);

  /// No description provided for @panelSlotDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage: {damage}'**
  String panelSlotDamage(String damage);

  /// No description provided for @panelSlotCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get panelSlotCritical;

  /// No description provided for @panelSlotCriticalHint.
  ///
  /// In en, this message translates to:
  /// **'The dice are doubled.'**
  String get panelSlotCriticalHint;

  /// No description provided for @panelSlotBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus damage ({dice})'**
  String panelSlotBonus(String dice);

  /// No description provided for @panelSlotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Spend slot and roll {damage}'**
  String panelSlotConfirm(String damage);

  /// No description provided for @panelCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get panelCancel;

  /// No description provided for @panelAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get panelAmountLabel;

  /// No description provided for @panelConvertNone.
  ///
  /// In en, this message translates to:
  /// **'No slot can be converted right now.'**
  String get panelConvertNone;

  /// No description provided for @panelConvertSlotChip.
  ///
  /// In en, this message translates to:
  /// **'Level {level} → +{points}'**
  String panelConvertSlotChip(int level, int points);

  /// No description provided for @panelConvertPointsChip.
  ///
  /// In en, this message translates to:
  /// **'{points} → level {level}'**
  String panelConvertPointsChip(int points, int level);

  /// No description provided for @panelDieSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get panelDieSpend;

  /// No description provided for @panelModifierDamage.
  ///
  /// In en, this message translates to:
  /// **'{value} damage'**
  String panelModifierDamage(String value);

  /// No description provided for @panelModifierAttack.
  ///
  /// In en, this message translates to:
  /// **'{value} to attack'**
  String panelModifierAttack(String value);

  /// No description provided for @panelItemPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get panelItemPrepared;

  /// No description provided for @panelItemNotPrepared.
  ///
  /// In en, this message translates to:
  /// **'Not prepared'**
  String get panelItemNotPrepared;

  /// No description provided for @panelPreparedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} prepared'**
  String panelPreparedCount(int count, int max);

  /// No description provided for @panelResultRoll.
  ///
  /// In en, this message translates to:
  /// **'{outcome, select, success{Rolled {value}: success.} other{Rolled {value}: failure.}}'**
  String panelResultRoll(String outcome, int value);

  /// No description provided for @panelResultHeal.
  ///
  /// In en, this message translates to:
  /// **'{target, select, self{You recover {value} hit points.} other{Another creature recovers {value} hit points.}}'**
  String panelResultHeal(String target, int value);

  /// No description provided for @panelResultDie.
  ///
  /// In en, this message translates to:
  /// **'One use spent: {dice}.'**
  String panelResultDie(String dice);

  /// No description provided for @panelResultStateStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} started.'**
  String panelResultStateStarted(String name);

  /// No description provided for @panelResultStateEnded.
  ///
  /// In en, this message translates to:
  /// **'{name} ended.'**
  String panelResultStateEnded(String name);

  /// No description provided for @panelResultConcentrating.
  ///
  /// In en, this message translates to:
  /// **'Concentrating: {name}.'**
  String panelResultConcentrating(String name);

  /// No description provided for @panelRollTableMissing.
  ///
  /// In en, this message translates to:
  /// **'The table {name} is not in the catalog.'**
  String panelRollTableMissing(String name);

  /// No description provided for @appearanceBodyFontSample.
  ///
  /// In en, this message translates to:
  /// **'Roll 1d20 + 5 to attack: 17 against AC 15.'**
  String get appearanceBodyFontSample;

  /// No description provided for @levelUpCelebrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up!'**
  String get levelUpCelebrationTitle;

  /// No description provided for @appearanceClassColorsSection.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get appearanceClassColorsSection;

  /// No description provided for @appearanceClassColors.
  ///
  /// In en, this message translates to:
  /// **'Class color on the sheet'**
  String get appearanceClassColors;

  /// No description provided for @appearanceClassColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Stripe and icon'**
  String get appearanceClassColorsHint;

  /// No description provided for @gameMasterName.
  ///
  /// In en, this message translates to:
  /// **'Dungeon Master'**
  String get gameMasterName;

  /// No description provided for @gameMasterShort.
  ///
  /// In en, this message translates to:
  /// **'DM'**
  String get gameMasterShort;

  /// No description provided for @currencyNoun.
  ///
  /// In en, this message translates to:
  /// **'gold'**
  String get currencyNoun;

  /// No description provided for @currencyCapitalized.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get currencyCapitalized;

  /// No description provided for @notesTabPersonality.
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get notesTabPersonality;

  /// No description provided for @notesTabNoPersonality.
  ///
  /// In en, this message translates to:
  /// **'No personality.'**
  String get notesTabNoPersonality;

  /// No description provided for @notesTabTraits.
  ///
  /// In en, this message translates to:
  /// **'Personality traits'**
  String get notesTabTraits;

  /// No description provided for @notesTabIdeal.
  ///
  /// In en, this message translates to:
  /// **'Ideal'**
  String get notesTabIdeal;

  /// No description provided for @notesTabBond.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get notesTabBond;

  /// No description provided for @notesTabFlaw.
  ///
  /// In en, this message translates to:
  /// **'Flaw'**
  String get notesTabFlaw;

  /// No description provided for @notesTabBackgroundDetail.
  ///
  /// In en, this message translates to:
  /// **'Background detail'**
  String get notesTabBackgroundDetail;

  /// No description provided for @levelUpChoiceReplacePolicy.
  ///
  /// In en, this message translates to:
  /// **'{policy, select, everyLevel{You can replace {count, plural, =1{one} other{up to {count}}} at every level of this class.} whenGainingNew{You can replace {count, plural, =1{one} other{up to {count}}} at the levels where this choice gives new picks.} atLevels{You can replace {count, plural, =1{one} other{up to {count}}} at class levels {levels}.} onRest{You can replace {count, plural, =1{one} other{up to {count}}} after each {rest, select, short{short rest} long{long rest} other{{rest} rest}} the DM approves.} other{You can replace {count, plural, =1{one} other{up to {count}}}.}}'**
  String levelUpChoiceReplacePolicy(
    String policy,
    String levels,
    String rest,
    int count,
  );

  /// No description provided for @restRequestReplacementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Replacements'**
  String get restRequestReplacementsTitle;

  /// No description provided for @restRequestReplacementsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: swap one known pick of each choice for another. It is applied when the DM approves the rest.'**
  String get restRequestReplacementsHint;

  /// No description provided for @restRequestReplaceOld.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get restRequestReplaceOld;

  /// No description provided for @restRequestReplaceNew.
  ///
  /// In en, this message translates to:
  /// **'With'**
  String get restRequestReplaceNew;

  /// No description provided for @restRequestReplaceKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep all'**
  String get restRequestReplaceKeep;

  /// No description provided for @restDescriptionReplacement.
  ///
  /// In en, this message translates to:
  /// **'{replaced} with {selected}'**
  String restDescriptionReplacement(String replaced, String selected);

  /// No description provided for @restDescriptionWithReplacements.
  ///
  /// In en, this message translates to:
  /// **'{rest}; replaces {replacements}'**
  String restDescriptionWithReplacements(String rest, String replacements);

  /// No description provided for @measuresHeightUnit.
  ///
  /// In en, this message translates to:
  /// **'inches'**
  String get measuresHeightUnit;

  /// No description provided for @measuresWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'pounds'**
  String get measuresWeightUnit;

  /// No description provided for @heightWeightHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (inches)'**
  String get heightWeightHeightLabel;

  /// No description provided for @heightWeightHeightHelper.
  ///
  /// In en, this message translates to:
  /// **'1 foot = 12 inches'**
  String get heightWeightHeightHelper;

  /// No description provided for @heightWeightWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (pounds)'**
  String get heightWeightWeightLabel;

  /// No description provided for @originChoicesFixed.
  ///
  /// In en, this message translates to:
  /// **'Granted: {items}'**
  String originChoicesFixed(String items);

  /// No description provided for @levelUpChoiceFixed.
  ///
  /// In en, this message translates to:
  /// **'Granted: {items}'**
  String levelUpChoiceFixed(String items);

  /// No description provided for @itemModeCostNone.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get itemModeCostNone;

  /// No description provided for @itemModeCostObjectInteraction.
  ///
  /// In en, this message translates to:
  /// **'Object interaction'**
  String get itemModeCostObjectInteraction;

  /// No description provided for @itemModeCostBonusAction.
  ///
  /// In en, this message translates to:
  /// **'Bonus action'**
  String get itemModeCostBonusAction;

  /// No description provided for @itemModeCostAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get itemModeCostAction;

  /// No description provided for @itemModeCostCustom.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get itemModeCostCustom;

  /// No description provided for @itemFactsMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get itemFactsMode;

  /// No description provided for @itemFactsModeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Mode switch'**
  String get itemFactsModeSwitch;

  /// No description provided for @itemFactsModeRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires {text}'**
  String itemFactsModeRequires(String text);

  /// No description provided for @itemModeChip.
  ///
  /// In en, this message translates to:
  /// **'Mode: {name}'**
  String itemModeChip(String name);

  /// No description provided for @attacksModePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch mode: {name}'**
  String attacksModePickerTitle(String name);

  /// No description provided for @attacksModeSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to {mode}'**
  String attacksModeSwitched(String mode);

  /// No description provided for @attacksModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch mode'**
  String get attacksModeTooltip;

  /// No description provided for @characterModelsInvalidLinkedChanged.
  ///
  /// In en, this message translates to:
  /// **'The choice it depends on changed, and it is not under the new answer.'**
  String get characterModelsInvalidLinkedChanged;

  /// No description provided for @sheetInvalidNoticeLinked.
  ///
  /// In en, this message translates to:
  /// **'There are choices whose linked choice changed'**
  String get sheetInvalidNoticeLinked;

  /// No description provided for @sheetContentNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'A content pack update changed content this character uses'**
  String get sheetContentNoticeTitle;

  /// No description provided for @sheetContentNoticeGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get sheetContentNoticeGotIt;

  /// No description provided for @sheetContentNoticeClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get sheetContentNoticeClass;

  /// No description provided for @sheetContentNoticeSubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclass'**
  String get sheetContentNoticeSubclass;

  /// No description provided for @sheetContentNoticeRace.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get sheetContentNoticeRace;

  /// No description provided for @sheetContentNoticeSubrace.
  ///
  /// In en, this message translates to:
  /// **'Subrace'**
  String get sheetContentNoticeSubrace;

  /// No description provided for @sheetContentNoticeBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get sheetContentNoticeBackground;

  /// No description provided for @sheetContentNoticeSpell.
  ///
  /// In en, this message translates to:
  /// **'Spell'**
  String get sheetContentNoticeSpell;

  /// No description provided for @sheetContentNoticeCreature.
  ///
  /// In en, this message translates to:
  /// **'Companion or form'**
  String get sheetContentNoticeCreature;

  /// No description provided for @sheetContentNoticeItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get sheetContentNoticeItem;

  /// No description provided for @sheetContentNoticeFixSheet.
  ///
  /// In en, this message translates to:
  /// **'The DM changes it in the sheet editor.'**
  String get sheetContentNoticeFixSheet;

  /// No description provided for @sheetContentNoticeFixSpell.
  ///
  /// In en, this message translates to:
  /// **'Remove or replace it in the spell list.'**
  String get sheetContentNoticeFixSpell;

  /// No description provided for @sheetContentNoticeFixCreature.
  ///
  /// In en, this message translates to:
  /// **'Change the companion or the form.'**
  String get sheetContentNoticeFixCreature;

  /// No description provided for @sheetContentNoticeFixItem.
  ///
  /// In en, this message translates to:
  /// **'Remove it from the inventory.'**
  String get sheetContentNoticeFixItem;

  /// No description provided for @linkedChoiceSame.
  ///
  /// In en, this message translates to:
  /// **'{value}, taken from «{source}»'**
  String linkedChoiceSame(String value, String source);

  /// No description provided for @linkedChoiceSamePending.
  ///
  /// In en, this message translates to:
  /// **'Takes the value chosen in «{source}».'**
  String linkedChoiceSamePending(String source);

  /// No description provided for @linkedChoiceWithin.
  ///
  /// In en, this message translates to:
  /// **'Only the options under your answer in «{source}».'**
  String linkedChoiceWithin(String source);

  /// No description provided for @linkedChoiceWithinPending.
  ///
  /// In en, this message translates to:
  /// **'Choose «{source}» first.'**
  String linkedChoiceWithinPending(String source);

  /// No description provided for @triggerRollAgain.
  ///
  /// In en, this message translates to:
  /// **'Roll dice again'**
  String get triggerRollAgain;

  /// No description provided for @triggerRollExtra.
  ///
  /// In en, this message translates to:
  /// **'Roll extra'**
  String get triggerRollExtra;

  /// No description provided for @triggerRollAgainLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: damage dice again'**
  String triggerRollAgainLabel(String name);

  /// No description provided for @triggerRollExtraLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: extra damage'**
  String triggerRollExtraLabel(String name);

  /// No description provided for @triggerSource.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String triggerSource(String source);

  /// No description provided for @entitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles and forms'**
  String get entitySectionTitle;

  /// No description provided for @entityKindVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get entityKindVehicle;

  /// No description provided for @entityKindForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get entityKindForm;

  /// No description provided for @entityStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get entityStatusInactive;

  /// No description provided for @entityStatusLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get entityStatusLost;

  /// No description provided for @entitySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed}'**
  String entitySpeed(String speed);

  /// No description provided for @entityArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC {value}'**
  String entityArmorClass(int value);

  /// No description provided for @entityHitPoints.
  ///
  /// In en, this message translates to:
  /// **'HP {current} / {max}'**
  String entityHitPoints(int current, int max);

  /// No description provided for @entityTemporary.
  ///
  /// In en, this message translates to:
  /// **'+{value} temp'**
  String entityTemporary(int value);

  /// No description provided for @entitySharedDamage.
  ///
  /// In en, this message translates to:
  /// **'{role} takes {fraction} of the damage'**
  String entitySharedDamage(String role, String fraction);

  /// No description provided for @entityRolePilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get entityRolePilot;

  /// No description provided for @entityRolePassenger.
  ///
  /// In en, this message translates to:
  /// **'Passenger'**
  String get entityRolePassenger;

  /// No description provided for @entityCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get entityCover;

  /// No description provided for @entityCoverTooltip.
  ///
  /// In en, this message translates to:
  /// **'Total cover: not a valid target from outside'**
  String get entityCoverTooltip;

  /// No description provided for @entityAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get entityAmount;

  /// No description provided for @entityAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount.'**
  String get entityAmountInvalid;

  /// No description provided for @entityDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get entityDamage;

  /// No description provided for @entityRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get entityRepair;

  /// No description provided for @entityHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get entityHeal;

  /// No description provided for @entityQuickRepair.
  ///
  /// In en, this message translates to:
  /// **'Quick repair'**
  String get entityQuickRepair;

  /// No description provided for @entityQuickRepairDone.
  ///
  /// In en, this message translates to:
  /// **'Quick repair done.'**
  String get entityQuickRepairDone;

  /// No description provided for @entityMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Vehicle options'**
  String get entityMenuTooltip;

  /// No description provided for @entityMenuLost.
  ///
  /// In en, this message translates to:
  /// **'Mark as lost'**
  String get entityMenuLost;

  /// No description provided for @entityMenuReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace ({cost})'**
  String entityMenuReplace(String cost);

  /// No description provided for @entityLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as lost?'**
  String entityLostTitle(String name);

  /// No description provided for @entityLostBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone inside gets out. You can replace it later.'**
  String get entityLostBody;

  /// No description provided for @entityCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get entityCancel;

  /// No description provided for @entityMarkedLost.
  ///
  /// In en, this message translates to:
  /// **'{name} is lost.'**
  String entityMarkedLost(String name);

  /// No description provided for @entityReplaced.
  ///
  /// In en, this message translates to:
  /// **'{name} replaced.'**
  String entityReplaced(String name);

  /// No description provided for @entityGrantVehicle.
  ///
  /// In en, this message translates to:
  /// **'Granted vehicle, not built yet.'**
  String get entityGrantVehicle;

  /// No description provided for @entityGrantForm.
  ///
  /// In en, this message translates to:
  /// **'Granted form, ready to take.'**
  String get entityGrantForm;

  /// No description provided for @entityGrantBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get entityGrantBuild;

  /// No description provided for @entityGrantTakeForm.
  ///
  /// In en, this message translates to:
  /// **'Take form'**
  String get entityGrantTakeForm;

  /// No description provided for @entityBuilt.
  ///
  /// In en, this message translates to:
  /// **'{name} built.'**
  String entityBuilt(String name);

  /// No description provided for @entityFormTaken.
  ///
  /// In en, this message translates to:
  /// **'You take the form of {name}.'**
  String entityFormTaken(String name);

  /// No description provided for @entityFormLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave form'**
  String get entityFormLeave;

  /// No description provided for @entitySeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get entitySeatsTitle;

  /// No description provided for @entitySeatEnterCost.
  ///
  /// In en, this message translates to:
  /// **'enter: {cost}'**
  String entitySeatEnterCost(String cost);

  /// No description provided for @entitySeatExitCost.
  ///
  /// In en, this message translates to:
  /// **'exit: {cost}'**
  String entitySeatExitCost(String cost);

  /// No description provided for @entitySeatFromLevel.
  ///
  /// In en, this message translates to:
  /// **'from level {level}'**
  String entitySeatFromLevel(int level);

  /// No description provided for @entitySeatFree.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 free seat} other{{count} free seats}}'**
  String entitySeatFree(int count);

  /// No description provided for @entitySeatEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get entitySeatEnter;

  /// No description provided for @entitySeatLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get entitySeatLeave;

  /// No description provided for @entitySeatUnseat.
  ///
  /// In en, this message translates to:
  /// **'Unseat'**
  String get entitySeatUnseat;

  /// No description provided for @entitySeatOther.
  ///
  /// In en, this message translates to:
  /// **'Seat a character'**
  String get entitySeatOther;

  /// No description provided for @entitySeatPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Who sits here?'**
  String get entitySeatPickTitle;

  /// No description provided for @entityOpenSeatsButton.
  ///
  /// In en, this message translates to:
  /// **'Enter a vehicle'**
  String get entityOpenSeatsButton;

  /// No description provided for @entityOpenSeatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Free seats'**
  String get entityOpenSeatsTitle;

  /// No description provided for @entityOpenSeatsNone.
  ///
  /// In en, this message translates to:
  /// **'No vehicle has a free seat.'**
  String get entityOpenSeatsNone;

  /// No description provided for @entityOpenSeatsOwner.
  ///
  /// In en, this message translates to:
  /// **'Owned by {name}'**
  String entityOpenSeatsOwner(String name);

  /// No description provided for @entityFormPickTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: choose a form'**
  String entityFormPickTitle(String name);

  /// No description provided for @entityEntered.
  ///
  /// In en, this message translates to:
  /// **'{name} is inside.'**
  String entityEntered(String name);

  /// No description provided for @entityLeft.
  ///
  /// In en, this message translates to:
  /// **'Out of {name}.'**
  String entityLeft(String name);

  /// No description provided for @entityUnseated.
  ///
  /// In en, this message translates to:
  /// **'{name} is out.'**
  String entityUnseated(String name);

  /// No description provided for @entityInsideTitle.
  ///
  /// In en, this message translates to:
  /// **'Inside {name}'**
  String entityInsideTitle(String name);

  /// No description provided for @entityOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders without a pilot'**
  String get entityOrdersTitle;

  /// No description provided for @entityOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Order given.'**
  String get entityOrderSaved;

  /// No description provided for @entitySlotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weapon slots'**
  String get entitySlotsTitle;

  /// No description provided for @entityWindowOpen.
  ///
  /// In en, this message translates to:
  /// **'Change window open'**
  String get entityWindowOpen;

  /// No description provided for @entityWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'Change window closed'**
  String get entityWindowClosed;

  /// No description provided for @entityWindowLongRest.
  ///
  /// In en, this message translates to:
  /// **'opens after a long rest'**
  String get entityWindowLongRest;

  /// No description provided for @entityWindowShortOrLong.
  ///
  /// In en, this message translates to:
  /// **'opens after a short or long rest'**
  String get entityWindowShortOrLong;

  /// No description provided for @entityWindowAny.
  ///
  /// In en, this message translates to:
  /// **'changes at any time'**
  String get entityWindowAny;

  /// No description provided for @entityWindowClose.
  ///
  /// In en, this message translates to:
  /// **'Close window'**
  String get entityWindowClose;

  /// No description provided for @entityWindowCloseDone.
  ///
  /// In en, this message translates to:
  /// **'Window closed until the next rest.'**
  String get entityWindowCloseDone;

  /// No description provided for @entitySlotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot} other{{count} slots}}'**
  String entitySlotCount(int count);

  /// No description provided for @entitySlotWeapons.
  ///
  /// In en, this message translates to:
  /// **'weapons'**
  String get entitySlotWeapons;

  /// No description provided for @entitySlotMartial.
  ///
  /// In en, this message translates to:
  /// **'martial weapons'**
  String get entitySlotMartial;

  /// No description provided for @entitySlotSimple.
  ///
  /// In en, this message translates to:
  /// **'simple weapons'**
  String get entitySlotSimple;

  /// No description provided for @entitySlotMelee.
  ///
  /// In en, this message translates to:
  /// **'melee'**
  String get entitySlotMelee;

  /// No description provided for @entitySlotRanged.
  ///
  /// In en, this message translates to:
  /// **'ranged'**
  String get entitySlotRanged;

  /// No description provided for @entitySlotTwoHanded.
  ///
  /// In en, this message translates to:
  /// **'wielded two-handed'**
  String get entitySlotTwoHanded;

  /// No description provided for @entitySlotEmpty.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 empty slot} other{{count} empty slots}}'**
  String entitySlotEmpty(int count);

  /// No description provided for @entitySlotInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get entitySlotInstall;

  /// No description provided for @entitySlotUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get entitySlotUninstall;

  /// No description provided for @entitySlotEnhance.
  ///
  /// In en, this message translates to:
  /// **'Enhance'**
  String get entitySlotEnhance;

  /// No description provided for @entityInstallPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Install a weapon in {slot}'**
  String entityInstallPickTitle(String slot);

  /// No description provided for @entityInstallNone.
  ///
  /// In en, this message translates to:
  /// **'No item in the inventory fits this slot.'**
  String get entityInstallNone;

  /// No description provided for @entityInstalled.
  ///
  /// In en, this message translates to:
  /// **'{item} installed.'**
  String entityInstalled(String item);

  /// No description provided for @entityUninstalled.
  ///
  /// In en, this message translates to:
  /// **'{item} is back in the inventory.'**
  String entityUninstalled(String item);

  /// No description provided for @entityEnhancementOf.
  ///
  /// In en, this message translates to:
  /// **'Enhancement: {name}'**
  String entityEnhancementOf(String name);

  /// No description provided for @entityEnhancePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Enhance {item}'**
  String entityEnhancePickTitle(String item);

  /// No description provided for @entityEnhanced.
  ///
  /// In en, this message translates to:
  /// **'{upgrade} applied to {item}.'**
  String entityEnhanced(String upgrade, String item);

  /// No description provided for @entityInstalledIn.
  ///
  /// In en, this message translates to:
  /// **'Installed in {name}'**
  String entityInstalledIn(String name);

  /// No description provided for @entityUpgradesTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrades'**
  String get entityUpgradesTitle;

  /// No description provided for @entityUpgradeLevel.
  ///
  /// In en, this message translates to:
  /// **'level {level}'**
  String entityUpgradeLevel(int level);

  /// No description provided for @entityUpgradeUses.
  ///
  /// In en, this message translates to:
  /// **'{left}/{max} uses · {recharge}'**
  String entityUpgradeUses(int left, int max, String recharge);

  /// No description provided for @entityTogglesTitle.
  ///
  /// In en, this message translates to:
  /// **'Configurations'**
  String get entityTogglesTitle;

  /// No description provided for @entityToggleBlocks.
  ///
  /// In en, this message translates to:
  /// **'blocks entering'**
  String get entityToggleBlocks;

  /// No description provided for @entityToggleOn.
  ///
  /// In en, this message translates to:
  /// **'{name} on.'**
  String entityToggleOn(String name);

  /// No description provided for @entityToggleOff.
  ///
  /// In en, this message translates to:
  /// **'{name} off.'**
  String entityToggleOff(String name);

  /// No description provided for @entityRepairsTitle.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get entityRepairsTitle;

  /// No description provided for @entityRepairQuickLine.
  ///
  /// In en, this message translates to:
  /// **'{time}: {effect}'**
  String entityRepairQuickLine(String time, String effect);

  /// No description provided for @entityRepairShortRest.
  ///
  /// In en, this message translates to:
  /// **'short rest: spend hit dice'**
  String get entityRepairShortRest;

  /// No description provided for @entityRepairLongRest.
  ///
  /// In en, this message translates to:
  /// **'long rest: full HP'**
  String get entityRepairLongRest;

  /// No description provided for @entityReplacementCost.
  ///
  /// In en, this message translates to:
  /// **'replacement: {cost}'**
  String entityReplacementCost(String cost);

  /// No description provided for @entityAttackAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get entityAttackAbility;

  /// No description provided for @entityAttackAbilitySaved.
  ///
  /// In en, this message translates to:
  /// **'Attacks use {ability}.'**
  String entityAttackAbilitySaved(String ability);

  /// No description provided for @combatantEntityArmorClass.
  ///
  /// In en, this message translates to:
  /// **'AC {value}'**
  String combatantEntityArmorClass(int value);

  /// No description provided for @combatantEntityHp.
  ///
  /// In en, this message translates to:
  /// **'HP {current} / {max}'**
  String combatantEntityHp(int current, int max);

  /// No description provided for @restRequestEntityRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair {name} with hit dice'**
  String restRequestEntityRepair(String name);

  /// No description provided for @companionChoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Companion choices'**
  String get companionChoicesTitle;

  /// No description provided for @companionAbilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get companionAbilityLabel;

  /// No description provided for @companionArchetypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Archetype'**
  String get companionArchetypeLabel;

  /// No description provided for @companionAbilityChosen.
  ///
  /// In en, this message translates to:
  /// **'Ability: {ability}'**
  String companionAbilityChosen(String ability);

  /// No description provided for @companionArchetypeChosen.
  ///
  /// In en, this message translates to:
  /// **'Archetype: {archetype}'**
  String companionArchetypeChosen(String archetype);

  /// No description provided for @companionHitDiceShort.
  ///
  /// In en, this message translates to:
  /// **'Hit dice {dice}'**
  String companionHitDiceShort(String dice);

  /// No description provided for @companionHitDiceButton.
  ///
  /// In en, this message translates to:
  /// **'Roll the new hit dice'**
  String get companionHitDiceButton;

  /// No description provided for @companionHitDiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit dice roll ({dice})'**
  String companionHitDiceTitle(String dice);

  /// No description provided for @companionHitDiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total rolled ({min}–{max})'**
  String companionHitDiceLabel(int min, int max);

  /// No description provided for @companionHitDiceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a total between {min} and {max}.'**
  String companionHitDiceInvalid(int min, int max);

  /// No description provided for @companionImprovementsButton.
  ///
  /// In en, this message translates to:
  /// **'Ability improvements ({count})'**
  String companionImprovementsButton(int count);

  /// No description provided for @companionImprovementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Improvements of {name}'**
  String companionImprovementsTitle(String name);

  /// No description provided for @companionImprovementsLeft.
  ///
  /// In en, this message translates to:
  /// **'{points} points left (+2 to one ability or +1 to two per improvement)'**
  String companionImprovementsLeft(int points);

  /// No description provided for @companionImprovementsLess.
  ///
  /// In en, this message translates to:
  /// **'Remove a point'**
  String get companionImprovementsLess;

  /// No description provided for @companionImprovementsMore.
  ///
  /// In en, this message translates to:
  /// **'Add a point'**
  String get companionImprovementsMore;

  /// No description provided for @companionSaveDcShort.
  ///
  /// In en, this message translates to:
  /// **'Save DC'**
  String get companionSaveDcShort;

  /// No description provided for @companionSaveDcOf.
  ///
  /// In en, this message translates to:
  /// **'Save DC of {name}'**
  String companionSaveDcOf(String name);

  /// No description provided for @companionAttackSave.
  ///
  /// In en, this message translates to:
  /// **'Save DC {dc} {ability}'**
  String companionAttackSave(int dc, String ability);

  /// No description provided for @changeDetailsCompanionAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get changeDetailsCompanionAbility;

  /// No description provided for @changeDetailsCompanionArchetype.
  ///
  /// In en, this message translates to:
  /// **'Archetype'**
  String get changeDetailsCompanionArchetype;

  /// No description provided for @changeDetailsCompanionHitDice.
  ///
  /// In en, this message translates to:
  /// **'Hit dice roll'**
  String get changeDetailsCompanionHitDice;

  /// No description provided for @countersTitle.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get countersTitle;

  /// No description provided for @counterSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set {name}'**
  String counterSetTitle(String name);

  /// No description provided for @counterSetLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get counterSetLabel;

  /// No description provided for @counterSetTooltip.
  ///
  /// In en, this message translates to:
  /// **'Set the value'**
  String get counterSetTooltip;

  /// No description provided for @counterIncrease.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get counterIncrease;

  /// No description provided for @counterDecrease.
  ///
  /// In en, this message translates to:
  /// **'Subtract one'**
  String get counterDecrease;

  /// No description provided for @counterValueSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}: {value} of {max}'**
  String counterValueSemantics(String name, int value, int max);

  /// No description provided for @counterThresholdMark.
  ///
  /// In en, this message translates to:
  /// **'{at}+'**
  String counterThresholdMark(int at);

  /// No description provided for @counterActive.
  ///
  /// In en, this message translates to:
  /// **'Active: {labels}'**
  String counterActive(String labels);

  /// No description provided for @counterCounts.
  ///
  /// In en, this message translates to:
  /// **'Counts {sources}'**
  String counterCounts(String sources);

  /// No description provided for @counterSourceDamageTaken.
  ///
  /// In en, this message translates to:
  /// **'damage taken'**
  String get counterSourceDamageTaken;

  /// No description provided for @counterSourceDamageDealt.
  ///
  /// In en, this message translates to:
  /// **'damage dealt'**
  String get counterSourceDamageDealt;

  /// No description provided for @counterSourceDamagePrevented.
  ///
  /// In en, this message translates to:
  /// **'damage prevented'**
  String get counterSourceDamagePrevented;

  /// No description provided for @counterResets.
  ///
  /// In en, this message translates to:
  /// **'Resets: {when}'**
  String counterResets(String when);

  /// No description provided for @counterIdleRounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{after 1 round without events} other{after {count} rounds without events}}'**
  String counterIdleRounds(int count);

  /// No description provided for @counterUpdated.
  ///
  /// In en, this message translates to:
  /// **'Counter updated.'**
  String get counterUpdated;

  /// No description provided for @counterAddDealt.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} to {names}'**
  String counterAddDealt(int amount, String names);

  /// No description provided for @counterAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {names}.'**
  String counterAdded(String names);

  /// No description provided for @counterPreventedLabel.
  ///
  /// In en, this message translates to:
  /// **'Prevented'**
  String get counterPreventedLabel;

  /// No description provided for @counterPreventedAdd.
  ///
  /// In en, this message translates to:
  /// **'Add prevented'**
  String get counterPreventedAdd;

  /// No description provided for @companionTurn.
  ///
  /// In en, this message translates to:
  /// **'{turn, select, ownerTurn{Acts on your turn} beforeOrAfterOwner{Acts just before or after you, as you choose} other{{turn}}}'**
  String companionTurn(String turn);

  /// No description provided for @companionCommand.
  ///
  /// In en, this message translates to:
  /// **'{cost, select, none{Commanding it costs nothing} bonusAction{Commanding it costs a bonus action} ownerActionForReactionAttack{Your action or bonus action lets it attack with its reaction} other{{cost}}}'**
  String companionCommand(String cost);

  /// No description provided for @companionCommandOncePerTurn.
  ///
  /// In en, this message translates to:
  /// **'{command}, once per turn'**
  String companionCommandOncePerTurn(String command);

  /// No description provided for @companionWithoutOrders.
  ///
  /// In en, this message translates to:
  /// **'Without orders'**
  String get companionWithoutOrders;

  /// No description provided for @companionSharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared by all companions each round'**
  String get companionSharedTitle;

  /// No description provided for @companionSharedLeft.
  ///
  /// In en, this message translates to:
  /// **'{label}: {left} of {count}'**
  String companionSharedLeft(String label, int left, int count);

  /// No description provided for @companionSharedSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get companionSharedSpend;

  /// No description provided for @companionSpellChannel.
  ///
  /// In en, this message translates to:
  /// **'{excludeTouch, select, true{Your spells can be cast through it, except Touch range} other{Your spells can be cast through it}}'**
  String companionSpellChannel(String excludeTouch);

  /// No description provided for @spellsThroughCompanion.
  ///
  /// In en, this message translates to:
  /// **'Through {name}'**
  String spellsThroughCompanion(String name);

  /// No description provided for @sheetSummarySenses.
  ///
  /// In en, this message translates to:
  /// **'Senses'**
  String get sheetSummarySenses;

  /// No description provided for @sheetSummaryAttacksPerAction.
  ///
  /// In en, this message translates to:
  /// **'Attacks per action'**
  String get sheetSummaryAttacksPerAction;

  /// No description provided for @panelResultCounter.
  ///
  /// In en, this message translates to:
  /// **'{name}: +{value} (now {total}).'**
  String panelResultCounter(String name, int value, int total);

  /// No description provided for @counterActionFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get counterActionFree;

  /// No description provided for @counterActionUses.
  ///
  /// In en, this message translates to:
  /// **'{current}/{max} uses'**
  String counterActionUses(int current, int max);

  /// No description provided for @counterActionResult.
  ///
  /// In en, this message translates to:
  /// **'{name}: +{value} to {counter} ({total})'**
  String counterActionResult(String name, int value, String counter, int total);

  /// No description provided for @counterActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount} to {counter}'**
  String counterActionTooltip(String amount, String counter);

  /// No description provided for @catalogBeastNameWithUsage.
  ///
  /// In en, this message translates to:
  /// **'{name} ({usage})'**
  String catalogBeastNameWithUsage(String name, String usage);

  /// No description provided for @catalogBeastUsageRechargeRange.
  ///
  /// In en, this message translates to:
  /// **'Recharge {min}–{sides}'**
  String catalogBeastUsageRechargeRange(int min, int sides);

  /// No description provided for @catalogBeastUsageRechargeOn.
  ///
  /// In en, this message translates to:
  /// **'Recharge {value}'**
  String catalogBeastUsageRechargeOn(int value);

  /// No description provided for @catalogBeastUsagePerDay.
  ///
  /// In en, this message translates to:
  /// **'{max}/Day'**
  String catalogBeastUsagePerDay(int max);

  /// No description provided for @catalogBeastUsageShortRest.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{Recharges after a short or long rest} other{{max} uses, recharge after a short or long rest}}'**
  String catalogBeastUsageShortRest(int max);

  /// No description provided for @catalogBeastUsageLongRest.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{Recharges after a long rest} other{{max} uses, recharge after a long rest}}'**
  String catalogBeastUsageLongRest(int max);

  /// No description provided for @catalogBeastUsageOther.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{1 use ({recharge})} other{{max} uses ({recharge})}}'**
  String catalogBeastUsageOther(int max, String recharge);

  /// No description provided for @catalogOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get catalogOptionTitle;

  /// No description provided for @catalogOptionSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get catalogOptionSet;

  /// No description provided for @catalogOptionCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get catalogOptionCategory;

  /// No description provided for @catalogOptionPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get catalogOptionPrerequisites;

  /// No description provided for @catalogOptionTrigger.
  ///
  /// In en, this message translates to:
  /// **'Activates'**
  String get catalogOptionTrigger;

  /// No description provided for @catalogOptionRepeatable.
  ///
  /// In en, this message translates to:
  /// **'Can be chosen more than once.'**
  String get catalogOptionRepeatable;

  /// No description provided for @dnd5eNoticeNewDay.
  ///
  /// In en, this message translates to:
  /// **'A new day dawns'**
  String get dnd5eNoticeNewDay;

  /// No description provided for @dnd5eNoticeTurn.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String dnd5eNoticeTurn(String name);

  /// No description provided for @panelBoxesTitleDie.
  ///
  /// In en, this message translates to:
  /// **'{title} ({die})'**
  String panelBoxesTitleDie(String title, String die);

  /// No description provided for @panelBoxesSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}: {current} of {max} left'**
  String panelBoxesSemantics(String title, int current, int max);

  /// No description provided for @panelStateEndsOnTurn.
  ///
  /// In en, this message translates to:
  /// **'Ends when the turn passes'**
  String get panelStateEndsOnTurn;

  /// No description provided for @panelStateEndsOnEncounter.
  ///
  /// In en, this message translates to:
  /// **'Ends with the fight'**
  String get panelStateEndsOnEncounter;

  /// No description provided for @panelStateRounds.
  ///
  /// In en, this message translates to:
  /// **'{rounds} rounds'**
  String panelStateRounds(int rounds);

  /// No description provided for @panelTargetConcentration.
  ///
  /// In en, this message translates to:
  /// **'{label} · concentration'**
  String panelTargetConcentration(String label);

  /// No description provided for @panelTargetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get panelTargetRemove;

  /// No description provided for @panelTargetChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose target'**
  String get panelTargetChoose;

  /// No description provided for @panelTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is the target of {label}?'**
  String panelTargetTitle(String label);

  /// No description provided for @panelTargetFree.
  ///
  /// In en, this message translates to:
  /// **'Another creature'**
  String get panelTargetFree;

  /// No description provided for @panelTargetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get panelTargetConfirm;

  /// No description provided for @panelStoredRollUse.
  ///
  /// In en, this message translates to:
  /// **'Use the stored {value}'**
  String panelStoredRollUse(int value);

  /// No description provided for @panelStoredRollsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stored rolls left'**
  String get panelStoredRollsEmpty;

  /// No description provided for @panelStoredRollsPending.
  ///
  /// In en, this message translates to:
  /// **'Roll {die} after the rest and note the results in To do'**
  String panelStoredRollsPending(String die);

  /// No description provided for @panelCastFrom.
  ///
  /// In en, this message translates to:
  /// **'Your spells arrive at level {level}'**
  String panelCastFrom(int level);

  /// No description provided for @panelCastLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String panelCastLevel(int level);

  /// No description provided for @panelCastCost.
  ///
  /// In en, this message translates to:
  /// **'−{hitPoints} HP'**
  String panelCastCost(int hitPoints);

  /// No description provided for @panelCastSummary.
  ///
  /// In en, this message translates to:
  /// **'HP {hpFrom} → {hpTo} · uses {usesFrom} → {usesTo}'**
  String panelCastSummary(int hpFrom, int hpTo, int usesFrom, int usesTo);

  /// No description provided for @panelCastSpell.
  ///
  /// In en, this message translates to:
  /// **'Which spell? (optional)'**
  String get panelCastSpell;

  /// No description provided for @panelCastConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get panelCastConfirm;

  /// No description provided for @panelResultHitPointCast.
  ///
  /// In en, this message translates to:
  /// **'You cast paying {value} HP'**
  String panelResultHitPointCast(int value);

  /// No description provided for @panelResultStoredRoll.
  ///
  /// In en, this message translates to:
  /// **'Stored roll used: {value}'**
  String panelResultStoredRoll(int value);

  /// No description provided for @vitalsAdjust.
  ///
  /// In en, this message translates to:
  /// **'± HP'**
  String get vitalsAdjust;

  /// No description provided for @vitalsAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Change hit points'**
  String get vitalsAdjustTitle;

  /// No description provided for @vitalsAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'−7 or +5'**
  String get vitalsAdjustHint;

  /// No description provided for @vitalsAdjustApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get vitalsAdjustApply;
}

class _Dnd5eLocalizationsDelegate
    extends LocalizationsDelegate<Dnd5eLocalizations> {
  const _Dnd5eLocalizationsDelegate();

  @override
  Future<Dnd5eLocalizations> load(Locale locale) {
    return SynchronousFuture<Dnd5eLocalizations>(
      lookupDnd5eLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_Dnd5eLocalizationsDelegate old) => false;
}

Dnd5eLocalizations lookupDnd5eLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return Dnd5eLocalizationsEn();
    case 'es':
      return Dnd5eLocalizationsEs();
  }

  throw FlutterError(
    'Dnd5eLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
