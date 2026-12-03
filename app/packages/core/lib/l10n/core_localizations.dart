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

  static CoreLocalizations? of(BuildContext context) {
    return Localizations.of<CoreLocalizations>(context, CoreLocalizations);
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

  /// No description provided for @characterStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get characterStatusDraft;

  /// No description provided for @characterStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get characterStatusActive;

  /// No description provided for @changeRequestTypeActivate.
  ///
  /// In en, this message translates to:
  /// **'Activation'**
  String get changeRequestTypeActivate;

  /// No description provided for @changeRequestTypeEditSheet.
  ///
  /// In en, this message translates to:
  /// **'Sheet edit'**
  String get changeRequestTypeEditSheet;

  /// No description provided for @changeRequestTypeAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get changeRequestTypeAddItem;

  /// No description provided for @changeRequestTypeRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get changeRequestTypeRemoveItem;

  /// No description provided for @changeRequestTypeCustomItem.
  ///
  /// In en, this message translates to:
  /// **'Custom item'**
  String get changeRequestTypeCustomItem;

  /// No description provided for @changeRequestTypeAdjustMoney.
  ///
  /// In en, this message translates to:
  /// **'Money adjustment'**
  String get changeRequestTypeAdjustMoney;

  /// No description provided for @changeRequestTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get changeRequestTypeOther;

  /// No description provided for @changeRequestTypeCompanion.
  ///
  /// In en, this message translates to:
  /// **'Animal companion'**
  String get changeRequestTypeCompanion;

  /// No description provided for @changeRequestTypeItemEnhancement.
  ///
  /// In en, this message translates to:
  /// **'Item enhancement'**
  String get changeRequestTypeItemEnhancement;

  /// No description provided for @changeRequestTypeRetrainChoice.
  ///
  /// In en, this message translates to:
  /// **'Enhancement or feat change'**
  String get changeRequestTypeRetrainChoice;

  /// No description provided for @changeRequestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get changeRequestStatusPending;

  /// No description provided for @changeRequestStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get changeRequestStatusApproved;

  /// No description provided for @changeRequestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get changeRequestStatusRejected;

  /// No description provided for @changeRequestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get changeRequestStatusCancelled;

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

  /// No description provided for @changeSummaryMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String changeSummaryMore(int count);

  /// No description provided for @changeSummaryAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add {name}{quantity}'**
  String changeSummaryAddItem(String name, String quantity);

  /// No description provided for @changeSummaryRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}{quantity}'**
  String changeSummaryRemoveItem(String name, String quantity);

  /// No description provided for @changeSummaryReceive.
  ///
  /// In en, this message translates to:
  /// **'Receives {amount}'**
  String changeSummaryReceive(String amount);

  /// No description provided for @changeSummaryGive.
  ///
  /// In en, this message translates to:
  /// **'Hands over {amount}'**
  String changeSummaryGive(String amount);

  /// No description provided for @changeSummaryActivate.
  ///
  /// In en, this message translates to:
  /// **'Goes from draft to active'**
  String get changeSummaryActivate;

  /// No description provided for @userRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get userRoleAdmin;

  /// No description provided for @userRoleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userRoleUser;

  /// No description provided for @imageUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploading file'**
  String get imageUploadTitle;

  /// No description provided for @updateOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download.'**
  String get updateOpenFailed;

  /// No description provided for @updateVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String updateVersion(String version);

  /// No description provided for @updateVersionSize.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {size}'**
  String updateVersionSize(String version, String size);

  /// No description provided for @updateTitleInstalled.
  ///
  /// In en, this message translates to:
  /// **'Update installed'**
  String get updateTitleInstalled;

  /// No description provided for @updateTitleAvailable.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateTitleAvailable;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'The new version has replaced this one. Restart to use it.'**
  String get updateReady;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent} %'**
  String updateDownloading(int percent);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not install. Try again or download it from GitHub.'**
  String get updateFailed;

  /// No description provided for @updateKeepInBackground.
  ///
  /// In en, this message translates to:
  /// **'Continue in background'**
  String get updateKeepInBackground;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateRestartNow.
  ///
  /// In en, this message translates to:
  /// **'Restart now'**
  String get updateRestartNow;

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updateInstall;

  /// No description provided for @updateViewOnGithub.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get updateViewOnGithub;

  /// No description provided for @updateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownload;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version.'**
  String get updateUpToDate;

  /// No description provided for @updateCannotCheck.
  ///
  /// In en, this message translates to:
  /// **'The installed version cannot be checked.'**
  String get updateCannotCheck;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach GitHub.'**
  String get updateCheckFailed;

  /// No description provided for @updateTilesNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify about new versions'**
  String get updateTilesNotifyTitle;

  /// No description provided for @updateTilesNotifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checks GitHub when the app opens, once a day'**
  String get updateTilesNotifySubtitle;

  /// No description provided for @updateTilesInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install updates automatically'**
  String get updateTilesInstallTitle;

  /// No description provided for @updateTilesInstallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads the new version and installs it without asking'**
  String get updateTilesInstallSubtitle;

  /// No description provided for @updateTilesCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateTilesCheckTitle;

  /// No description provided for @updateTilesCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checks GitHub now'**
  String get updateTilesCheckSubtitle;

  /// No description provided for @rollHistoryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the rolls. Retry'**
  String get rollHistoryLoadFailed;

  /// No description provided for @rollHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody has rolled yet. Rolls made from character sheets appear here.'**
  String get rollHistoryEmpty;

  /// No description provided for @dmFeedHitPoints.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after} / {max} HP ({delta})'**
  String dmFeedHitPoints(int before, int after, int max, String delta);

  /// No description provided for @attributionPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get attributionPageTitle;

  /// No description provided for @attributionPageRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get attributionPageRules;

  /// No description provided for @attributionPageFonts.
  ///
  /// In en, this message translates to:
  /// **'Typefaces'**
  String get attributionPageFonts;

  /// No description provided for @attributionPageFontsText.
  ///
  /// In en, this message translates to:
  /// **'Almendra, Cinzel, IM Fell English, Source Sans 3, Atkinson Hyperlegible Next and Lora are distributed under the SIL Open Font License 1.1.'**
  String get attributionPageFontsText;

  /// No description provided for @attributionPageLicense.
  ///
  /// In en, this message translates to:
  /// **'{font} license'**
  String attributionPageLicense(String font);

  /// No description provided for @attributionPageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the text.'**
  String get attributionPageLoadFailed;

  /// No description provided for @appShellCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get appShellCampaigns;

  /// No description provided for @appShellCompendium.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get appShellCompendium;

  /// No description provided for @appShellDice.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get appShellDice;

  /// No description provided for @appShellLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get appShellLibrary;

  /// No description provided for @appShellProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get appShellProfile;

  /// No description provided for @editNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editNameTitle;

  /// No description provided for @editNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get editNameLabel;

  /// No description provided for @editNameRequired.
  ///
  /// In en, this message translates to:
  /// **'The name cannot be empty.'**
  String get editNameRequired;

  /// No description provided for @editNameCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get editNameCancel;

  /// No description provided for @editNameSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editNameSave;

  /// No description provided for @homeImportCampaign.
  ///
  /// In en, this message translates to:
  /// **'Import campaign'**
  String get homeImportCampaign;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated.'**
  String get profileNameUpdated;

  /// No description provided for @profileNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'The name is not valid.'**
  String get profileNameInvalid;

  /// No description provided for @profileNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'You will receive campaign emails.'**
  String get profileNotificationsOn;

  /// No description provided for @profileNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'You will not receive campaign emails.'**
  String get profileNotificationsOff;

  /// No description provided for @profileClearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get profileClearCacheTitle;

  /// No description provided for @profileClearCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Data saved for offline use and downloaded images will be deleted. Downloaded library PDFs are kept.'**
  String get profileClearCacheMessage;

  /// No description provided for @profileClearCacheConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get profileClearCacheConfirm;

  /// No description provided for @profileCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared.'**
  String get profileCacheCleared;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @profileEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get profileEditName;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Receive emails'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notices about your campaigns’ sessions'**
  String get profileNotificationsSubtitle;

  /// No description provided for @profileSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get profileSectionApp;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Palette, dark mode and fonts'**
  String get profileAppearanceSubtitle;

  /// No description provided for @profileServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get profileServer;

  /// No description provided for @profileSectionAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get profileSectionAdmin;

  /// No description provided for @profileAdminUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get profileAdminUsers;

  /// No description provided for @profileAdminContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get profileAdminContent;

  /// No description provided for @profileAdminContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Content packs and app versions'**
  String get profileAdminContentSubtitle;

  /// No description provided for @profileSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileSectionAbout;

  /// No description provided for @profileAttributions.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get profileAttributions;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileLogout;

  /// No description provided for @profileServerChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the server…'**
  String get profileServerChecking;

  /// No description provided for @profileServerConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name} v{version}'**
  String profileServerConnected(String name, String version);

  /// No description provided for @profileServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the server.'**
  String get profileServerUnreachable;

  /// No description provided for @profileServerRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get profileServerRetry;

  /// No description provided for @contentPacksSaved.
  ///
  /// In en, this message translates to:
  /// **'Campaign packs saved.'**
  String get contentPacksSaved;

  /// No description provided for @contentPacksTitleEditable.
  ///
  /// In en, this message translates to:
  /// **'Content and rules'**
  String get contentPacksTitleEditable;

  /// No description provided for @contentPacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Content packs'**
  String get contentPacksTitle;

  /// No description provided for @contentPacksIntroEditable.
  ///
  /// In en, this message translates to:
  /// **'Choose which packs the campaign uses. The wizard, level up, shops and the campaign compendium only offer their content.'**
  String get contentPacksIntroEditable;

  /// No description provided for @contentPacksIntro.
  ///
  /// In en, this message translates to:
  /// **'Packs the campaign uses. Only the owner or a DM can change them.'**
  String get contentPacksIntro;

  /// No description provided for @contentPacksRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get contentPacksRetry;

  /// No description provided for @contentPacksCompendium.
  ///
  /// In en, this message translates to:
  /// **'View the campaign compendium'**
  String get contentPacksCompendium;

  /// No description provided for @contentPacksRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {names}'**
  String contentPacksRequires(String names);

  /// No description provided for @contentPacksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No packs imported on the server: only the base content.'**
  String get contentPacksEmpty;

  /// No description provided for @contentPacksQuoted.
  ///
  /// In en, this message translates to:
  /// **'“{name}”'**
  String contentPacksQuoted(String name);

  /// No description provided for @contentPacksMissing.
  ///
  /// In en, this message translates to:
  /// **'{pack} requires {required}: enable it too.'**
  String contentPacksMissing(String pack, String required);

  /// No description provided for @contentPacksDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get contentPacksDiscard;

  /// No description provided for @contentPacksSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get contentPacksSave;

  /// No description provided for @contentPacksVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String contentPacksVersion(String version);

  /// No description provided for @contentPacksAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get contentPacksAlwaysOn;

  /// No description provided for @contentPacksOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get contentPacksOn;

  /// No description provided for @contentPacksOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get contentPacksOff;

  /// No description provided for @contentPacksEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get contentPacksEnable;

  /// No description provided for @contentPacksBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get contentPacksBase;

  /// No description provided for @contentSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get contentSetupTitle;

  /// No description provided for @contentSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the content and rules of the campaign. You can change them any time in Settings.'**
  String get contentSetupIntro;

  /// No description provided for @contentSetupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to the campaign'**
  String get contentSetupContinue;

  /// No description provided for @contentPacksErrorMissingRequirement.
  ///
  /// In en, this message translates to:
  /// **'A pack needs another one that is not enabled.'**
  String get contentPacksErrorMissingRequirement;

  /// No description provided for @contentPacksErrorUnknownPack.
  ///
  /// In en, this message translates to:
  /// **'One of the packs no longer exists.'**
  String get contentPacksErrorUnknownPack;

  /// No description provided for @contentPacksErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'The pack selection is not valid.'**
  String get contentPacksErrorInvalid;

  /// No description provided for @contentPacksErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the owner or a DM can change the campaign packs.'**
  String get contentPacksErrorForbidden;

  /// No description provided for @contentPacksErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The campaign does not exist or you have no access.'**
  String get contentPacksErrorNotFound;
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
