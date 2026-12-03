import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'core_localizations_en.dart';
import 'core_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of CoreLocalizations
/// returned by `CoreLocalizations.of(context)`.
///
/// Applications need to include `CoreLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/core_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: CoreLocalizations.localizationsDelegates,
///   supportedLocales: CoreLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the CoreLocalizations.supportedLocales
/// property.
abstract class CoreLocalizations {
  CoreLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static CoreLocalizations of(BuildContext context) {
    return Localizations.of<CoreLocalizations>(context, CoreLocalizations)!;
  }

  static const LocalizationsDelegate<CoreLocalizations> delegate = _CoreLocalizationsDelegate();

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

  /// No description provided for @emailValidatorRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailValidatorRequired;

  /// No description provided for @emailValidatorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailValidatorInvalid;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get loginWrongCredentials;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get loginForgotPassword;

  /// No description provided for @loginChangeServer.
  ///
  /// In en, this message translates to:
  /// **'Change server · {url}'**
  String loginChangeServer(String url);

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to reset your password.'**
  String get forgotPasswordIntro;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordConfirmation.
  ///
  /// In en, this message translates to:
  /// **'If the email exists, you will receive a link to reset your password.'**
  String get forgotPasswordConfirmation;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @createUserTitle.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get createUserTitle;

  /// No description provided for @createUserEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get createUserEmailLabel;

  /// No description provided for @createUserNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get createUserNameLabel;

  /// No description provided for @createUserNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get createUserNameRequired;

  /// No description provided for @createUserCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get createUserCancel;

  /// No description provided for @createUserSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createUserSubmit;

  /// No description provided for @serverPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverPageTitle;

  /// No description provided for @serverPageUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverPageUrlLabel;

  /// No description provided for @serverPageUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'IP or domain, with port if needed. Without a scheme, http:// is used.'**
  String get serverPageUrlHelper;

  /// No description provided for @serverPageUserCerts.
  ///
  /// In en, this message translates to:
  /// **'Recognized user certificates: {count}'**
  String serverPageUserCerts(int count);

  /// No description provided for @serverPageTest.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get serverPageTest;

  /// No description provided for @serverPageDiagnose.
  ///
  /// In en, this message translates to:
  /// **'Diagnose connection'**
  String get serverPageDiagnose;

  /// No description provided for @serverPageDiagnoseHint.
  ///
  /// In en, this message translates to:
  /// **'Checks the saved server, your session and the live connection.'**
  String get serverPageDiagnoseHint;

  /// No description provided for @serverPageConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name} v{version}'**
  String serverPageConnected(String name, String version);

  /// No description provided for @serverPageCaHint.
  ///
  /// In en, this message translates to:
  /// **'If your server uses its own CA, install it under Settings → Security → User credentials and reopen the app, or trust this certificate.'**
  String get serverPageCaHint;

  /// No description provided for @serverPageFingerprintLabel.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 fingerprint of the certificate:'**
  String get serverPageFingerprintLabel;

  /// No description provided for @serverPageTrustWarning.
  ///
  /// In en, this message translates to:
  /// **'Trust it only if it matches your server\'s fingerprint.'**
  String get serverPageTrustWarning;

  /// No description provided for @serverPageTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust this certificate'**
  String get serverPageTrust;

  /// No description provided for @serverPageSave.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get serverPageSave;

  /// No description provided for @serverPageRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent servers'**
  String get serverPageRecentTitle;

  /// No description provided for @serverPageRecentHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select; swipe to remove.'**
  String get serverPageRecentHint;

  /// No description provided for @serverProbeTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer in time. Check the address and that you are on the right network or VPN.'**
  String get serverProbeTimeout;

  /// No description provided for @serverProbeDns.
  ///
  /// In en, this message translates to:
  /// **'The server was not found. Check the name or IP address.'**
  String get serverProbeDns;

  /// No description provided for @serverProbeCertificateChanged.
  ///
  /// In en, this message translates to:
  /// **'The server certificate has changed and does not match the one you accepted.'**
  String get serverProbeCertificateChanged;

  /// No description provided for @serverProbeCertificateUntrusted.
  ///
  /// In en, this message translates to:
  /// **'The server certificate is not trusted.'**
  String get serverProbeCertificateUntrusted;

