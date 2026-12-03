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
