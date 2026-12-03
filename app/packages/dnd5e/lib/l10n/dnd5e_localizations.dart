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
  Dnd5eLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Dnd5eLocalizations? of(BuildContext context) {
    return Localizations.of<Dnd5eLocalizations>(context, Dnd5eLocalizations);
  }

  static const LocalizationsDelegate<Dnd5eLocalizations> delegate = _Dnd5eLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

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
  /// **'There are no active characters in the campaign.'**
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

  /// No description provided for @campaignRulesStarterFeatsOn.
  ///
  /// In en, this message translates to:
  /// **'Starter feats enabled.'**
  String get campaignRulesStarterFeatsOn;

  /// No description provided for @campaignRulesStarterFeatsOff.
  ///
  /// In en, this message translates to:
  /// **'Starter feats disabled.'**
  String get campaignRulesStarterFeatsOff;

  /// No description provided for @campaignRulesForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or a DM can change the campaign rules.'**
  String get campaignRulesForbidden;

  /// No description provided for @campaignRulesStarterFeats.
  ///
  /// In en, this message translates to:
  /// **'Starter feats'**
  String get campaignRulesStarterFeats;

  /// No description provided for @campaignRulesStarterFeatsHint.
  ///
  /// In en, this message translates to:
  /// **'When a character is created, offers to choose a starter feat from the active packs (optional, level 1 only).'**
  String get campaignRulesStarterFeatsHint;

  /// No description provided for @levelUpCardTitle.
  ///
  /// In en, this message translates to:
  /// **'You can go up to level {level}!'**
  String levelUpCardTitle(String level);

  /// No description provided for @levelUpCardGranted.
  ///
  /// In en, this message translates to:
  /// **'The DM has granted you a level.'**
  String get levelUpCardGranted;

  /// No description provided for @levelUpCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get levelUpCardOpen;

  /// No description provided for @partyWhoAll.
  ///
  /// In en, this message translates to:
  /// **'the whole party'**
  String get partyWhoAll;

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
  /// **'{count, plural, =0{Everyone has an initiative.} =1{The initiative of one player is missing: write the roll on their row.} other{The initiatives of {count} players are missing: write their rolls on their rows.}}'**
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
  /// **'Rolls it for monsters and NPCs ({shortcut}); the players write theirs on their row'**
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

  /// No description provided for @encounterAddNpc.
  ///
  /// In en, this message translates to:
  /// **'+ NPC'**
  String get encounterAddNpc;

  /// No description provided for @encounterAddCharacter.
  ///
  /// In en, this message translates to:
  /// **'+ Character'**
  String get encounterAddCharacter;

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
  /// **'rolls it for monsters and NPCs; the players write theirs on their row.'**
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
  /// **'+ Monster, + NPC, + Character'**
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

  /// No description provided for @combatantSheetFeet.
  ///
  /// In en, this message translates to:
  /// **'{speed} ft'**
  String combatantSheetFeet(int speed);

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
  /// **'Search by name or type'**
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
  /// **'{type} · CR {rating} · AC {armorClass} · {hitPoints} HP'**
  String addCreatureSubtitle(String type, String rating, int armorClass, int hitPoints);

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

  /// No description provided for @addCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, npc{Add NPC} other{Add character}}'**
  String addCharacterTitle(String kind);

  /// No description provided for @addCharacterLoadError.
  ///
  /// In en, this message translates to:
  /// **'The party could not be loaded.'**
  String get addCharacterLoadError;

  /// No description provided for @addCharacterEmpty.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, npc{No active NPCs are left outside the combat. NPCs are the characters of the campaign without a player.} other{All the active characters are already in the combat.}}'**
  String addCharacterEmpty(String kind);

  /// No description provided for @addCharacterNpcLevel.
  ///
  /// In en, this message translates to:
  /// **'NPC · Level {level}'**
  String addCharacterNpcLevel(int level);

  /// No description provided for @addCharacterPlayerLevel.
  ///
  /// In en, this message translates to:
  /// **'{player} · Level {level}'**
  String addCharacterPlayerLevel(String player, int level);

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
}

class _Dnd5eLocalizationsDelegate extends LocalizationsDelegate<Dnd5eLocalizations> {
  const _Dnd5eLocalizationsDelegate();

  @override
  Future<Dnd5eLocalizations> load(Locale locale) {
    return SynchronousFuture<Dnd5eLocalizations>(lookupDnd5eLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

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