  /// No description provided for @serverProbeNotAServer.
  ///
  /// In en, this message translates to:
  /// **'This does not look like an OpenTRPG server.'**
  String get serverProbeNotAServer;

  /// No description provided for @serverProbeUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Check that it is on and that you are on the same network or VPN.'**
  String get serverProbeUnreachable;

  /// No description provided for @serverUrlEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the server address.'**
  String get serverUrlEmpty;

  /// No description provided for @serverUrlSpaces.
  ///
  /// In en, this message translates to:
  /// **'The address cannot contain spaces.'**
  String get serverUrlSpaces;

  /// No description provided for @serverUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'The address is not valid.'**
  String get serverUrlInvalid;

  /// No description provided for @serverUrlScheme.
  ///
  /// In en, this message translates to:
  /// **'Only http:// or https:// addresses are supported.'**
  String get serverUrlScheme;

  /// No description provided for @serverUrlUserInfo.
  ///
  /// In en, this message translates to:
  /// **'Do not include a user or password in the address.'**
  String get serverUrlUserInfo;

  /// No description provided for @serverUrlHost.
  ///
  /// In en, this message translates to:
  /// **'The server name or IP is not valid.'**
  String get serverUrlHost;

  /// No description provided for @serverUrlPort.
  ///
  /// In en, this message translates to:
  /// **'The port must be between 1 and 65535.'**
  String get serverUrlPort;

  /// No description provided for @contentVisibilityPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get contentVisibilityPlayers;

  /// No description provided for @contentVisibilityDmOnly.
  ///
  /// In en, this message translates to:
  /// **'DM only'**
  String get contentVisibilityDmOnly;

  /// No description provided for @compendiumSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the compendium'**
  String get compendiumSearchHint;

  /// No description provided for @compendiumSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get compendiumSearchClear;

  /// No description provided for @compendiumSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get compendiumSourceLabel;

  /// No description provided for @compendiumSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get compendiumSourceAll;

  /// No description provided for @compendiumCampaignOnly.
  ///
  /// In en, this message translates to:
  /// **'Only what the campaign enables'**
  String get compendiumCampaignOnly;

  /// No description provided for @apiErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server. Check your connection.'**
  String get apiErrorNetwork;

  /// No description provided for @apiErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Try again.'**
  String get apiErrorUnexpected;

  /// No description provided for @apiErrorServerNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'You have not set up the server yet.'**
  String get apiErrorServerNotConfigured;

  /// No description provided for @apiErrorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The data sent is not valid.'**
  String get apiErrorBadRequest;

  /// No description provided for @apiErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get apiErrorSessionExpired;

  /// No description provided for @apiErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get apiErrorForbidden;

  /// No description provided for @apiErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get apiErrorNotFound;

  /// No description provided for @apiErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'The operation conflicts with existing data.'**
  String get apiErrorConflict;

  /// No description provided for @apiErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again later.'**
  String get apiErrorServer;

  /// No description provided for @apiErrorCampaignBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The operation is not valid for this member.'**
  String get apiErrorCampaignBadRequest;

  /// No description provided for @apiErrorCampaignForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that in this campaign.'**
  String get apiErrorCampaignForbidden;

  /// No description provided for @apiErrorCampaignNotFound.
  ///
  /// In en, this message translates to:
  /// **'The campaign or the user does not exist, or you have no access.'**
  String get apiErrorCampaignNotFound;

  /// No description provided for @apiErrorCampaignConflict.
  ///
  /// In en, this message translates to:
  /// **'They are already a member of this campaign.'**
  String get apiErrorCampaignConflict;

  /// No description provided for @apiErrorCharacterBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The data sent is not valid for this character.'**
  String get apiErrorCharacterBadRequest;

  /// No description provided for @apiErrorCharacterForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that with this character.'**
  String get apiErrorCharacterForbidden;

  /// No description provided for @apiErrorCharacterNotFound.
  ///
  /// In en, this message translates to:
  /// **'The character or the request does not exist, or you have no access.'**
  String get apiErrorCharacterNotFound;

  /// No description provided for @apiErrorCharacterConflict.
  ///
  /// In en, this message translates to:
  /// **'The request is no longer pending.'**
  String get apiErrorCharacterConflict;

  /// No description provided for @apiErrorItemBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The operation is not valid for this item.'**
  String get apiErrorItemBadRequest;

  /// No description provided for @apiErrorForbiddenShort.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that.'**
  String get apiErrorForbiddenShort;

  /// No description provided for @apiErrorItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'The item, the shop or the character does not exist, or you have no access.'**
  String get apiErrorItemNotFound;

  /// No description provided for @apiErrorContentNotFound.
  ///
  /// In en, this message translates to:
  /// **'The content does not exist or you have no access.'**
  String get apiErrorContentNotFound;

  /// No description provided for @apiErrorContentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file exceeds the maximum allowed size.'**
  String get apiErrorContentTooLarge;

  /// No description provided for @networkKindWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get networkKindWifi;

  /// No description provided for @networkKindMobile.
  ///
  /// In en, this message translates to:
  /// **'mobile data'**
  String get networkKindMobile;

  /// No description provided for @networkKindEthernet.
  ///
  /// In en, this message translates to:
  /// **'Ethernet'**
  String get networkKindEthernet;

  /// No description provided for @networkKindVpn.
  ///
  /// In en, this message translates to:
  /// **'VPN'**
  String get networkKindVpn;

  /// No description provided for @networkKindOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get networkKindOther;

  /// No description provided for @networkNone.
  ///
  /// In en, this message translates to:
  /// **'no network'**
  String get networkNone;

  /// No description provided for @realtimeTooltipConnected.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get realtimeTooltipConnected;

  /// No description provided for @realtimeTooltipConnecting.
  ///
  /// In en, this message translates to:
  /// **'Realtime: connecting…'**
  String get realtimeTooltipConnecting;

  /// No description provided for @realtimeTooltipReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Realtime: reconnecting…'**
  String get realtimeTooltipReconnecting;

  /// No description provided for @realtimeTooltipDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Realtime: no connection to the server'**
  String get realtimeTooltipDisconnected;

  /// No description provided for @realtimeTooltipOffline.
  ///
  /// In en, this message translates to:
  /// **'Realtime: no network'**
  String get realtimeTooltipOffline;

  /// No description provided for @connectionBannerRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get connectionBannerRetry;

  /// No description provided for @connectionBannerReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get connectionBannerReconnecting;

  /// No description provided for @connectionBannerReconnectingIn.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting… ({seconds} s)'**
  String connectionBannerReconnectingIn(int seconds);

  /// No description provided for @connectionBannerOffline.
  ///
  /// In en, this message translates to:
  /// **'No live connection'**
  String get connectionBannerOffline;

  /// No description provided for @connectionBannerOfflineAge.
  ///
  /// In en, this message translates to:
  /// **'No live connection · data from {age}'**
  String connectionBannerOfflineAge(String age);

  /// No description provided for @diagnosticStepHealth.
  ///
  /// In en, this message translates to:
  /// **'API reachable'**
  String get diagnosticStepHealth;

  /// No description provided for @diagnosticStepSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get diagnosticStepSession;

  /// No description provided for @diagnosticStepNegotiate.
  ///
  /// In en, this message translates to:
  /// **'Hub negotiation'**
  String get diagnosticStepNegotiate;

  /// No description provided for @diagnosticStepHub.
  ///
  /// In en, this message translates to:
  /// **'Live connection'**
  String get diagnosticStepHub;

  /// No description provided for @diagnosticsSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get diagnosticsSkipped;

  /// No description provided for @diagnosticsSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to run steps 2-4'**
  String get diagnosticsSignInHint;

  /// No description provided for @diagnosticsProxyHint.
  ///
  /// In en, this message translates to:
  /// **'Your proxy does not forward Upgrade/Connection: it works, but slower.'**
  String get diagnosticsProxyHint;

  /// No description provided for @diagnosticsTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get diagnosticsTimeout;

  /// No description provided for @diagnosticsBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Invalid certificate'**
  String get diagnosticsBadCertificate;

  /// No description provided for @diagnosticsCouldNotConnect.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get diagnosticsCouldNotConnect;

  /// No description provided for @diagnosticsCauseHealthUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server is not reachable: check the address, the network or the VPN.'**
  String get diagnosticsCauseHealthUnreachable;

  /// No description provided for @diagnosticsCauseHealthNotApi.
  ///
  /// In en, this message translates to:
  /// **'Something answers, but it is not the API (or it is down): check the proxy and that the container is running.'**
  String get diagnosticsCauseHealthNotApi;

  /// No description provided for @diagnosticsCauseSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'The session expired: sign in again.'**
  String get diagnosticsCauseSessionExpired;

  /// No description provided for @diagnosticsCauseSessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'The API answers but does not validate the session: check the server logs.'**
  String get diagnosticsCauseSessionInvalid;

  /// No description provided for @diagnosticsCauseNegotiateToken.
  ///
  /// In en, this message translates to:
  /// **'The server rejects the token: sign in again.'**
  String get diagnosticsCauseNegotiateToken;

  /// No description provided for @diagnosticsCauseNegotiateRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many requests: wait a minute and try again.'**
  String get diagnosticsCauseNegotiateRateLimit;

  /// No description provided for @diagnosticsCauseNegotiateProxy.
  ///
  /// In en, this message translates to:
  /// **'The proxy does not forward /hubs/: add that route to the reverse proxy configuration.'**
  String get diagnosticsCauseNegotiateProxy;

  /// No description provided for @diagnosticsCauseNegotiateOther.
  ///
  /// In en, this message translates to:
  /// **'The hub does not answer as expected: check the proxy and the server logs.'**
  String get diagnosticsCauseNegotiateOther;

  /// No description provided for @diagnosticsCauseHub.
  ///
  /// In en, this message translates to:
  /// **'The hub negotiates but the connection cannot be opened: check that the proxy forwards Upgrade/Connection and does not cut long connections.'**
  String get diagnosticsCauseHub;

  /// No description provided for @diagnosticsNetworkLine.
  ///
  /// In en, this message translates to:
  /// **'Current network: {network}'**
  String diagnosticsNetworkLine(String network);

  /// No description provided for @diagnosticsResolveFailed.
  ///
  /// In en, this message translates to:
  /// **'{host} → could not resolve ({error})'**
  String diagnosticsResolveFailed(String host, String error);

  /// No description provided for @diagnosticsNoAddresses.
  ///
  /// In en, this message translates to:
  /// **'no addresses'**
  String get diagnosticsNoAddresses;

  /// No description provided for @diagnosticsResolved.
  ///
  /// In en, this message translates to:
  /// **'{host} → {addresses}'**
  String diagnosticsResolved(String host, String addresses);

  /// No description provided for @diagnosticsPrivateIpHint.
  ///
  /// In en, this message translates to:
  /// **'On mobile data the server resolves to a private IP: it cannot be reached outside your network. Check the DNS (it must give the public IP away from home).'**
  String get diagnosticsPrivateIpHint;

  /// No description provided for @diagnosticsNotApi.
  ///
  /// In en, this message translates to:
  /// **'The API does not answer: {response}'**
  String diagnosticsNotApi(String response);

  /// No description provided for @diagnosticsSessionValid.
  ///
  /// In en, this message translates to:
  /// **'Valid session ({name})'**
  String diagnosticsSessionValid(String name);

  /// No description provided for @diagnosticsInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid response ({reason}): {response}'**
  String diagnosticsInvalidResponse(String reason, String response);

  /// No description provided for @diagnosticsNotJson.
  ///
  /// In en, this message translates to:
  /// **'not JSON: {message}'**
  String diagnosticsNotJson(String message);

  /// No description provided for @diagnosticsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'empty body'**
  String get diagnosticsEmptyBody;

  /// No description provided for @diagnosticsNoContentType.
  ///
  /// In en, this message translates to:
  /// **'no content-type'**
  String get diagnosticsNoContentType;

  /// No description provided for @diagnosticsNoTransports.
  ///
  /// In en, this message translates to:
  /// **'Response without availableTransports'**
  String get diagnosticsNoTransports;

  /// No description provided for @diagnosticsTransports.
  ///
  /// In en, this message translates to:
  /// **'HTTP {status} · transports: {names}'**
  String diagnosticsTransports(int status, String names);
}

class _CoreLocalizationsDelegate extends LocalizationsDelegate<CoreLocalizations> {
  const _CoreLocalizationsDelegate();

  @override
  Future<CoreLocalizations> load(Locale locale) {
    return SynchronousFuture<CoreLocalizations>(lookupCoreLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_CoreLocalizationsDelegate old) => false;
}

CoreLocalizations lookupCoreLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return CoreLocalizationsEn();
    case 'es':
      return CoreLocalizationsEs();
  }

  throw FlutterError(
    'CoreLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
