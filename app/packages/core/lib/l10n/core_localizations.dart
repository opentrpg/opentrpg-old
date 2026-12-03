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

  /// No description provided for @serverPageLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live connection'**
  String get serverPageLiveTitle;

  /// No description provided for @serverPageLiveConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get serverPageLiveConnected;

  /// No description provided for @serverPageLiveReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get serverPageLiveReconnecting;

  /// No description provided for @serverPageLiveOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get serverPageLiveOffline;

  /// No description provided for @serverPageLiveIdle.
  ///
  /// In en, this message translates to:
  /// **'It connects when you open a campaign'**
  String get serverPageLiveIdle;

  /// No description provided for @serverPageLiveLastConnected.
  ///
  /// In en, this message translates to:
  /// **'Last connected {age}'**
  String serverPageLiveLastConnected(String age);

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
  /// **'{gm} only'**
  String contentVisibilityDmOnly(String gm);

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

  /// No description provided for @connectionBannerReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Offline · read only'**
  String get connectionBannerReadOnly;

  /// No description provided for @sessionEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session ended'**
  String get sessionEndedTitle;

  /// No description provided for @sessionEndedBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to keep playing. What you see is not lost.'**
  String get sessionEndedBody;

  /// No description provided for @sessionEndedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get sessionEndedSignIn;

  /// No description provided for @sessionEndedViewOffline.
  ///
  /// In en, this message translates to:
  /// **'View offline'**
  String get sessionEndedViewOffline;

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

  /// No description provided for @diagnosticsLiveTransport.
  ///
  /// In en, this message translates to:
  /// **'In use by the campaign: {transport}'**
  String diagnosticsLiveTransport(String transport);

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

  /// No description provided for @updateDownloadIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete download: {received} of {expected} bytes.'**
  String updateDownloadIncomplete(int received, int expected);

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
  /// **'Packs'**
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
  /// **'Choose which packs the campaign uses. Character creation and advancement, shops and the campaign compendium only offer their content.'**
  String get contentPacksIntroEditable;

  /// No description provided for @contentPacksIntro.
  ///
  /// In en, this message translates to:
  /// **'Packs the campaign uses. Only the owner or a {gm} can change them.'**
  String contentPacksIntro(String gm);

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

  /// No description provided for @contentPacksTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation · {language}'**
  String contentPacksTranslation(String language);

  /// No description provided for @contentPacksTranslates.
  ///
  /// In en, this message translates to:
  /// **'Translates: {names}'**
  String contentPacksTranslates(String names);

  /// No description provided for @contentSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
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
  /// **'Only the owner or a {gm} can change the campaign packs.'**
  String contentPacksErrorForbidden(String gm);

  /// No description provided for @contentPacksErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The campaign does not exist or you have no access.'**
  String get contentPacksErrorNotFound;

  /// No description provided for @unsupportedSystemNotice.
  ///
  /// In en, this message translates to:
  /// **'This app does not include the system {systemId}.'**
  String unsupportedSystemNotice(String systemId);

  /// No description provided for @unsupportedSystemSheetTab.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get unsupportedSystemSheetTab;

  /// No description provided for @unsupportedSystemWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get unsupportedSystemWeight;

  /// No description provided for @unsupportedSystemMoneyUnit.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unsupportedSystemMoneyUnit;

  /// No description provided for @systemTermGameMaster.
  ///
  /// In en, this message translates to:
  /// **'Game Master'**
  String get systemTermGameMaster;

  /// No description provided for @systemTermGameMasterShort.
  ///
  /// In en, this message translates to:
  /// **'GM'**
  String get systemTermGameMasterShort;

  /// No description provided for @systemTermCurrency.
  ///
  /// In en, this message translates to:
  /// **'money'**
  String get systemTermCurrency;

  /// No description provided for @systemTermCurrencyCapitalized.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get systemTermCurrencyCapitalized;

  /// No description provided for @contentPackCountItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String contentPackCountItems(int count);

  /// No description provided for @contentPackCountCreatures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 creature} other{{count} creatures}}'**
  String contentPackCountCreatures(int count);

  /// No description provided for @contentPackCountRules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rule} other{{count} rules}}'**
  String contentPackCountRules(int count);

  /// No description provided for @contentPackCountReference.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 glossary entry} other{{count} glossary entries}}'**
  String contentPackCountReference(int count);

  /// No description provided for @mapsPinIconPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get mapsPinIconPlace;

  /// No description provided for @mapsPinIconCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get mapsPinIconCity;

  /// No description provided for @mapsPinIconDungeon.
  ///
  /// In en, this message translates to:
  /// **'Dungeon'**
  String get mapsPinIconDungeon;

  /// No description provided for @mapsPinIconQuest.
  ///
  /// In en, this message translates to:
  /// **'Quest'**
  String get mapsPinIconQuest;

  /// No description provided for @mapsPinIconNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get mapsPinIconNpc;

  /// No description provided for @mapsPinIconDanger.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get mapsPinIconDanger;

  /// No description provided for @mapsPinIconCustom.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mapsPinIconCustom;

  /// No description provided for @mapsPinNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New pin'**
  String get mapsPinNewTitle;

  /// No description provided for @mapsPinAdded.
  ///
  /// In en, this message translates to:
  /// **'Pin added.'**
  String get mapsPinAdded;

  /// No description provided for @mapsPinEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit pin'**
  String get mapsPinEditTitle;

  /// No description provided for @mapsPinUpdated.
  ///
  /// In en, this message translates to:
  /// **'Pin updated.'**
  String get mapsPinUpdated;

  /// No description provided for @mapsPinDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete pin'**
  String get mapsPinDeleteTitle;

  /// No description provided for @mapsPinDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"?'**
  String mapsPinDeleteMessage(String title);

  /// No description provided for @mapsPinDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mapsPinDeleteConfirm;

  /// No description provided for @mapsPinDeleted.
  ///
  /// In en, this message translates to:
  /// **'Pin deleted.'**
  String get mapsPinDeleted;

  /// No description provided for @mapsPinMissingEntry.
  ///
  /// In en, this message translates to:
  /// **'There is no entry \"{slug}\".'**
  String mapsPinMissingEntry(String slug);

  /// No description provided for @mapsPinSheetNoNote.
  ///
  /// In en, this message translates to:
  /// **'No note.'**
  String get mapsPinSheetNoNote;

  /// No description provided for @mapsPinSheetLoreLink.
  ///
  /// In en, this message translates to:
  /// **'View lore entry'**
  String get mapsPinSheetLoreLink;

  /// No description provided for @mapsPinSheetLoreLinkTitled.
  ///
  /// In en, this message translates to:
  /// **'View \"{title}\"'**
  String mapsPinSheetLoreLinkTitled(String title);

  /// No description provided for @mapsPinSheetOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get mapsPinSheetOpenMap;

  /// No description provided for @mapsPinSheetEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get mapsPinSheetEdit;

  /// No description provided for @mapsPinSheetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mapsPinSheetDelete;

  /// No description provided for @mapsPinFormTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get mapsPinFormTitleLabel;

  /// No description provided for @mapsPinFormTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get mapsPinFormTitleRequired;

  /// No description provided for @mapsPinFormNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (markdown)'**
  String get mapsPinFormNoteLabel;

  /// No description provided for @mapsPinFormIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get mapsPinFormIcon;

  /// No description provided for @mapsPinFormColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get mapsPinFormColor;

  /// No description provided for @mapsPinFormLoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Lore entry'**
  String get mapsPinFormLoreLabel;

  /// No description provided for @mapsPinFormNoLore.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mapsPinFormNoLore;

  /// No description provided for @mapsPinFormLinkedMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Leads to map'**
  String get mapsPinFormLinkedMapLabel;

  /// No description provided for @mapsPinFormNoMap.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mapsPinFormNoMap;

  /// No description provided for @mapsPinFormVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get mapsPinFormVisibility;

  /// No description provided for @mapsPinFormCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mapsPinFormCancel;

  /// No description provided for @mapsPinFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mapsPinFormSave;

  /// No description provided for @mapsTabNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New map'**
  String get mapsTabNewTitle;

  /// No description provided for @mapsTabCreated.
  ///
  /// In en, this message translates to:
  /// **'Map created.'**
  String get mapsTabCreated;

  /// No description provided for @mapsTabEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit map'**
  String get mapsTabEditTitle;

  /// No description provided for @mapsTabUpdated.
  ///
  /// In en, this message translates to:
  /// **'Map updated.'**
  String get mapsTabUpdated;

  /// No description provided for @mapsTabDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete map'**
  String get mapsTabDeleteTitle;

  /// No description provided for @mapsTabDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\" and all its pins?'**
  String mapsTabDeleteMessage(String name);

  /// No description provided for @mapsTabDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mapsTabDeleteConfirm;

  /// No description provided for @mapsTabDeleted.
  ///
  /// In en, this message translates to:
  /// **'Map deleted.'**
  String get mapsTabDeleted;

  /// No description provided for @mapsTabUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload map'**
  String get mapsTabUpload;

  /// No description provided for @mapsTabEmptyDm.
  ///
  /// In en, this message translates to:
  /// **'There are no maps in this campaign yet'**
  String get mapsTabEmptyDm;

  /// No description provided for @mapsTabEmptyPlayer.
  ///
  /// In en, this message translates to:
  /// **'The {gm} has not published any maps yet'**
  String mapsTabEmptyPlayer(String gm);

  /// No description provided for @mapsTabMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get mapsTabMenuEdit;

  /// No description provided for @mapsTabMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mapsTabMenuDelete;

  /// No description provided for @mapsFormNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get mapsFormNameLabel;

  /// No description provided for @mapsFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get mapsFormNameRequired;

  /// No description provided for @mapsFormVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get mapsFormVisibility;

  /// No description provided for @mapsFormCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mapsFormCancel;

  /// No description provided for @mapsFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mapsFormSave;

  /// No description provided for @mapsFormStartCovered.
  ///
  /// In en, this message translates to:
  /// **'Start covered'**
  String get mapsFormStartCovered;

  /// No description provided for @mapsFormStartCoveredHint.
  ///
  /// In en, this message translates to:
  /// **'Players see nothing until you reveal parts of it.'**
  String get mapsFormStartCoveredHint;

  /// No description provided for @mapsFogShapeRectangle.
  ///
  /// In en, this message translates to:
  /// **'Rectangle'**
  String get mapsFogShapeRectangle;

  /// No description provided for @mapsFogShapeBrush.
  ///
  /// In en, this message translates to:
  /// **'Brush'**
  String get mapsFogShapeBrush;

  /// No description provided for @mapsFogCoverAll.
  ///
  /// In en, this message translates to:
  /// **'Cover all'**
  String get mapsFogCoverAll;

  /// No description provided for @mapsTableLoadError.
  ///
  /// In en, this message translates to:
  /// **'The maps could not be loaded'**
  String get mapsTableLoadError;

  /// No description provided for @mapsTableRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get mapsTableRetry;

  /// No description provided for @mapsTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Combat and map'**
  String get mapsTableTitle;

  /// No description provided for @mapsTableNoMaps.
  ///
  /// In en, this message translates to:
  /// **'There are no maps yet'**
  String get mapsTableNoMaps;

  /// No description provided for @mapsTableNoMapsMessage.
  ///
  /// In en, this message translates to:
  /// **'The table shows a campaign map and takes it to the TV or the projector. Upload one in Maps.'**
  String get mapsTableNoMapsMessage;

  /// No description provided for @mapsTableGoMaps.
  ///
  /// In en, this message translates to:
  /// **'Go to Maps'**
  String get mapsTableGoMaps;

  /// No description provided for @mapsToolMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get mapsToolMove;

  /// No description provided for @mapsToolPin.
  ///
  /// In en, this message translates to:
  /// **'New point'**
  String get mapsToolPin;

  /// No description provided for @mapsToolReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get mapsToolReveal;

  /// No description provided for @mapsToolCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get mapsToolCover;

  /// No description provided for @mapsShortcutMove.
  ///
  /// In en, this message translates to:
  /// **'Move: drag the map or a point'**
  String get mapsShortcutMove;

  /// No description provided for @mapsShortcutNewPin.
  ///
  /// In en, this message translates to:
  /// **'New point: click where it goes'**
  String get mapsShortcutNewPin;

  /// No description provided for @mapsShortcutReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal: drag a rectangle or paint to remove the fog'**
  String get mapsShortcutReveal;

  /// No description provided for @mapsShortcutCover.
  ///
  /// In en, this message translates to:
  /// **'Cover: drag a rectangle or paint to add fog'**
  String get mapsShortcutCover;

  /// No description provided for @mapsShortcutUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last fog change'**
  String get mapsShortcutUndo;

  /// No description provided for @mapsShortcutBrushSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller brush'**
  String get mapsShortcutBrushSmaller;

  /// No description provided for @mapsShortcutBrushBigger.
  ///
  /// In en, this message translates to:
  /// **'Bigger brush'**
  String get mapsShortcutBrushBigger;

  /// No description provided for @mapsShortcutViewAsPlayers.
  ///
  /// In en, this message translates to:
  /// **'View as players'**
  String get mapsShortcutViewAsPlayers;

  /// No description provided for @mapsShortcutBringToTable.
  ///
  /// In en, this message translates to:
  /// **'Bring what you see to the table'**
  String get mapsShortcutBringToTable;

  /// No description provided for @mapsShortcutPauseTable.
  ///
  /// In en, this message translates to:
  /// **'Pause the table or show it again'**
  String get mapsShortcutPauseTable;

  /// No description provided for @mapsShortcutHelp.
  ///
  /// In en, this message translates to:
  /// **'This sheet of shortcuts'**
  String get mapsShortcutHelp;

  /// No description provided for @mapsShortcutGroupTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get mapsShortcutGroupTools;

  /// No description provided for @mapsShortcutGroupFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get mapsShortcutGroupFog;

  /// No description provided for @mapsShortcutGroupTable.
  ///
  /// In en, this message translates to:
  /// **'The table'**
  String get mapsShortcutGroupTable;

  /// No description provided for @mapsShortcutGroupHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get mapsShortcutGroupHelp;

  /// No description provided for @mapsShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get mapsShortcutsTitle;

  /// No description provided for @mapsShortcutsTitleWithHints.
  ///
  /// In en, this message translates to:
  /// **'Table tools'**
  String get mapsShortcutsTitleWithHints;

  /// No description provided for @mapsShortcutsTypingNote.
  ///
  /// In en, this message translates to:
  /// **'Single-letter keys do nothing while you type in a field.'**
  String get mapsShortcutsTypingNote;

  /// No description provided for @mapsShortcutsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get mapsShortcutsClose;

  /// No description provided for @mapsShortcutHelpKeys.
  ///
  /// In en, this message translates to:
  /// **'? or F1'**
  String get mapsShortcutHelpKeys;

  /// No description provided for @mapsViewerFogConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this map\'s fog: theirs was loaded.'**
  String get mapsViewerFogConflict;

  /// No description provided for @mapsFogSaveError.
  ///
  /// In en, this message translates to:
  /// **'The fog could not be saved. It will be retried with the next stroke.'**
  String get mapsFogSaveError;

  /// No description provided for @mapsViewerTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapsViewerTitle;

  /// No description provided for @mapsViewerFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get mapsViewerFullScreen;

  /// No description provided for @mapsViewerFogEnd.
  ///
  /// In en, this message translates to:
  /// **'Finish with the fog'**
  String get mapsViewerFogEnd;

  /// No description provided for @mapsViewerFogStart.
  ///
  /// In en, this message translates to:
  /// **'Cover or reveal parts of the map'**
  String get mapsViewerFogStart;

  /// No description provided for @mapsViewerFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get mapsViewerFog;

  /// No description provided for @mapsViewerViewAsDm.
  ///
  /// In en, this message translates to:
  /// **'View as {gm}'**
  String mapsViewerViewAsDm(String gm);

  /// No description provided for @mapsViewerViewAsPlayers.
  ///
  /// In en, this message translates to:
  /// **'View as players'**
  String get mapsViewerViewAsPlayers;

  /// No description provided for @mapsViewerAddPin.
  ///
  /// In en, this message translates to:
  /// **'Add pin'**
  String get mapsViewerAddPin;

  /// No description provided for @mapsFogBarUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get mapsFogBarUnsaved;

  /// No description provided for @mapsFogBarSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get mapsFogBarSaving;

  /// No description provided for @mapsFogBarSaved.
  ///
  /// In en, this message translates to:
  /// **'Fog saved'**
  String get mapsFogBarSaved;

  /// No description provided for @mapsFogBarCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get mapsFogBarCover;

  /// No description provided for @mapsFogBarReveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get mapsFogBarReveal;

  /// No description provided for @mapsFogBarSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller brush'**
  String get mapsFogBarSmaller;

  /// No description provided for @mapsFogBarBigger.
  ///
  /// In en, this message translates to:
  /// **'Bigger brush'**
  String get mapsFogBarBigger;

  /// No description provided for @mapsFogBarUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get mapsFogBarUndo;

  /// No description provided for @mapsFogBarDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mapsFogBarDone;

  /// No description provided for @mapsTableFogConflict.
  ///
  /// In en, this message translates to:
  /// **'The fog changed on another device: the latest version was reloaded.'**
  String get mapsTableFogConflict;

  /// No description provided for @mapsTableWindowError.
  ///
  /// In en, this message translates to:
  /// **'The table window could not be opened or updated.'**
  String get mapsTableWindowError;

  /// No description provided for @mapsTableBrought.
  ///
  /// In en, this message translates to:
  /// **'On the table: {name}'**
  String mapsTableBrought(String name);

  /// No description provided for @mapsTableBringError.
  ///
  /// In en, this message translates to:
  /// **'The map could not be brought to the table.'**
  String get mapsTableBringError;

  /// No description provided for @mapsParentTitle.
  ///
  /// In en, this message translates to:
  /// **'Which map does {name} hang from?'**
  String mapsParentTitle(String name);

  /// No description provided for @mapsParentAuto.
  ///
  /// In en, this message translates to:
  /// **'By its points (automatic)'**
  String get mapsParentAuto;

  /// No description provided for @mapsParentTop.
  ///
  /// In en, this message translates to:
  /// **'At the very top'**
  String get mapsParentTop;

  /// No description provided for @mapsParentShow.
  ///
  /// In en, this message translates to:
  /// **'Show to players'**
  String get mapsParentShow;

  /// No description provided for @mapsParentHide.
  ///
  /// In en, this message translates to:
  /// **'Hide from players'**
  String get mapsParentHide;

  /// No description provided for @mapsParentNowDmOnly.
  ///
  /// In en, this message translates to:
  /// **'Now it is {gm} only'**
  String mapsParentNowDmOnly(String gm);

  /// No description provided for @mapsParentNowPlayers.
  ///
  /// In en, this message translates to:
  /// **'Now players see it'**
  String get mapsParentNowPlayers;

  /// No description provided for @mapsVisibilityShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Show «{name}» to players'**
  String mapsVisibilityShowTitle(String name);

  /// No description provided for @mapsVisibilityHideTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide «{name}» from players'**
  String mapsVisibilityHideTitle(String name);

  /// No description provided for @mapsVisibilityShowMessage.
  ///
  /// In en, this message translates to:
  /// **'Players will be able to see this map and its visible points on their devices. Make sure it does not show anything they should not discover yet.'**
  String get mapsVisibilityShowMessage;

  /// No description provided for @mapsVisibilityHideMessage.
  ///
  /// In en, this message translates to:
  /// **'Players will no longer see this map and its points on their devices. The table (TV or projector) does not change: it only shows what you bring with \"Bring to the table\".'**
  String get mapsVisibilityHideMessage;

  /// No description provided for @mapsVisibilityShowConfirm.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get mapsVisibilityShowConfirm;

  /// No description provided for @mapsVisibilityHideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get mapsVisibilityHideConfirm;

  /// No description provided for @mapsVisibilityShown.
  ///
  /// In en, this message translates to:
  /// **'Players now see «{name}».'**
  String mapsVisibilityShown(String name);

  /// No description provided for @mapsVisibilityHidden.
  ///
  /// In en, this message translates to:
  /// **'«{name}» is now {gm} only.'**
  String mapsVisibilityHidden(String name, String gm);

  /// No description provided for @mapsTableStatusOff.
  ///
  /// In en, this message translates to:
  /// **'The table is off.'**
  String get mapsTableStatusOff;

  /// No description provided for @mapsTableStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused: the table shows nothing.'**
  String get mapsTableStatusPaused;

  /// No description provided for @mapsTableStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'The table is waiting: you have not brought anything yet.'**
  String get mapsTableStatusWaiting;

  /// No description provided for @mapsTableStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live on the table: {name}'**
  String mapsTableStatusLive(String name);

  /// No description provided for @mapsTableStatusLiveReframed.
  ///
  /// In en, this message translates to:
  /// **'Live on the table: {name} (the TV has a different framing; L brings yours)'**
  String mapsTableStatusLiveReframed(String name);

  /// No description provided for @mapsTableStatusOn.
  ///
  /// In en, this message translates to:
  /// **'On the table: {name} (not what you see)'**
  String mapsTableStatusOn(String name);

  /// No description provided for @mapsTableViewAsPlayers.
  ///
  /// In en, this message translates to:
  /// **'View as players'**
  String get mapsTableViewAsPlayers;

  /// No description provided for @mapsTableViewAsPlayersTooltip.
  ///
  /// In en, this message translates to:
  /// **'View as players (J)'**
  String get mapsTableViewAsPlayersTooltip;

  /// No description provided for @mapsTableBringTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bring to the table (L)'**
  String get mapsTableBringTooltip;

  /// No description provided for @mapsTableBring.
  ///
  /// In en, this message translates to:
  /// **'Bring to the table'**
  String get mapsTableBring;

  /// No description provided for @mapsTableResumeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Resume (B)'**
  String get mapsTableResumeTooltip;

  /// No description provided for @mapsTablePauseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause (B)'**
  String get mapsTablePauseTooltip;

  /// No description provided for @mapsTableResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get mapsTableResume;

  /// No description provided for @mapsTablePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get mapsTablePause;

  /// No description provided for @mapsTableCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close the table window'**
  String get mapsTableCloseTooltip;

  /// No description provided for @mapsTableOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open the table window on standby, showing nothing'**
  String get mapsTableOpenTooltip;

  /// No description provided for @mapsTableTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get mapsTableTurnOff;

  /// No description provided for @mapsTableTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get mapsTableTurnOn;

  /// No description provided for @mapsTableLive.
  ///
  /// In en, this message translates to:
  /// **'Live on the table'**
  String get mapsTableLive;

  /// No description provided for @mapsWorkbenchShowPanel.
  ///
  /// In en, this message translates to:
  /// **'Show the maps panel'**
  String get mapsWorkbenchShowPanel;

  /// No description provided for @mapsWorkbenchHidePanel.
  ///
  /// In en, this message translates to:
  /// **'Hide the maps panel'**
  String get mapsWorkbenchHidePanel;

  /// No description provided for @mapsWorkbenchBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get mapsWorkbenchBack;

  /// No description provided for @mapsWorkbenchHideList.
  ///
  /// In en, this message translates to:
  /// **'Hide the list of maps'**
  String get mapsWorkbenchHideList;

  /// No description provided for @mapsWorkbenchShowList.
  ///
  /// In en, this message translates to:
  /// **'Show the list of maps'**
  String get mapsWorkbenchShowList;

  /// No description provided for @mapsWorkbenchSearch.
  ///
  /// In en, this message translates to:
  /// **'Search map'**
  String get mapsWorkbenchSearch;

  /// No description provided for @mapsWorkbenchNoMaps.
  ///
  /// In en, this message translates to:
  /// **'There are no maps yet.'**
  String get mapsWorkbenchNoMaps;

  /// No description provided for @mapsWorkbenchNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No map has that name.'**
  String get mapsWorkbenchNoMatch;

  /// No description provided for @mapsToolsUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get mapsToolsUnsaved;

  /// No description provided for @mapsToolsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the fog…'**
  String get mapsToolsSaving;

  /// No description provided for @mapsToolsSaved.
  ///
  /// In en, this message translates to:
  /// **'Fog saved'**
  String get mapsToolsSaved;

  /// No description provided for @mapsToolsSmallerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Smaller brush ([)'**
  String get mapsToolsSmallerTooltip;

  /// No description provided for @mapsToolsBiggerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bigger brush (])'**
  String get mapsToolsBiggerTooltip;

  /// No description provided for @mapsToolsUndoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo (Ctrl+Z)'**
  String get mapsToolsUndoTooltip;

  /// No description provided for @mapsToolsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get mapsToolsUndo;

  /// No description provided for @mapsToolsHelp.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts (?)'**
  String get mapsToolsHelp;

  /// No description provided for @loreCategoryWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get loreCategoryWorld;

  /// No description provided for @loreCategoryRegion.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get loreCategoryRegion;

  /// No description provided for @loreCategoryPlace.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get loreCategoryPlace;

  /// No description provided for @loreCategoryNpc.
  ///
  /// In en, this message translates to:
  /// **'NPCs'**
  String get loreCategoryNpc;

  /// No description provided for @loreCategoryFaction.
  ///
  /// In en, this message translates to:
  /// **'Factions'**
  String get loreCategoryFaction;

  /// No description provided for @loreCategoryEvent.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get loreCategoryEvent;

  /// No description provided for @loreCategoryQuest.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get loreCategoryQuest;

  /// No description provided for @loreCategoryNote.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get loreCategoryNote;

  /// No description provided for @loreCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get loreCategoryOther;

  /// No description provided for @loreTabNew.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get loreTabNew;

  /// No description provided for @loreTabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the lore'**
  String get loreTabSearch;

  /// No description provided for @loreTabEmptyDm.
  ///
  /// In en, this message translates to:
  /// **'There are no lore entries in this campaign yet'**
  String get loreTabEmptyDm;

  /// No description provided for @loreTabEmptyPlayer.
  ///
  /// In en, this message translates to:
  /// **'The {gm} has not published any lore yet'**
  String loreTabEmptyPlayer(String gm);

  /// No description provided for @loreTabNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No entry matches the search'**
  String get loreTabNoMatch;

  /// No description provided for @loreTabIn.
  ///
  /// In en, this message translates to:
  /// **'In {parent}'**
  String loreTabIn(String parent);

  /// No description provided for @loreEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get loreEntryTitle;

  /// No description provided for @loreEntryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get loreEntryEdit;

  /// No description provided for @loreEntryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get loreEntryDelete;

  /// No description provided for @loreEntryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get loreEntryDeleteTitle;

  /// No description provided for @loreEntryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? Its sub-entries will move to the root level.'**
  String loreEntryDeleteMessage(String title);

  /// No description provided for @loreEntryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get loreEntryDeleteConfirm;

  /// No description provided for @loreEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted.'**
  String get loreEntryDeleted;

  /// No description provided for @loreEntryMissing.
  ///
  /// In en, this message translates to:
  /// **'There is no entry \"{slug}\".'**
  String loreEntryMissing(String slug);

  /// No description provided for @loreEntryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This entry has no content.'**
  String get loreEntryEmpty;

  /// No description provided for @loreEntryChildren.
  ///
  /// In en, this message translates to:
  /// **'Sub-entries'**
  String get loreEntryChildren;

  /// No description provided for @loreEntryGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get loreEntryGallery;

  /// No description provided for @loreEntryFiles.
  ///
  /// In en, this message translates to:
  /// **'Attached files'**
  String get loreEntryFiles;

  /// No description provided for @loreEntryClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get loreEntryClose;

  /// No description provided for @loreEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get loreEditorNewTitle;

  /// No description provided for @loreEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get loreEditorEditTitle;

  /// No description provided for @loreEditorDmOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the {gm} can edit the lore.'**
  String loreEditorDmOnly(String gm);

  /// No description provided for @loreEditorCreated.
  ///
  /// In en, this message translates to:
  /// **'Entry created.'**
  String get loreEditorCreated;

  /// No description provided for @loreEditorSaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved.'**
  String get loreEditorSaved;

  /// No description provided for @loreEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get loreEditorSave;

  /// No description provided for @loreEditorTabEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get loreEditorTabEdit;

  /// No description provided for @loreEditorTabPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get loreEditorTabPreview;

  /// No description provided for @loreEditorTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get loreEditorTitleLabel;

  /// No description provided for @loreEditorTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get loreEditorTitleRequired;

  /// No description provided for @loreEditorCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get loreEditorCategory;

  /// No description provided for @loreEditorVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get loreEditorVisibility;

  /// No description provided for @loreEditorParent.
  ///
  /// In en, this message translates to:
  /// **'Parent entry'**
  String get loreEditorParent;

  /// No description provided for @loreEditorNoParent.
  ///
  /// In en, this message translates to:
  /// **'None (root)'**
  String get loreEditorNoParent;

  /// No description provided for @loreEditorContent.
  ///
  /// In en, this message translates to:
  /// **'Content (markdown)'**
  String get loreEditorContent;

  /// No description provided for @loreEditorContentHelp.
  ///
  /// In en, this message translates to:
  /// **'Link other entries with [[slug]].'**
  String get loreEditorContentHelp;

  /// No description provided for @loreEditorUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get loreEditorUntitled;

  /// No description provided for @loreEditorImages.
  ///
  /// In en, this message translates to:
  /// **'Attached images'**
  String get loreEditorImages;

  /// No description provided for @loreEditorCoverHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on an image to use it as the cover.'**
  String get loreEditorCoverHint;

  /// No description provided for @loreEditorAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get loreEditorAttach;

  /// No description provided for @loreEditorCoverRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove cover'**
  String get loreEditorCoverRemove;

  /// No description provided for @loreEditorCoverSet.
  ///
  /// In en, this message translates to:
  /// **'Use as cover'**
  String get loreEditorCoverSet;

  /// No description provided for @loreEditorImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get loreEditorImageRemove;

  /// No description provided for @adminImportEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get adminImportEntry;

  /// No description provided for @adminImportEntryNumber.
  ///
  /// In en, this message translates to:
  /// **'Entry {number}'**
  String adminImportEntryNumber(int number);

  /// No description provided for @adminContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get adminContentTitle;

  /// No description provided for @adminContentImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import pack'**
  String get adminContentImportButton;

  /// No description provided for @adminContentImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing pack'**
  String get adminContentImporting;

  /// No description provided for @adminContentReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace {pack} {previous} with {version}'**
  String adminContentReportTitle(String pack, String previous, String version);

  /// No description provided for @adminContentReportSummary.
  ///
  /// In en, this message translates to:
  /// **'{added} added · {changed} changed · {removed} removed · {renamed} renamed'**
  String adminContentReportSummary(int added, int changed, int removed, int renamed);

  /// No description provided for @adminContentReportNoCharacters.
  ///
  /// In en, this message translates to:
  /// **'No character uses the changed content.'**
  String get adminContentReportNoCharacters;

  /// No description provided for @adminContentReportAffected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character uses what changed:} other{{count} characters use what changed:}}'**
  String adminContentReportAffected(int count);

  /// No description provided for @adminContentReportAdded.
  ///
  /// In en, this message translates to:
  /// **'New: {names}'**
  String adminContentReportAdded(String names);

  /// No description provided for @adminContentReportChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed: {names}'**
  String adminContentReportChanged(String names);

  /// No description provided for @adminContentReportRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed: {names}'**
  String adminContentReportRemoved(String names);

  /// No description provided for @adminContentReportMore.
  ///
  /// In en, this message translates to:
  /// **'{names} and {count} more'**
  String adminContentReportMore(String names, int count);

  /// No description provided for @adminContentReportCharacter.
  ///
  /// In en, this message translates to:
  /// **'{character} · {player}'**
  String adminContentReportCharacter(String character, String player);

  /// No description provided for @adminContentReportNoPlayer.
  ///
  /// In en, this message translates to:
  /// **'no player'**
  String get adminContentReportNoPlayer;

  /// No description provided for @adminContentReportRemovedUse.
  ///
  /// In en, this message translates to:
  /// **'{type, select, races{Has to choose another race instead of {name}.} subraces{Has to choose another subrace instead of {name}.} backgrounds{Has to choose another background instead of {name}.} classes{Has to choose another class instead of {name}.} subclasses{Has to choose another subclass instead of {name}.} spells{Has to choose another spell instead of {name}.} feats{Has to choose another feat instead of {name}.} options{Has to choose another option instead of {name}.} creatures{Has to choose another companion instead of {name}.} items{Has to replace or drop the item {name}.} other{Has to replace {name}.}}'**
  String adminContentReportRemovedUse(String type, String name);

  /// No description provided for @adminContentReportChangedUse.
  ///
  /// In en, this message translates to:
  /// **'Has to review what changed in {name}.'**
  String adminContentReportChangedUse(String name);

  /// No description provided for @adminContentReportRenamedUse.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do: {name} moves over by itself.'**
  String adminContentReportRenamedUse(String name);

  /// No description provided for @adminContentReportCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get adminContentReportCancel;

  /// No description provided for @adminContentReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get adminContentReportConfirm;

  /// No description provided for @adminContentReportImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {pack} {version}'**
  String adminContentReportImportTitle(String pack, String version);

  /// No description provided for @adminContentReportImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get adminContentReportImport;

  /// No description provided for @adminContentReportTranslated.
  ///
  /// In en, this message translates to:
  /// **'Translated elements:'**
  String get adminContentReportTranslated;

  /// No description provided for @adminContentReportWithoutTarget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 translation will be left without its element:} other{{count} translations will be left without their element:}}'**
  String adminContentReportWithoutTarget(int count);

  /// No description provided for @adminContentReportElement.
  ///
  /// In en, this message translates to:
  /// **'{name} ({type})'**
  String adminContentReportElement(String name, String type);

  /// No description provided for @adminContentImported.
  ///
  /// In en, this message translates to:
  /// **'Pack \"{name}\" imported.'**
  String adminContentImported(String name);

  /// No description provided for @adminContentImportedWithCounts.
  ///
  /// In en, this message translates to:
  /// **'Pack \"{name}\" imported: {summary}.'**
  String adminContentImportedWithCounts(String name, String summary);

  /// No description provided for @adminContentErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only an administrator can manage content packs.'**
  String get adminContentErrorForbidden;

  /// No description provided for @adminContentErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The pack exceeds the maximum allowed size (20 MB).'**
  String get adminContentErrorTooLarge;

  /// No description provided for @adminContentRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get adminContentRetry;

  /// No description provided for @adminContentEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no content packs. The {source} content is always available.'**
  String adminContentEmpty(String source);

  /// No description provided for @adminContentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete pack'**
  String get adminContentDeleteTitle;

  /// No description provided for @adminContentDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? Its content will no longer be available; characters that use it will mark it as unavailable.'**
  String adminContentDeleteMessage(String name);

  /// No description provided for @adminContentDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminContentDeleteConfirm;

  /// No description provided for @adminContentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Pack deleted.'**
  String get adminContentDeleted;

  /// No description provided for @adminContentDeleteBasePack.
  ///
  /// In en, this message translates to:
  /// **'The base pack of the system cannot be deleted.'**
  String get adminContentDeleteBasePack;

  /// No description provided for @adminContentDeleteRequired.
  ///
  /// In en, this message translates to:
  /// **'Other packs require it: delete them first.'**
  String get adminContentDeleteRequired;

  /// No description provided for @adminContentDeleteGone.
  ///
  /// In en, this message translates to:
  /// **'The pack no longer exists.'**
  String get adminContentDeleteGone;

  /// No description provided for @adminContentSystem.
  ///
  /// In en, this message translates to:
  /// **'System {id}'**
  String adminContentSystem(String id);

  /// No description provided for @adminContentVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String adminContentVersion(String version);

  /// No description provided for @adminContentFormat.
  ///
  /// In en, this message translates to:
  /// **'Format {version}'**
  String adminContentFormat(int version);

  /// No description provided for @adminContentBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get adminContentBuiltIn;

  /// No description provided for @adminContentImportedOn.
  ///
  /// In en, this message translates to:
  /// **'Imported on {date}'**
  String adminContentImportedOn(String date);

  /// No description provided for @adminContentEdition.
  ///
  /// In en, this message translates to:
  /// **'Edition {edition}'**
  String adminContentEdition(String edition);

  /// No description provided for @adminContentReleasedOn.
  ///
  /// In en, this message translates to:
  /// **'Released on {date}'**
  String adminContentReleasedOn(String date);

  /// No description provided for @adminContentRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {packs}'**
  String adminContentRequires(String packs);

  /// No description provided for @adminContentInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'The pack is not valid'**
  String get adminContentInvalidTitle;

  /// No description provided for @adminContentClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get adminContentClose;

  /// No description provided for @adminCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get adminCancel;

  /// No description provided for @adminExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export users'**
  String get adminExportTitle;

  /// No description provided for @adminExportIntro.
  ///
  /// In en, this message translates to:
  /// **'The file carries the email, name, role and status of each user. It never carries passwords: on the other server each user receives the setup email.'**
  String get adminExportIntro;

  /// No description provided for @adminExportUsersLabel.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminExportUsersLabel;

  /// No description provided for @adminExportAll.
  ///
  /// In en, this message translates to:
  /// **'All users'**
  String get adminExportAll;

  /// No description provided for @adminExportMembersOf.
  ///
  /// In en, this message translates to:
  /// **'Members of {name}'**
  String adminExportMembersOf(String name);

  /// No description provided for @adminExportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get adminExportSubmit;

  /// No description provided for @adminImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import users'**
  String get adminImportTitle;

  /// No description provided for @adminImportCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'To be created ({count})'**
  String adminImportCreateTitle(int count);

  /// No description provided for @adminImportCreateEmpty.
  ///
  /// In en, this message translates to:
  /// **'No new users.'**
  String get adminImportCreateEmpty;

  /// No description provided for @adminImportInactive.
  ///
  /// In en, this message translates to:
  /// **'{email} · inactive'**
  String adminImportInactive(String email);

  /// No description provided for @adminImportSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skipped ({count})'**
  String adminImportSkipTitle(int count);

  /// No description provided for @adminImportInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid ({count})'**
  String adminImportInvalidTitle(int count);

  /// No description provided for @adminImportNone.
  ///
  /// In en, this message translates to:
  /// **'None.'**
  String get adminImportNone;

  /// No description provided for @adminImportSendEmails.
  ///
  /// In en, this message translates to:
  /// **'Send the setup emails'**
  String get adminImportSendEmails;

  /// No description provided for @adminImportSendEmailsHint.
  ///
  /// In en, this message translates to:
  /// **'If not, resend them later from the list.'**
  String get adminImportSendEmailsHint;

  /// No description provided for @adminImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 user} other{Import {count} users}}'**
  String adminImportConfirm(int count);

  /// No description provided for @adminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsersTitle;

  /// No description provided for @adminUsersExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export users'**
  String get adminUsersExportTooltip;

  /// No description provided for @adminUsersImportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import users'**
  String get adminUsersImportTooltip;

  /// No description provided for @adminUsersContentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get adminUsersContentTooltip;

  /// No description provided for @adminUsersNewUser.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get adminUsersNewUser;

  /// No description provided for @adminUsersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get adminUsersSearchHint;

  /// No description provided for @adminUsersRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get adminUsersRetry;

  /// No description provided for @adminUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get adminUsersEmpty;

  /// No description provided for @adminUsersCreated.
  ///
  /// In en, this message translates to:
  /// **'User created. The setup email has been sent.'**
  String get adminUsersCreated;

  /// No description provided for @adminUsersErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A user with that email already exists.'**
  String get adminUsersErrorDuplicate;

  /// No description provided for @adminUsersErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid data. Check the email and the name.'**
  String get adminUsersErrorInvalid;

  /// No description provided for @adminUsersExported.
  ///
  /// In en, this message translates to:
  /// **'Users exported.'**
  String get adminUsersExported;

  /// No description provided for @adminUsersErrorCampaignGone.
  ///
  /// In en, this message translates to:
  /// **'The campaign no longer exists.'**
  String get adminUsersErrorCampaignGone;

  /// No description provided for @adminUsersErrorBadFile.
  ///
  /// In en, this message translates to:
  /// **'The file is not a valid OpenTRPG users file.'**
  String get adminUsersErrorBadFile;

  /// No description provided for @adminUsersErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file exceeds 5 MB.'**
  String get adminUsersErrorFileTooLarge;

  /// No description provided for @adminUsersImportCreated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 user created} other{{count} users created}}'**
  String adminUsersImportCreated(int count);

  /// No description provided for @adminUsersImportEmailsSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 email sent} other{{count} emails sent}}'**
  String adminUsersImportEmailsSent(int count);

  /// No description provided for @adminUsersImportEmailsFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} emails not sent (resend them from the list)'**
  String adminUsersImportEmailsFailed(int count);

  /// No description provided for @adminUsersSetupResent.
  ///
  /// In en, this message translates to:
  /// **'Setup email resent to {email}.'**
  String adminUsersSetupResent(String email);

  /// No description provided for @adminUsersDeactivated.
  ///
  /// In en, this message translates to:
  /// **'User deactivated.'**
  String get adminUsersDeactivated;

  /// No description provided for @adminUsersActivated.
  ///
  /// In en, this message translates to:
  /// **'User activated.'**
  String get adminUsersActivated;

  /// No description provided for @adminUsersErrorSelfDeactivate.
  ///
  /// In en, this message translates to:
  /// **'You cannot deactivate yourself.'**
  String get adminUsersErrorSelfDeactivate;

  /// No description provided for @adminUsersRoleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Role of {name}'**
  String adminUsersRoleDialogTitle(String name);

  /// No description provided for @adminUsersRoleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated.'**
  String get adminUsersRoleUpdated;

  /// No description provided for @adminUsersErrorSelfDemote.
  ///
  /// In en, this message translates to:
  /// **'You cannot remove your own administrator role.'**
  String get adminUsersErrorSelfDemote;

  /// No description provided for @adminUsersInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get adminUsersInactive;

  /// No description provided for @adminUsersPendingSetup.
  ///
  /// In en, this message translates to:
  /// **'Pending setup'**
  String get adminUsersPendingSetup;

  /// No description provided for @adminUsersResendSetup.
  ///
  /// In en, this message translates to:
  /// **'Resend setup email'**
  String get adminUsersResendSetup;

  /// No description provided for @adminUsersDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get adminUsersDeactivate;

  /// No description provided for @adminUsersActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get adminUsersActivate;

  /// No description provided for @adminUsersChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get adminUsersChangeRole;

  /// No description provided for @changeRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Change requests'**
  String get changeRequestsTitle;

  /// No description provided for @changeRequestsTitleToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get changeRequestsTitleToApprove;

  /// No description provided for @changeRequestsFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get changeRequestsFilterPending;

  /// No description provided for @changeRequestsFilterApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get changeRequestsFilterApproved;

  /// No description provided for @changeRequestsFilterRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get changeRequestsFilterRejected;

  /// No description provided for @changeRequestsFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get changeRequestsFilterCancelled;

  /// No description provided for @changeRequestsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get changeRequestsFilterAll;

  /// No description provided for @changeRequestsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get changeRequestsRetry;

  /// No description provided for @changeRequestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no requests in this list'**
  String get changeRequestsEmpty;

  /// No description provided for @changeRequestsApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve request'**
  String get changeRequestsApproveTitle;

  /// No description provided for @changeRequestsApproveLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get changeRequestsApproveLabel;

  /// No description provided for @changeRequestsApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get changeRequestsApprove;

  /// No description provided for @changeRequestsApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved.'**
  String get changeRequestsApproved;

  /// No description provided for @changeRequestsRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get changeRequestsRejectTitle;

  /// No description provided for @changeRequestsRejectLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get changeRequestsRejectLabel;

  /// No description provided for @changeRequestsReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get changeRequestsReject;

  /// No description provided for @changeRequestsRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected.'**
  String get changeRequestsRejected;

  /// No description provided for @changeRequestsCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get changeRequestsCancelTitle;

  /// No description provided for @changeRequestsCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this request?'**
  String get changeRequestsCancelMessage;

  /// No description provided for @changeRequestsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get changeRequestsCancelled;

  /// No description provided for @changeRequestsCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get changeRequestsCharacter;

  /// No description provided for @changeRequestsRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by {name}'**
  String changeRequestsRequestedBy(String name);

  /// No description provided for @changeRequestsResolvedBy.
  ///
  /// In en, this message translates to:
  /// **'Resolved by {name}'**
  String changeRequestsResolvedBy(String name);

  /// No description provided for @changeRequestsComment.
  ///
  /// In en, this message translates to:
  /// **'Comment: {comment}'**
  String changeRequestsComment(String comment);

  /// No description provided for @changeRequestsCommentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a comment'**
  String get changeRequestsCommentRequired;

  /// No description provided for @changeRequestsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get changeRequestsBack;

  /// No description provided for @changeRequestsNoDetails.
  ///
  /// In en, this message translates to:
  /// **'This request includes no detailed changes.'**
  String get changeRequestsNoDetails;

  /// No description provided for @changeRequestsActivateDetail.
  ///
  /// In en, this message translates to:
  /// **'The character will go from draft to active and enter play.'**
  String get changeRequestsActivateDetail;

  /// No description provided for @changeRequestsItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get changeRequestsItem;

  /// No description provided for @changeRequestsQuantityToRemove.
  ///
  /// In en, this message translates to:
  /// **'Quantity to remove'**
  String get changeRequestsQuantityToRemove;

  /// No description provided for @changeRequestsHad.
  ///
  /// In en, this message translates to:
  /// **'Had'**
  String get changeRequestsHad;

  /// No description provided for @changeRequestsHadLeft.
  ///
  /// In en, this message translates to:
  /// **'{had}; {left} will remain'**
  String changeRequestsHadLeft(int had, int left);

  /// No description provided for @changeRequestsReceives.
  ///
  /// In en, this message translates to:
  /// **'Receives'**
  String get changeRequestsReceives;

  /// No description provided for @changeRequestsGives.
  ///
  /// In en, this message translates to:
  /// **'Gives'**
  String get changeRequestsGives;

  /// No description provided for @changeRequestsWillHave.
  ///
  /// In en, this message translates to:
  /// **'Will have'**
  String get changeRequestsWillHave;

  /// No description provided for @changeRequestsReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get changeRequestsReason;

  /// No description provided for @changeRequestsFieldColumn.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get changeRequestsFieldColumn;

  /// No description provided for @changeRequestsBeforeColumn.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get changeRequestsBeforeColumn;

  /// No description provided for @changeRequestsAfterColumn.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get changeRequestsAfterColumn;

  /// No description provided for @changeRequestsNoBefore.
  ///
  /// In en, this message translates to:
  /// **'? = previous value not saved'**
  String get changeRequestsNoBefore;

  /// No description provided for @changeRequestsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get changeRequestsCustom;

  /// No description provided for @changeRequestsCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get changeRequestsCatalog;

  /// No description provided for @changeRequestsModifiers.
  ///
  /// In en, this message translates to:
  /// **'Modifiers to the character'**
  String get changeRequestsModifiers;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get appearanceTitle;

  /// No description provided for @appearanceReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get appearanceReset;

  /// No description provided for @appearanceResetDone.
  ///
  /// In en, this message translates to:
  /// **'Customization reset.'**
  String get appearanceResetDone;

  /// No description provided for @appearanceSectionPalette.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get appearanceSectionPalette;

  /// No description provided for @appearanceSectionMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get appearanceSectionMode;

  /// No description provided for @appearanceModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceModeDark;

  /// No description provided for @appearanceModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceModeLight;

  /// No description provided for @appearanceModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceModeSystem;

  /// No description provided for @appearanceSectionTitleFont.
  ///
  /// In en, this message translates to:
  /// **'Title font'**
  String get appearanceSectionTitleFont;

  /// No description provided for @appearanceSectionBodyFont.
  ///
  /// In en, this message translates to:
  /// **'Text font'**
  String get appearanceSectionBodyFont;

  /// No description provided for @appearanceTitleFontSample.
  ///
  /// In en, this message translates to:
  /// **'The crypt of the forgotten king'**
  String get appearanceTitleFontSample;

  /// No description provided for @appearanceBodyFontSampleGeneric.
  ///
  /// In en, this message translates to:
  /// **'Roll 2d6 + 3: the result is 11.'**
  String get appearanceBodyFontSampleGeneric;

  /// No description provided for @appearanceSectionTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get appearanceSectionTextSize;

  /// No description provided for @appearanceTextSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get appearanceTextSizeNormal;

  /// No description provided for @appearanceTextSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get appearanceTextSizeLarge;

  /// No description provided for @appearanceTextSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get appearanceTextSizeExtraLarge;

  /// No description provided for @appearanceSectionSurfaces.
  ///
  /// In en, this message translates to:
  /// **'Surfaces'**
  String get appearanceSectionSurfaces;

  /// No description provided for @appearanceTextures.
  ///
  /// In en, this message translates to:
  /// **'Textures'**
  String get appearanceTextures;

  /// No description provided for @appearanceTexturesHint.
  ///
  /// In en, this message translates to:
  /// **'A very subtle grain on the backgrounds.'**
  String get appearanceTexturesHint;

  /// No description provided for @appearanceSectionMotion.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get appearanceSectionMotion;

  /// No description provided for @appearanceMotionAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get appearanceMotionAll;

  /// No description provided for @appearanceMotionReduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced'**
  String get appearanceMotionReduced;

  /// No description provided for @appearanceMotionHint.
  ///
  /// In en, this message translates to:
  /// **'With “Reduced” effects are not animated: their result is shown directly.'**
  String get appearanceMotionHint;

  /// No description provided for @appearanceSectionUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get appearanceSectionUnits;

  /// No description provided for @appearanceUnitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (m, kg)'**
  String get appearanceUnitsMetric;

  /// No description provided for @appearanceUnitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (ft, lb)'**
  String get appearanceUnitsImperial;

  /// No description provided for @appearancePaletteSemantics.
  ///
  /// In en, this message translates to:
  /// **'Palette {name}'**
  String appearancePaletteSemantics(String name);

  /// No description provided for @appearancePaletteSample.
  ///
  /// In en, this message translates to:
  /// **'Aa'**
  String get appearancePaletteSample;

  /// No description provided for @appearancePaletteOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get appearancePaletteOk;

  /// No description provided for @appearanceSectionStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get appearanceSectionStyle;

  /// No description provided for @appearanceStyleNotebook.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get appearanceStyleNotebook;

  /// No description provided for @appearanceStyleNotebookHint.
  ///
  /// In en, this message translates to:
  /// **'A faint grid, framed cards and boxes you cross out.'**
  String get appearanceStyleNotebookHint;

  /// No description provided for @appearanceStyleSignage.
  ///
  /// In en, this message translates to:
  /// **'Signage'**
  String get appearanceStyleSignage;

  /// No description provided for @appearanceStyleSignageHint.
  ///
  /// In en, this message translates to:
  /// **'Filled cards, large numbers and icons in their meaning color.'**
  String get appearanceStyleSignageHint;

  /// No description provided for @appearanceSectionMeanings.
  ///
  /// In en, this message translates to:
  /// **'Meaning colors'**
  String get appearanceSectionMeanings;

  /// No description provided for @appearanceMeaningDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get appearanceMeaningDamage;

  /// No description provided for @appearanceMeaningHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get appearanceMeaningHealing;

  /// No description provided for @appearanceMeaningMagic.
  ///
  /// In en, this message translates to:
  /// **'Magic'**
  String get appearanceMeaningMagic;

  /// No description provided for @appearanceMeaningPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get appearanceMeaningPending;

  /// No description provided for @appearanceMeaningsHint.
  ///
  /// In en, this message translates to:
  /// **'They mean the same in every palette.'**
  String get appearanceMeaningsHint;

  /// No description provided for @libraryCategoryRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get libraryCategoryRules;

  /// No description provided for @libraryCategoryAdventure.
  ///
  /// In en, this message translates to:
  /// **'Adventures'**
  String get libraryCategoryAdventure;

  /// No description provided for @libraryCategorySupplement.
  ///
  /// In en, this message translates to:
  /// **'Supplements'**
  String get libraryCategorySupplement;

  /// No description provided for @libraryCategoryHomebrew.
  ///
  /// In en, this message translates to:
  /// **'Homebrew'**
  String get libraryCategoryHomebrew;

  /// No description provided for @libraryCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get libraryCategoryOther;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload PDF'**
  String get libraryUpload;

  /// No description provided for @libraryAdded.
  ///
  /// In en, this message translates to:
  /// **'Document added to the library.'**
  String get libraryAdded;

  /// No description provided for @libraryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get libraryDeleteTitle;

  /// No description provided for @libraryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\" from the library for everyone?'**
  String libraryDeleteMessage(String title);

  /// No description provided for @libraryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDelete;

  /// No description provided for @libraryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Document deleted.'**
  String get libraryDeleted;

  /// No description provided for @libraryDownloaded.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is now available offline.'**
  String libraryDownloaded(String title);

  /// No description provided for @libraryOpenNoApp.
  ///
  /// In en, this message translates to:
  /// **'There is no app to open PDFs on this device.'**
  String get libraryOpenNoApp;

  /// No description provided for @libraryOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be opened with another app.'**
  String get libraryOpenFailed;

  /// No description provided for @libraryViewInApp.
  ///
  /// In en, this message translates to:
  /// **'View in the app'**
  String get libraryViewInApp;

  /// No description provided for @libraryDownloadRemoved.
  ///
  /// In en, this message translates to:
  /// **'Download removed.'**
  String get libraryDownloadRemoved;

  /// No description provided for @libraryRecommended.
  ///
  /// In en, this message translates to:
  /// **'Document recommended.'**
  String get libraryRecommended;

  /// No description provided for @libraryUnrecommended.
  ///
  /// In en, this message translates to:
  /// **'No longer recommended.'**
  String get libraryUnrecommended;

  /// No description provided for @libraryOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline: only downloaded documents are shown.'**
  String get libraryOfflineBanner;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get librarySearchHint;

  /// No description provided for @libraryFilterRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get libraryFilterRecommended;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAll;

  /// No description provided for @libraryEmptyLibrary.
  ///
  /// In en, this message translates to:
  /// **'The library has no documents yet'**
  String get libraryEmptyLibrary;

  /// No description provided for @libraryEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No document matches the filter'**
  String get libraryEmptyFilter;

  /// No description provided for @libraryPagesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} pp.'**
  String libraryPagesShort(int count);

  /// No description provided for @libraryStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get libraryStatusIdle;

  /// No description provided for @libraryStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get libraryStatusDownloading;

  /// No description provided for @libraryStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get libraryStatusAvailable;

  /// No description provided for @libraryDmNote.
  ///
  /// In en, this message translates to:
  /// **'{gm} note: {note}'**
  String libraryDmNote(String note, String gm);

  /// No description provided for @libraryRemoveRecommended.
  ///
  /// In en, this message translates to:
  /// **'Remove from recommended'**
  String get libraryRemoveRecommended;

  /// No description provided for @libraryRecommendInCampaign.
  ///
  /// In en, this message translates to:
  /// **'Recommend in the campaign'**
  String get libraryRecommendInCampaign;

  /// No description provided for @libraryDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get libraryDownload;

  /// No description provided for @libraryCancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get libraryCancelDownload;

  /// No description provided for @libraryRemoveDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get libraryRemoveDownload;

  /// No description provided for @libraryFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get libraryFormTitle;

  /// No description provided for @libraryFormTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get libraryFormTitleField;

  /// No description provided for @libraryFormTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get libraryFormTitleRequired;

  /// No description provided for @libraryFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get libraryFormDescription;

  /// No description provided for @libraryFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get libraryFormCategory;

  /// No description provided for @libraryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get libraryCancel;

  /// No description provided for @libraryFormSubmit.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get libraryFormSubmit;

  /// No description provided for @libraryDocumentDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get libraryDocumentDefaultTitle;

  /// No description provided for @libraryPanelLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load. Retry'**
  String get libraryPanelLoadFailed;

  /// No description provided for @libraryPanelEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get libraryPanelEmptyTitle;

  /// No description provided for @libraryPanelEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Upload PDFs to the library to read them from the table.'**
  String get libraryPanelEmptyMessage;

  /// No description provided for @libraryPanelSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search document'**
  String get libraryPanelSearchHint;

  /// No description provided for @libraryPanelRecommendedHeading.
  ///
  /// In en, this message translates to:
  /// **'Recommended for the campaign'**
  String get libraryPanelRecommendedHeading;

  /// No description provided for @libraryPanelLibraryHeading.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryPanelLibraryHeading;

  /// No description provided for @libraryPanelNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No document matches the search.'**
  String get libraryPanelNoMatches;

  /// No description provided for @libraryPanelPages.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String libraryPanelPages(int count);

  /// No description provided for @libraryGoToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get libraryGoToPage;

  /// No description provided for @libraryPageRange.
  ///
  /// In en, this message translates to:
  /// **'From 1 to {count}'**
  String libraryPageRange(int count);

  /// No description provided for @libraryGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get libraryGo;

  /// No description provided for @libraryBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get libraryBackToList;

  /// No description provided for @libraryPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get libraryPreviousPage;

  /// No description provided for @libraryJumpToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to a page'**
  String get libraryJumpToPage;

  /// No description provided for @libraryNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get libraryNextPage;

  /// No description provided for @libraryZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get libraryZoomOut;

  /// No description provided for @libraryZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get libraryZoomIn;

  /// No description provided for @libraryOpenInTab.
  ///
  /// In en, this message translates to:
  /// **'Open in a tab'**
  String get libraryOpenInTab;

  /// No description provided for @libraryPdfOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be opened.'**
  String get libraryPdfOpenFailed;

  /// No description provided for @libraryPdfSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search in the document (Ctrl+F)'**
  String get libraryPdfSearchTooltip;

  /// No description provided for @libraryPdfOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get libraryPdfOpening;

  /// No description provided for @libraryPdfSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get libraryPdfSearching;

  /// No description provided for @libraryPdfNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get libraryPdfNoResults;

  /// No description provided for @libraryPdfSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in the document'**
  String get libraryPdfSearchHint;

  /// No description provided for @libraryPdfPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous (Shift+Enter)'**
  String get libraryPdfPrevious;

  /// No description provided for @libraryPdfNext.
  ///
  /// In en, this message translates to:
  /// **'Next (Enter)'**
  String get libraryPdfNext;

  /// No description provided for @libraryPdfClose.
  ///
  /// In en, this message translates to:
  /// **'Close (Esc)'**
  String get libraryPdfClose;

  /// No description provided for @levelUpContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get levelUpContinue;

  /// No description provided for @titleFontSameAsBody.
  ///
  /// In en, this message translates to:
  /// **'Same as the text'**
  String get titleFontSameAsBody;

  /// No description provided for @bodyFontSystem.
  ///
  /// In en, this message translates to:
  /// **'System font'**
  String get bodyFontSystem;

  /// No description provided for @paletteEmberName.
  ///
  /// In en, this message translates to:
  /// **'Nebula'**
  String get paletteEmberName;

  /// No description provided for @paletteEmberDescription.
  ///
  /// In en, this message translates to:
  /// **'Graphite with a hint of violet and a lavender accent.'**
  String get paletteEmberDescription;

  /// No description provided for @paletteGraphiteName.
  ///
  /// In en, this message translates to:
  /// **'Onyx'**
  String get paletteGraphiteName;

  /// No description provided for @paletteGraphiteDescription.
  ///
  /// In en, this message translates to:
  /// **'Neutral grey with a bone white accent. The most sober.'**
  String get paletteGraphiteDescription;

  /// No description provided for @paletteGoldName.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get paletteGoldName;

  /// No description provided for @paletteGoldDescription.
  ///
  /// In en, this message translates to:
  /// **'Warm brown with a copper accent.'**
  String get paletteGoldDescription;

  /// No description provided for @paletteForestName.
  ///
  /// In en, this message translates to:
  /// **'Abyss'**
  String get paletteForestName;

  /// No description provided for @paletteForestDescription.
  ///
  /// In en, this message translates to:
  /// **'Very dark green with a turquoise accent.'**
  String get paletteForestDescription;

  /// No description provided for @paletteArcaneName.
  ///
  /// In en, this message translates to:
  /// **'Glacier'**
  String get paletteArcaneName;

  /// No description provided for @paletteArcaneDescription.
  ///
  /// In en, this message translates to:
  /// **'Night blue with an ice accent.'**
  String get paletteArcaneDescription;

  /// No description provided for @paletteBloodName.
  ///
  /// In en, this message translates to:
  /// **'Dragon blood'**
  String get paletteBloodName;

  /// No description provided for @paletteBloodDescription.
  ///
  /// In en, this message translates to:
  /// **'Dark wine with a rosy ruby accent.'**
  String get paletteBloodDescription;

  /// No description provided for @brandSemantics.
  ///
  /// In en, this message translates to:
  /// **'OpenTRPG, tabletop RPG'**
  String get brandSemantics;

  /// No description provided for @brandRuby.
  ///
  /// In en, this message translates to:
  /// **'tabletop RPG'**
  String get brandRuby;

  /// No description provided for @contentErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get contentErrorRetry;

  /// No description provided for @dmOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'{gm} only'**
  String dmOnlyBadge(String gm);

  /// No description provided for @floatingPanelHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get floatingPanelHelp;

  /// No description provided for @floatingPanelUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get floatingPanelUnpin;

  /// No description provided for @floatingPanelPin.
  ///
  /// In en, this message translates to:
  /// **'Pin to the side'**
  String get floatingPanelPin;

  /// No description provided for @floatingPanelClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get floatingPanelClose;

  /// No description provided for @infiniteScrollRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get infiniteScrollRetry;

  /// No description provided for @offlineNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'You need a connection'**
  String get offlineNeedsConnection;

  /// No description provided for @offlineAgeMoment.
  ///
  /// In en, this message translates to:
  /// **'a moment ago'**
  String get offlineAgeMoment;

  /// No description provided for @offlineAgeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String offlineAgeMinutes(int count);

  /// No description provided for @offlineAgeHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String offlineAgeHours(int count);

  /// No description provided for @offlineAgeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String offlineAgeDays(int count);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline · data from {age}'**
  String offlineBanner(String age);

  /// No description provided for @selectionGridDetail.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get selectionGridDetail;

  /// No description provided for @sourceChipHomebrew.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get sourceChipHomebrew;

  /// No description provided for @catalogProvenancePage.
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String catalogProvenancePage(String page);

  /// No description provided for @breakdownEmpty.
  ///
  /// In en, this message translates to:
  /// **'No breakdown available.'**
  String get breakdownEmpty;

  /// No description provided for @breakdownTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get breakdownTotal;

  /// No description provided for @statValueHint.
  ///
  /// In en, this message translates to:
  /// **'View breakdown'**
  String get statValueHint;

  /// No description provided for @moneyBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get moneyBreakdownTitle;

  /// No description provided for @moneyBreakdownHint.
  ///
  /// In en, this message translates to:
  /// **'View the coins'**
  String get moneyBreakdownHint;

  /// No description provided for @requirementUnmet.
  ///
  /// In en, this message translates to:
  /// **'Missing: {label}'**
  String requirementUnmet(String label);

  /// No description provided for @requirementUnmetReason.
  ///
  /// In en, this message translates to:
  /// **'Missing: {label} ({reason})'**
  String requirementUnmetReason(String label, String reason);

  /// No description provided for @requirementJudged.
  ///
  /// In en, this message translates to:
  /// **'{label} · The {gm} decides'**
  String requirementJudged(String label, String gm);

  /// No description provided for @requirementUnknown.
  ///
  /// In en, this message translates to:
  /// **'{label} · No data'**
  String requirementUnknown(String label);

  /// No description provided for @requirementMetSemantics.
  ///
  /// In en, this message translates to:
  /// **'Met: {label}'**
  String requirementMetSemantics(String label);

  /// No description provided for @requirementJudgedSemantics.
  ///
  /// In en, this message translates to:
  /// **'The {gm} decides: {label}'**
  String requirementJudgedSemantics(String label, String gm);

  /// No description provided for @requirementUnknownSemantics.
  ///
  /// In en, this message translates to:
  /// **'No data: {label}'**
  String requirementUnknownSemantics(String label);

  /// No description provided for @triggerLinePrefix.
  ///
  /// In en, this message translates to:
  /// **'Triggers: '**
  String get triggerLinePrefix;

  /// No description provided for @elementUsesPrefix.
  ///
  /// In en, this message translates to:
  /// **'Uses: {current} of '**
  String elementUsesPrefix(int current);

  /// No description provided for @sessionsStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get sessionsStatusScheduled;

  /// No description provided for @sessionsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get sessionsStatusCancelled;

  /// No description provided for @sessionsStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get sessionsStatusDone;

  /// No description provided for @sessionsRsvpYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get sessionsRsvpYes;

  /// No description provided for @sessionsRsvpNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get sessionsRsvpNo;

  /// No description provided for @sessionsRsvpMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get sessionsRsvpMaybe;

  /// No description provided for @sessionsReminderPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sessionsReminderPending;

  /// No description provided for @sessionsReminderSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sessionsReminderSent;

  /// No description provided for @sessionsReminderFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get sessionsReminderFailed;

  /// No description provided for @sessionsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String sessionsMinutes(int minutes);

  /// No description provided for @sessionsHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String sessionsHours(int hours);

  /// No description provided for @sessionsHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String sessionsHoursMinutes(int hours, int minutes);

  /// No description provided for @sessionsDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String sessionsDays(int days);

  /// No description provided for @sessionsOffsetBefore.
  ///
  /// In en, this message translates to:
  /// **'{duration} before'**
  String sessionsOffsetBefore(String duration);

  /// No description provided for @sessionsNumber.
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String sessionsNumber(int number);

  /// No description provided for @sessionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Session {number} · {title}'**
  String sessionsHeading(int number, String title);

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionsTitle;

  /// No description provided for @sessionsErrorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'The session data is not valid.'**
  String get sessionsErrorBadRequest;

  /// No description provided for @sessionsErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that in this session.'**
  String get sessionsErrorForbidden;

  /// No description provided for @sessionsErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The session does not exist or you do not have access.'**
  String get sessionsErrorNotFound;

  /// No description provided for @sessionsErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'There was a conflict while saving. Try again.'**
  String get sessionsErrorConflict;

  /// No description provided for @sessionsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sessionsRetry;

  /// No description provided for @sessionsCountChip.
  ///
  /// In en, this message translates to:
  /// **'{status} {count}'**
  String sessionsCountChip(String status, int count);

  /// No description provided for @sessionsCountPending.
  ///
  /// In en, this message translates to:
  /// **'Pending {count}'**
  String sessionsCountPending(int count);

  /// No description provided for @sessionsMyRsvpNone.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get sessionsMyRsvpNone;

  /// No description provided for @sessionsMyRsvp.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String sessionsMyRsvp(String answer);

  /// No description provided for @sessionsNew.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get sessionsNew;

  /// No description provided for @sessionsViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get sessionsViewList;

  /// No description provided for @sessionsViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get sessionsViewCalendar;

  /// No description provided for @sessionsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get sessionsUpcoming;

  /// No description provided for @sessionsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get sessionsPast;

  /// No description provided for @sessionsNoneUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No sessions scheduled.'**
  String get sessionsNoneUpcoming;

  /// No description provided for @sessionsNonePast.
  ///
  /// In en, this message translates to:
  /// **'No past sessions yet.'**
  String get sessionsNonePast;

  /// No description provided for @sessionsCalendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get sessionsCalendarMonth;

  /// No description provided for @sessionsCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see its sessions. Time zone: {zone}.'**
  String sessionsCalendarHint(String zone);

  /// No description provided for @sessionsDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions on {date}.'**
  String sessionsDayEmpty(String date);

  /// No description provided for @sessionsJournalSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the journal'**
  String get sessionsJournalSearch;

  /// No description provided for @sessionsJournalEmpty.
  ///
  /// In en, this message translates to:
  /// **'The journal is empty: there are no session summaries yet.'**
  String get sessionsJournalEmpty;

  /// No description provided for @sessionsJournalNoResults.
  ///
  /// In en, this message translates to:
  /// **'No session matches the search.'**
  String get sessionsJournalNoResults;

  /// No description provided for @sessionsSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'No summary yet'**
  String get sessionsSummaryNone;

  /// No description provided for @sessionsSummaryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit summary'**
  String get sessionsSummaryEdit;

  /// No description provided for @sessionsSummaryWrite.
  ///
  /// In en, this message translates to:
  /// **'Write summary'**
  String get sessionsSummaryWrite;

  /// No description provided for @sessionsNoticeSent.
  ///
  /// In en, this message translates to:
  /// **'Notice sent to the members.'**
  String get sessionsNoticeSent;

  /// No description provided for @sessionsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete session'**
  String get sessionsDeleteTitle;

  /// No description provided for @sessionsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? Its answers and summary will be deleted.'**
  String sessionsDeleteMessage(String title);

  /// No description provided for @sessionsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get sessionsDelete;

  /// No description provided for @sessionsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Session deleted.'**
  String get sessionsDeleted;

  /// No description provided for @sessionsActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Session actions'**
  String get sessionsActionsTooltip;

  /// No description provided for @sessionsMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Session marked as done.'**
  String get sessionsMarkedDone;

  /// No description provided for @sessionsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Session cancelled.'**
  String get sessionsCancelled;

  /// No description provided for @sessionsRescheduled.
  ///
  /// In en, this message translates to:
  /// **'Session rescheduled.'**
  String get sessionsRescheduled;

  /// No description provided for @sessionsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get sessionsEdit;

  /// No description provided for @sessionsMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get sessionsMarkDone;

  /// No description provided for @sessionsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get sessionsCancel;

  /// No description provided for @sessionsReschedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule again'**
  String get sessionsReschedule;

  /// No description provided for @sessionsNotify.
  ///
  /// In en, this message translates to:
  /// **'Send notice'**
  String get sessionsNotify;

  /// No description provided for @sessionsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone: {zone}'**
  String sessionsTimeZone(String zone);

  /// No description provided for @sessionsDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String sessionsDuration(String duration);

  /// No description provided for @sessionsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sessionsNotes;

  /// No description provided for @sessionsRsvpSaved.
  ///
  /// In en, this message translates to:
  /// **'Answer saved.'**
  String get sessionsRsvpSaved;

  /// No description provided for @sessionsIsCancelled.
  ///
  /// In en, this message translates to:
  /// **'The session is cancelled.'**
  String get sessionsIsCancelled;

  /// No description provided for @sessionsRsvpQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you coming?'**
  String get sessionsRsvpQuestion;

  /// No description provided for @sessionsCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get sessionsCommentLabel;

  /// No description provided for @sessionsCommentHelper.
  ///
  /// In en, this message translates to:
  /// **'Sent along with your answer.'**
  String get sessionsCommentHelper;

  /// No description provided for @sessionsCommentSave.
  ///
  /// In en, this message translates to:
  /// **'Save comment'**
  String get sessionsCommentSave;

  /// No description provided for @sessionsResponses.
  ///
  /// In en, this message translates to:
  /// **'Responses'**
  String get sessionsResponses;

  /// No description provided for @sessionsMemberPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get sessionsMemberPending;

  /// No description provided for @sessionsReminders.
  ///
  /// In en, this message translates to:
  /// **'Email reminders'**
  String get sessionsReminders;

  /// No description provided for @sessionsRemindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no pending reminders.'**
  String get sessionsRemindersEmpty;

  /// No description provided for @sessionsReminderDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery: {when}'**
  String sessionsReminderDelivery(String when);

  /// No description provided for @sessionsSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get sessionsSummary;

  /// No description provided for @sessionsSummaryEmptyDm.
  ///
  /// In en, this message translates to:
  /// **'No summary yet.'**
  String get sessionsSummaryEmptyDm;

  /// No description provided for @sessionsSummaryEmptyPlayer.
  ///
  /// In en, this message translates to:
  /// **'There is no summary of this session yet.'**
  String get sessionsSummaryEmptyPlayer;

  /// No description provided for @sessionsNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get sessionsNextTitle;

  /// No description provided for @sessionsConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 confirmed} other{{count} confirmed}}'**
  String sessionsConfirmed(int count);

  /// No description provided for @sessionsOpenTable.
  ///
  /// In en, this message translates to:
  /// **'Open the table'**
  String get sessionsOpenTable;

  /// No description provided for @sessionsOpenCampaign.
  ///
  /// In en, this message translates to:
  /// **'Open the campaign'**
  String get sessionsOpenCampaign;

  /// No description provided for @sessionsOpenCharacter.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String sessionsOpenCharacter(String name);

  /// No description provided for @sessionsNoticeIntro.
  ///
  /// In en, this message translates to:
  /// **'An email will be sent now to the members who have it enabled.'**
  String get sessionsNoticeIntro;

  /// No description provided for @sessionsNoticeSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get sessionsNoticeSubject;

  /// No description provided for @sessionsNoticeSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the subject.'**
  String get sessionsNoticeSubjectRequired;

  /// No description provided for @sessionsNoticeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get sessionsNoticeMessage;

  /// No description provided for @sessionsNoticeMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the message.'**
  String get sessionsNoticeMessageRequired;

  /// No description provided for @sessionsNoticeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sessionsNoticeSend;

  /// No description provided for @sessionsDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sessionsDialogCancel;

  /// No description provided for @sessionsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sessionsSave;

  /// No description provided for @sessionsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get sessionsEditTitle;

  /// No description provided for @sessionsFormDmOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the {gm} can schedule sessions.'**
  String sessionsFormDmOnly(String gm);

  /// No description provided for @sessionsPickDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Session date'**
  String get sessionsPickDateHelp;

  /// No description provided for @sessionsPickTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Session time ({zone})'**
  String sessionsPickTimeHelp(String zone);

  /// No description provided for @sessionsZoneUnknown.
  ///
  /// In en, this message translates to:
  /// **'The time zone {zone} is not recognized.'**
  String sessionsZoneUnknown(String zone);

  /// No description provided for @sessionsScheduled.
  ///
  /// In en, this message translates to:
  /// **'Session scheduled.'**
  String get sessionsScheduled;

  /// No description provided for @sessionsSaved.
  ///
  /// In en, this message translates to:
  /// **'Session saved.'**
  String get sessionsSaved;

  /// No description provided for @sessionsPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get sessionsPreview;

  /// No description provided for @sessionsFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sessionsFieldTitle;

  /// No description provided for @sessionsTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get sessionsTitleRequired;

  /// No description provided for @sessionsPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get sessionsPickDate;

  /// No description provided for @sessionsPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get sessionsPickTime;

  /// No description provided for @sessionsCampaignZone.
  ///
  /// In en, this message translates to:
  /// **'Campaign time zone: {zone}'**
  String sessionsCampaignZone(String zone);

  /// No description provided for @sessionsDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the date and time.'**
  String get sessionsDateRequired;

  /// No description provided for @sessionsFieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes (optional)'**
  String get sessionsFieldDuration;

  /// No description provided for @sessionsDurationRange.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 1440 minutes.'**
  String get sessionsDurationRange;

  /// No description provided for @sessionsFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get sessionsFieldLocation;

  /// No description provided for @sessionsFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes beforehand (markdown)'**
  String get sessionsFieldNotes;

  /// No description provided for @sessionsUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get sessionsUntitled;

  /// No description provided for @sessionsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Session summary'**
  String get sessionsSummaryTitle;

  /// No description provided for @sessionsSummaryDmOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the {gm} can edit the summary.'**
  String sessionsSummaryDmOnly(String gm);

  /// No description provided for @sessionsSummaryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Summary removed.'**
  String get sessionsSummaryRemoved;

  /// No description provided for @sessionsSummarySaved.
  ///
  /// In en, this message translates to:
  /// **'Summary saved.'**
  String get sessionsSummarySaved;

  /// No description provided for @sessionsSummaryField.
  ///
  /// In en, this message translates to:
  /// **'Summary (markdown)'**
  String get sessionsSummaryField;

  /// No description provided for @sessionsSummaryHelper.
  ///
  /// In en, this message translates to:
  /// **'All the members can read it. Leave it empty to delete it.'**
  String get sessionsSummaryHelper;

  /// No description provided for @sessionsSummaryPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'No content.'**
  String get sessionsSummaryPreviewEmpty;

  /// No description provided for @sessionsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar settings'**
  String get sessionsSettingsTitle;

  /// No description provided for @sessionsSettingsZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get sessionsSettingsZone;

  /// No description provided for @sessionsUnitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get sessionsUnitHours;

  /// No description provided for @sessionsUnitMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get sessionsUnitMinutes;

  /// No description provided for @sessionsOffsetInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number greater than 0.'**
  String get sessionsOffsetInvalid;

  /// No description provided for @sessionsOffsetMax.
  ///
  /// In en, this message translates to:
  /// **'At most 30 days (720 hours).'**
  String get sessionsOffsetMax;

  /// No description provided for @sessionsOffsetDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That reminder already exists.'**
  String get sessionsOffsetDuplicate;

  /// No description provided for @sessionsOffsetLimit.
  ///
  /// In en, this message translates to:
  /// **'At most {count} reminders.'**
  String sessionsOffsetLimit(int count);

  /// No description provided for @sessionsZoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized zone. Use an IANA identifier, e.g. Europe/Madrid.'**
  String get sessionsZoneInvalid;

  /// No description provided for @sessionsZoneCustom.
  ///
  /// In en, this message translates to:
  /// **'Other zone (optional)'**
  String get sessionsZoneCustom;

  /// No description provided for @sessionsZoneCustomHint.
  ///
  /// In en, this message translates to:
  /// **'For example Asia/Tokyo'**
  String get sessionsZoneCustomHint;

  /// No description provided for @sessionsRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'They are sent before each scheduled session.'**
  String get sessionsRemindersHint;

  /// No description provided for @sessionsNoOffsets.
  ///
  /// In en, this message translates to:
  /// **'No reminders.'**
  String get sessionsNoOffsets;

  /// No description provided for @sessionsOffsetBeforeLabel.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get sessionsOffsetBeforeLabel;

  /// No description provided for @sessionsOffsetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get sessionsOffsetAdd;

  /// No description provided for @sessionErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do that in this campaign.'**
  String get sessionErrorForbidden;

  /// No description provided for @sessionErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The character or the item no longer exists, or you do not have access.'**
  String get sessionErrorNotFound;

  /// No description provided for @sessionPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no active characters in the campaign.'**
  String get sessionPickerEmpty;

  /// No description provided for @sessionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sessionCancel;

  /// No description provided for @sessionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get sessionSave;

  /// No description provided for @sessionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sessionRetry;

  /// No description provided for @sessionShopsError.
  ///
  /// In en, this message translates to:
  /// **'The shops could not be loaded. Retry'**
  String get sessionShopsError;

  /// No description provided for @sessionStashLootAdded.
  ///
  /// In en, this message translates to:
  /// **'Loot added.'**
  String get sessionStashLootAdded;

  /// No description provided for @sessionStashAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add loot'**
  String get sessionStashAddTitle;

  /// No description provided for @sessionStashCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get sessionStashCatalog;

  /// No description provided for @sessionStashCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get sessionStashCustom;

  /// No description provided for @sessionStashQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get sessionStashQuantity;

  /// No description provided for @sessionStashPickItem.
  ///
  /// In en, this message translates to:
  /// **'Pick an item'**
  String get sessionStashPickItem;

  /// No description provided for @sessionStashAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String sessionStashAddItem(String name);

  /// No description provided for @sessionStashAddToLoot.
  ///
  /// In en, this message translates to:
  /// **'Add to the loot'**
  String get sessionStashAddToLoot;

  /// No description provided for @sessionComposerTitle.
  ///
  /// In en, this message translates to:
  /// **'Secret message'**
  String get sessionComposerTitle;

  /// No description provided for @sessionComposerIntro.
  ///
  /// In en, this message translates to:
  /// **'Only the player of each chosen character will see it.'**
  String get sessionComposerIntro;

  /// No description provided for @sessionComposerNoCharacters.
  ///
  /// In en, this message translates to:
  /// **'There are no active characters.'**
  String get sessionComposerNoCharacters;

  /// No description provided for @sessionComposerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get sessionComposerMessage;

  /// No description provided for @sessionComposerMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Markdown is supported'**
  String get sessionComposerMarkdown;

  /// No description provided for @sessionComposerSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sessionComposerSend;

  /// No description provided for @sessionInboxTo.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String sessionInboxTo(String name);

  /// No description provided for @sessionInboxClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sessionInboxClose;

  /// No description provided for @sessionInboxFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String sessionInboxFrom(String name);

  /// No description provided for @sessionInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages from the {gm}'**
  String sessionInboxTitle(String gm);

  /// No description provided for @sessionInboxRetry.
  ///
  /// In en, this message translates to:
  /// **'{error} Retry'**
  String sessionInboxRetry(String error);

  /// No description provided for @sessionInboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'The {gm} has not sent you any messages yet.'**
  String sessionInboxEmpty(String gm);

  /// No description provided for @sessionInboxItem.
  ///
  /// In en, this message translates to:
  /// **'To {name} · {from}'**
  String sessionInboxItem(String name, String from);

  /// No description provided for @sessionStashMoneyAdded.
  ///
  /// In en, this message translates to:
  /// **'{Currency} added to the loot.'**
  String sessionStashMoneyAdded(String currency, String Currency);

  /// No description provided for @sessionStashMoneyWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'{Currency} withdrawn from the loot.'**
  String sessionStashMoneyWithdrawn(String currency, String Currency);

  /// No description provided for @sessionStashSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split {currency}'**
  String sessionStashSplitTitle(String currency, String Currency);

  /// No description provided for @sessionStashSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get sessionStashSplit;

  /// No description provided for @sessionStashMoneySplit.
  ///
  /// In en, this message translates to:
  /// **'{Currency} split.'**
  String sessionStashMoneySplit(String currency, String Currency);

  /// No description provided for @sessionStashPlayersCanTake.
  ///
  /// In en, this message translates to:
  /// **'Players can now take items from the loot.'**
  String get sessionStashPlayersCanTake;

  /// No description provided for @sessionStashDmOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the {gm} splits the loot.'**
  String sessionStashDmOnly(String gm);

  /// No description provided for @sessionStashTakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Take from the loot'**
  String get sessionStashTakeTitle;

  /// No description provided for @sessionStashTakeMessage.
  ///
  /// In en, this message translates to:
  /// **'Move \"{name}\" to your inventory?'**
  String sessionStashTakeMessage(String name);

  /// No description provided for @sessionStashTake.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get sessionStashTake;

  /// No description provided for @sessionStashTaken.
  ///
  /// In en, this message translates to:
  /// **'Added to your inventory.'**
  String get sessionStashTaken;

  /// No description provided for @sessionStashGiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give to…'**
  String get sessionStashGiveTitle;

  /// No description provided for @sessionStashPick.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get sessionStashPick;

  /// No description provided for @sessionStashGiveMessage.
  ///
  /// In en, this message translates to:
  /// **'How many units of \"{name}\"?'**
  String sessionStashGiveMessage(String name);

  /// No description provided for @sessionStashGive.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get sessionStashGive;

  /// No description provided for @sessionStashGiven.
  ///
  /// In en, this message translates to:
  /// **'Given to {name}.'**
  String sessionStashGiven(String name);

  /// No description provided for @sessionStashUpdated.
  ///
  /// In en, this message translates to:
  /// **'Loot updated.'**
  String get sessionStashUpdated;

  /// No description provided for @sessionStashRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from the loot'**
  String get sessionStashRemoveTitle;

  /// No description provided for @sessionStashRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from the party loot?'**
  String sessionStashRemoveMessage(String name);

  /// No description provided for @sessionStashRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get sessionStashRemove;

  /// No description provided for @sessionStashRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the loot.'**
  String get sessionStashRemoved;

  /// No description provided for @sessionStashTitle.
  ///
  /// In en, this message translates to:
  /// **'Party loot'**
  String get sessionStashTitle;

  /// No description provided for @sessionStashMoneyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {currency}'**
  String sessionStashMoneyAdd(String currency, String Currency);

  /// No description provided for @sessionStashPlayersTake.
  ///
  /// In en, this message translates to:
  /// **'Players can take items'**
  String get sessionStashPlayersTake;

  /// No description provided for @sessionStashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The loot is empty.'**
  String get sessionStashEmpty;

  /// No description provided for @sessionStashCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges {current}/{max}'**
  String sessionStashCharges(int current, int max);

  /// No description provided for @sessionStashEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get sessionStashEdit;

  /// No description provided for @sessionStashMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Party {currency}'**
  String sessionStashMoneyTitle(String currency, String Currency);

  /// No description provided for @sessionStashGoldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount in {unit}'**
  String sessionStashGoldInvalid(String unit);

  /// No description provided for @sessionStashGoldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount ({unit})'**
  String sessionStashGoldAmount(String unit);

  /// No description provided for @sessionStashGoldNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative to withdraw'**
  String get sessionStashGoldNegative;

  /// No description provided for @sessionStashQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 up.'**
  String get sessionStashQuantityInvalid;

  /// No description provided for @sessionStashNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sessionStashNotes;

  /// No description provided for @sessionDmRollsHistory.
  ///
  /// In en, this message translates to:
  /// **'Roll history'**
  String get sessionDmRollsHistory;

  /// No description provided for @sessionDmRolls.
  ///
  /// In en, this message translates to:
  /// **'Rolls'**
  String get sessionDmRolls;

  /// No description provided for @sessionDmRollsAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get sessionDmRollsAll;

  /// No description provided for @sessionDmSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to the table'**
  String get sessionDmSent;

  /// No description provided for @sessionDmSentEmpty.
  ///
  /// In en, this message translates to:
  /// **'What you send to the table shows up here.'**
  String get sessionDmSentEmpty;

  /// No description provided for @sessionDmSentLine.
  ///
  /// In en, this message translates to:
  /// **'{title} → {character}'**
  String sessionDmSentLine(String title, String character);

  /// No description provided for @sessionDmSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {time}'**
  String sessionDmSentAt(String time);

  /// No description provided for @sessionDmSeenAt.
  ///
  /// In en, this message translates to:
  /// **'Seen {time}'**
  String sessionDmSeenAt(String time);

  /// No description provided for @sessionDmReadAt.
  ///
  /// In en, this message translates to:
  /// **'Read {time}'**
  String sessionDmReadAt(String time);

  /// No description provided for @sessionDmCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed {time}'**
  String sessionDmCompletedAt(String time);

  /// No description provided for @sessionDmShopOpened.
  ///
  /// In en, this message translates to:
  /// **'{name} is open.'**
  String sessionDmShopOpened(String name);

  /// No description provided for @sessionDmShopClosed.
  ///
  /// In en, this message translates to:
  /// **'{name} is closed.'**
  String sessionDmShopClosed(String name);

  /// No description provided for @sessionDmShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get sessionDmShops;

  /// No description provided for @sessionDmNoShops.
  ///
  /// In en, this message translates to:
  /// **'There are no shops in this campaign yet.'**
  String get sessionDmNoShops;

  /// No description provided for @sessionDmShopOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get sessionDmShopOpen;

  /// No description provided for @sessionDmShopClosedState.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get sessionDmShopClosedState;

  /// No description provided for @sessionDmShopOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open shop'**
  String get sessionDmShopOpenTooltip;

  /// No description provided for @sessionDmRestApproved.
  ///
  /// In en, this message translates to:
  /// **'Rest approved for {name}.'**
  String sessionDmRestApproved(String name);

  /// No description provided for @sessionDmRestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rest rejected for {name}.'**
  String sessionDmRestRejected(String name);

  /// No description provided for @sessionDmReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get sessionDmReject;

  /// No description provided for @sessionDmApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get sessionDmApprove;

  /// No description provided for @sessionDmRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved.'**
  String get sessionDmRequestApproved;

  /// No description provided for @sessionDmPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get sessionDmPending;

  /// No description provided for @sessionDmChangeRequests.
  ///
  /// In en, this message translates to:
  /// **'See change requests ({count})'**
  String sessionDmChangeRequests(int count);

  /// No description provided for @sessionDmSeeLess.
  ///
  /// In en, this message translates to:
  /// **'See less'**
  String get sessionDmSeeLess;

  /// No description provided for @sessionDmSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String sessionDmSeeAll(int count);

  /// No description provided for @sessionDmReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get sessionDmReview;

  /// No description provided for @sessionPlayerCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get sessionPlayerCombat;

  /// No description provided for @sessionPlayerDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get sessionPlayerDetail;

  /// No description provided for @sessionPlayerCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get sessionPlayerCharacter;

  /// No description provided for @sessionPlayerNoCharacter.
  ///
  /// In en, this message translates to:
  /// **'You have no character in this campaign'**
  String get sessionPlayerNoCharacter;

  /// No description provided for @sessionPlayerCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Create one and send it to the {gm} to activate it.'**
  String sessionPlayerCreateHint(String gm);

  /// No description provided for @sessionPlayerDraftsHint.
  ///
  /// In en, this message translates to:
  /// **'Your drafts will appear here when the {gm} activates them.'**
  String sessionPlayerDraftsHint(String gm);

  /// No description provided for @sessionPlayerCreate.
  ///
  /// In en, this message translates to:
  /// **'Create character'**
  String get sessionPlayerCreate;

  /// No description provided for @sessionPlayerDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get sessionPlayerDrafts;

  /// No description provided for @sessionPlayerOpenShops.
  ///
  /// In en, this message translates to:
  /// **'Open shops'**
  String get sessionPlayerOpenShops;

  /// No description provided for @sessionPlayerNoShops.
  ///
  /// In en, this message translates to:
  /// **'There are no open shops.'**
  String get sessionPlayerNoShops;

  /// No description provided for @elementUsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Uses of {title}'**
  String elementUsesTitle(String title);

  /// No description provided for @availableNowFilter.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNowFilter;

  /// No description provided for @conditionedEntryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available now'**
  String get conditionedEntryUnavailable;

  /// No description provided for @expandableEntryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No description.'**
  String get expandableEntryEmpty;

  /// No description provided for @campaignRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get campaignRoleOwner;

  /// No description provided for @campaignRoleDm.
  ///
  /// In en, this message translates to:
  /// **'{gm}'**
  String campaignRoleDm(String gm);

  /// No description provided for @campaignRolePlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get campaignRolePlayer;

  /// No description provided for @campaignConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get campaignConfirmCancel;

  /// No description provided for @campaignCharactersPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Pick a character to see their sheet.'**
  String get campaignCharactersPlaceholder;

  /// No description provided for @addMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMemberTitle;

  /// No description provided for @addMemberSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by email or name'**
  String get addMemberSearchHint;

  /// No description provided for @addMemberMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters to search.'**
  String get addMemberMinChars;

  /// No description provided for @addMemberNoResults.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get addMemberNoResults;

  /// No description provided for @addMemberAsRole.
  ///
  /// In en, this message translates to:
  /// **'They will be added as {role}.'**
  String addMemberAsRole(String role);

  /// No description provided for @addMemberCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get addMemberCancel;

  /// No description provided for @archiveErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only the campaign owner or an administrator can export it.'**
  String get archiveErrorForbidden;

  /// No description provided for @archiveErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large for this server.'**
  String get archiveErrorTooLarge;

  /// No description provided for @archiveProgressPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get archiveProgressPreparing;

  /// No description provided for @archiveExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Exporting the campaign'**
  String get archiveExportTitle;

  /// No description provided for @archiveExported.
  ///
  /// In en, this message translates to:
  /// **'Campaign exported ({size}).'**
  String archiveExported(String size);

  /// No description provided for @archiveReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading the file'**
  String get archiveReadingTitle;

  /// No description provided for @archiveImportingTitle.
  ///
  /// In en, this message translates to:
  /// **'Importing the campaign'**
  String get archiveImportingTitle;

  /// No description provided for @archiveImported.
  ///
  /// In en, this message translates to:
  /// **'Campaign “{name}” imported.'**
  String archiveImported(String name);

  /// No description provided for @archivePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import “{name}”'**
  String archivePreviewTitle(String name);

  /// No description provided for @archivePreviewIntro.
  ///
  /// In en, this message translates to:
  /// **'A new campaign is created and you become its owner. Users do not travel: you assign each character to a member afterwards.'**
  String get archivePreviewIntro;

  /// No description provided for @archivePreviewContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get archivePreviewContent;

  /// No description provided for @archivePreviewUnassigned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character will be left unassigned.} other{{count} characters will be left unassigned.}}'**
  String archivePreviewUnassigned(int count);

  /// No description provided for @archivePreviewPacks.
  ///
  /// In en, this message translates to:
  /// **'Content packs'**
  String get archivePreviewPacks;

  /// No description provided for @archivePreviewMissingPacks.
  ///
  /// In en, this message translates to:
  /// **'This server does not have every content pack of the campaign. You can import it anyway: what depends on them will appear for you to replace.'**
  String get archivePreviewMissingPacks;

  /// No description provided for @archivePreviewCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get archivePreviewCancel;

  /// No description provided for @archivePreviewImportWithoutPacks.
  ///
  /// In en, this message translates to:
  /// **'Import without those packs'**
  String get archivePreviewImportWithoutPacks;

  /// No description provided for @archivePreviewImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get archivePreviewImport;

  /// No description provided for @archivePackInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get archivePackInstalled;

  /// No description provided for @archivePackMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing on this server'**
  String get archivePackMissing;

  /// No description provided for @archivePackVersion.
  ///
  /// In en, this message translates to:
  /// **'This server has version {version}'**
  String archivePackVersion(String version);

  /// No description provided for @archiveCountCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get archiveCountCharacters;

  /// No description provided for @archiveCountCharacterItems.
  ///
  /// In en, this message translates to:
  /// **'Character items'**
  String get archiveCountCharacterItems;

  /// No description provided for @archiveCountItemTemplates.
  ///
  /// In en, this message translates to:
  /// **'Custom items'**
  String get archiveCountItemTemplates;

  /// No description provided for @archiveCountShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get archiveCountShops;

  /// No description provided for @archiveCountStashItems.
  ///
  /// In en, this message translates to:
  /// **'Stash items'**
  String get archiveCountStashItems;

  /// No description provided for @archiveCountTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get archiveCountTransactions;

  /// No description provided for @archiveCountLore.
  ///
  /// In en, this message translates to:
  /// **'Lore entries'**
  String get archiveCountLore;

  /// No description provided for @archiveCountMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get archiveCountMaps;

  /// No description provided for @archiveCountMapPins.
  ///
  /// In en, this message translates to:
  /// **'Map pins'**
  String get archiveCountMapPins;

  /// No description provided for @archiveCountSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get archiveCountSessions;

  /// No description provided for @archiveCountMessages.
  ///
  /// In en, this message translates to:
  /// **'Secret messages'**
  String get archiveCountMessages;

  /// No description provided for @archiveCountCampaignDocuments.
  ///
  /// In en, this message translates to:
  /// **'Recommended documents'**
  String get archiveCountCampaignDocuments;

  /// No description provided for @archiveCountFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get archiveCountFiles;

  /// No description provided for @assignCharactersTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign characters'**
  String get assignCharactersTitle;

  /// No description provided for @assignCharactersNpc.
  ///
  /// In en, this message translates to:
  /// **'{name} stays as an NPC.'**
  String assignCharactersNpc(String name);

  /// No description provided for @assignCharactersAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} assigned.'**
  String assignCharactersAssigned(String name);

  /// No description provided for @assignCharactersOnlyPlayers.
  ///
  /// In en, this message translates to:
  /// **'Only a player of the campaign can be assigned.'**
  String get assignCharactersOnlyPlayers;

  /// No description provided for @assignCharactersIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which player runs each character. Whoever ran it on the other server appears only as a hint.'**
  String get assignCharactersIntro;

  /// No description provided for @assignCharactersNoPlayers.
  ///
  /// In en, this message translates to:
  /// **'There are no players in the campaign yet: invite them from Members and come back here.'**
  String get assignCharactersNoPlayers;

  /// No description provided for @assignCharactersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite players'**
  String get assignCharactersInvite;

  /// No description provided for @assignCharactersAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every character has a player.'**
  String get assignCharactersAllAssigned;

  /// No description provided for @assignCharactersPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previously played by {name}'**
  String assignCharactersPrevious(String name);

  /// No description provided for @assignCharactersPlayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get assignCharactersPlayerLabel;

  /// No description provided for @assignCharactersLeaveNpc.
  ///
  /// In en, this message translates to:
  /// **'Leave as NPC'**
  String get assignCharactersLeaveNpc;

  /// No description provided for @assignCharactersFinish.
  ///
  /// In en, this message translates to:
  /// **'Go to the campaign'**
  String get assignCharactersFinish;

  /// No description provided for @unassignedBannerText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 character unassigned} other{{count} characters unassigned}}'**
  String unassignedBannerText(int count);

  /// No description provided for @unassignedBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get unassignedBannerAction;

  /// No description provided for @transferOwnershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get transferOwnershipTitle;

  /// No description provided for @transferOwnershipNoMembers.
  ///
  /// In en, this message translates to:
  /// **'Add another campaign member first so you can transfer ownership to them.'**
  String get transferOwnershipNoMembers;

  /// No description provided for @transferOwnershipClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get transferOwnershipClose;

  /// No description provided for @transferOwnershipBadTarget.
  ///
  /// In en, this message translates to:
  /// **'The target must be another member of the campaign.'**
  String get transferOwnershipBadTarget;

  /// No description provided for @transferOwnershipNewOwner.
  ///
  /// In en, this message translates to:
  /// **'New owner'**
  String get transferOwnershipNewOwner;

  /// No description provided for @transferOwnershipMyRole.
  ///
  /// In en, this message translates to:
  /// **'Your role after transferring'**
  String get transferOwnershipMyRole;

  /// No description provided for @transferOwnershipCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get transferOwnershipCancel;

  /// No description provided for @transferOwnershipSubmit.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferOwnershipSubmit;

  /// No description provided for @membersInvitationSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {name} as {role}.'**
  String membersInvitationSent(String name, String role);

  /// No description provided for @membersAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'That person is already a member or has a pending invitation.'**
  String get membersAlreadyMember;

  /// No description provided for @membersInvitationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invitation to {name} cancelled.'**
  String membersInvitationCancelled(String name);

  /// No description provided for @membersRoleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role updated.'**
  String get membersRoleUpdated;

  /// No description provided for @membersRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer a member of the campaign.'**
  String membersRemoved(String name);

  /// No description provided for @membersCannotRemoveOwner.
  ///
  /// In en, this message translates to:
  /// **'The campaign owner cannot be removed.'**
  String get membersCannotRemoveOwner;

  /// No description provided for @membersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get membersInvite;

  /// No description provided for @membersPendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get membersPendingInvitations;

  /// No description provided for @membersInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'{role} · invited by {name}'**
  String membersInvitedBy(String role, String name);

  /// No description provided for @membersCancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get membersCancelInvitation;

  /// No description provided for @membersYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String membersYou(String name);

  /// No description provided for @membersChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get membersChangeRole;

  /// No description provided for @membersRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get membersRemove;

  /// No description provided for @membersRoleOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s role'**
  String membersRoleOf(String name);

  /// No description provided for @campaignFormSystem.
  ///
  /// In en, this message translates to:
  /// **'Game system: {name}'**
  String campaignFormSystem(String name);

  /// No description provided for @campaignFormSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'Game system'**
  String get campaignFormSystemLabel;

  /// No description provided for @campaignFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get campaignFormName;

  /// No description provided for @campaignFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get campaignFormNameRequired;

  /// No description provided for @campaignFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get campaignFormDescription;

  /// No description provided for @campaignFormCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get campaignFormCancel;

  /// No description provided for @campaignInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Invalid data. Check the name and description.'**
  String get campaignInvalidData;

  /// No description provided for @campaignsNew.
  ///
  /// In en, this message translates to:
  /// **'New campaign'**
  String get campaignsNew;

  /// No description provided for @campaignsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get campaignsCreate;

  /// No description provided for @campaignsCreated.
  ///
  /// In en, this message translates to:
  /// **'Campaign created.'**
  String get campaignsCreated;

  /// No description provided for @campaignsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get campaignsRetry;

  /// No description provided for @campaignsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have no campaigns yet'**
  String get campaignsEmptyTitle;

  /// No description provided for @campaignsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create one to run it or import one you already have. If your {gm} invites you, you will see it here.'**
  String campaignsEmptyMessage(String gm);

  /// No description provided for @campaignsImport.
  ///
  /// In en, this message translates to:
  /// **'Import campaign'**
  String get campaignsImport;

  /// No description provided for @campaignsYours.
  ///
  /// In en, this message translates to:
  /// **'Your campaigns'**
  String get campaignsYours;

  /// No description provided for @campaignCardToApprove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to approve} other{{count} to approve}}'**
  String campaignCardToApprove(int count);

  /// No description provided for @campaignCardToDo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to do} other{{count} to do}}'**
  String campaignCardToDo(int count);

  /// No description provided for @campaignCardDm.
  ///
  /// In en, this message translates to:
  /// **'You run it'**
  String get campaignCardDm;

  /// No description provided for @campaignCardDmPlayers.
  ///
  /// In en, this message translates to:
  /// **'You run it · {count, plural, =1{1 player} other{{count} players}}'**
  String campaignCardDmPlayers(int count);

  /// No description provided for @campaignCardPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get campaignCardPlayer;

  /// No description provided for @campaignCardPlayerNoCharacter.
  ///
  /// In en, this message translates to:
  /// **'Player · no character'**
  String get campaignCardPlayerNoCharacter;

  /// No description provided for @campaignInvitationJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {name}.'**
  String campaignInvitationJoined(String name);

  /// No description provided for @campaignInvitationGone.
  ///
  /// In en, this message translates to:
  /// **'The invitation no longer exists.'**
  String get campaignInvitationGone;

  /// No description provided for @campaignInvitationAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this campaign.'**
  String get campaignInvitationAlreadyMember;

  /// No description provided for @campaignInvitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined.'**
  String get campaignInvitationDeclined;

  /// No description provided for @campaignInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation to {name}'**
  String campaignInvitationTitle(String name);

  /// No description provided for @campaignInvitationBody.
  ///
  /// In en, this message translates to:
  /// **'{name} invites you as {role}.'**
  String campaignInvitationBody(String name, String role);

  /// No description provided for @campaignInvitationDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get campaignInvitationDecline;

  /// No description provided for @campaignInvitationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get campaignInvitationAccept;

  /// No description provided for @campaignGeneralMeta.
  ///
  /// In en, this message translates to:
  /// **'Owner: {owner} · Your role: {role}'**
  String campaignGeneralMeta(String owner, String role);

  /// No description provided for @campaignGeneralSystem.
  ///
  /// In en, this message translates to:
  /// **'Game system: {name}'**
  String campaignGeneralSystem(String name);

  /// No description provided for @campaignGeneralSections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get campaignGeneralSections;

  /// No description provided for @campaignSectionCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get campaignSectionCharacters;

  /// No description provided for @campaignSectionLore.
  ///
  /// In en, this message translates to:
  /// **'Lore'**
  String get campaignSectionLore;

  /// No description provided for @campaignSectionMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get campaignSectionMaps;

  /// No description provided for @campaignSectionSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get campaignSectionSessions;

  /// No description provided for @campaignSectionJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get campaignSectionJournal;

  /// No description provided for @campaignSectionMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get campaignSectionMembers;

  /// No description provided for @campaignSectionShops.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get campaignSectionShops;

  /// No description provided for @campaignSectionLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get campaignSectionLibrary;

  /// No description provided for @campaignSectionItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get campaignSectionItems;

  /// No description provided for @campaignSectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get campaignSectionSettings;

  /// No description provided for @campaignSectionLorePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Pick an entry to read it.'**
  String get campaignSectionLorePlaceholder;

  /// No description provided for @campaignSectionMapsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Pick a map to view it.'**
  String get campaignSectionMapsPlaceholder;

  /// No description provided for @campaignSectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get campaignSectionRetry;

  /// No description provided for @campaignSettingsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit campaign'**
  String get campaignSettingsEditTitle;

  /// No description provided for @campaignSettingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get campaignSettingsSave;

  /// No description provided for @campaignSettingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Campaign updated.'**
  String get campaignSettingsUpdated;

  /// No description provided for @campaignSettingsCalendarSaved.
  ///
  /// In en, this message translates to:
  /// **'Calendar settings saved.'**
  String get campaignSettingsCalendarSaved;

  /// No description provided for @campaignSettingsCalendarInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid time zone or reminders.'**
  String get campaignSettingsCalendarInvalid;

  /// No description provided for @campaignSettingsOwnershipTransferred.
  ///
  /// In en, this message translates to:
  /// **'Ownership transferred to {name}.'**
  String campaignSettingsOwnershipTransferred(String name);

  /// No description provided for @campaignSettingsLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the campaign'**
  String get campaignSettingsLeaveTitle;

  /// No description provided for @campaignSettingsLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave \"{name}\"? You will lose access to it.'**
  String campaignSettingsLeaveMessage(String name);

  /// No description provided for @campaignSettingsLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get campaignSettingsLeaveConfirm;

  /// No description provided for @campaignSettingsLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the campaign.'**
  String get campaignSettingsLeft;

  /// No description provided for @campaignSettingsOwnerMustTransfer.
  ///
  /// In en, this message translates to:
  /// **'The owner must transfer ownership before leaving.'**
  String get campaignSettingsOwnerMustTransfer;

  /// No description provided for @campaignSettingsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete campaign'**
  String get campaignSettingsDeleteTitle;

  /// No description provided for @campaignSettingsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? All its data will be erased and this cannot be undone.'**
  String campaignSettingsDeleteMessage(String name);

  /// No description provided for @campaignSettingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get campaignSettingsDeleteConfirm;

  /// No description provided for @campaignSettingsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Campaign deleted.'**
  String get campaignSettingsDeleted;

  /// No description provided for @campaignSettingsMeta.
  ///
  /// In en, this message translates to:
  /// **'Owner: {owner} · Your role: {role}'**
  String campaignSettingsMeta(String owner, String role);

  /// No description provided for @campaignSettingsNoDescription.
  ///
  /// In en, this message translates to:
  /// **'This campaign has no description.'**
  String get campaignSettingsNoDescription;

  /// No description provided for @campaignSettingsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone: {zone}'**
  String campaignSettingsTimeZone(String zone);

  /// No description provided for @campaignSettingsNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No email reminders.'**
  String get campaignSettingsNoReminders;

  /// No description provided for @campaignSettingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders: {list}.'**
  String campaignSettingsReminders(String list);

  /// No description provided for @campaignSettingsCalendarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Calendar settings'**
  String get campaignSettingsCalendarTooltip;

  /// No description provided for @campaignSettingsDocuments.
  ///
  /// In en, this message translates to:
  /// **'Recommended documents'**
  String get campaignSettingsDocuments;

  /// No description provided for @campaignSettingsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get campaignSettingsEdit;

  /// No description provided for @campaignSettingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export campaign'**
  String get campaignSettingsExport;

  /// No description provided for @campaignSettingsTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get campaignSettingsTransfer;

  /// No description provided for @campaignSettingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete campaign'**
  String get campaignSettingsDelete;

  /// No description provided for @campaignSettingsLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the campaign'**
  String get campaignSettingsLeave;

  /// No description provided for @campaignShellRemoved.
  ///
  /// In en, this message translates to:
  /// **'You are no longer part of {campaign}'**
  String campaignShellRemoved(String campaign);

  /// No description provided for @campaignShellView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get campaignShellView;

  /// No description provided for @campaignShellDmMessage.
  ///
  /// In en, this message translates to:
  /// **'Message from the {gm}'**
  String campaignShellDmMessage(String gm);

  /// No description provided for @campaignShellActivateAccepted.
  ///
  /// In en, this message translates to:
  /// **'The {gm} accepted your character {character}{suffix}'**
  String campaignShellActivateAccepted(String character, String suffix, String gm);

  /// No description provided for @campaignShellActivateRejected.
  ///
  /// In en, this message translates to:
  /// **'The {gm} rejected your character {character}{suffix}'**
  String campaignShellActivateRejected(String character, String suffix, String gm);

  /// No description provided for @campaignShellRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'The {gm} accepted your request ({type}) for {character}{suffix}'**
  String campaignShellRequestAccepted(String type, String character, String suffix, String gm);

  /// No description provided for @campaignShellRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'The {gm} rejected your request ({type}) for {character}{suffix}'**
  String campaignShellRequestRejected(String type, String character, String suffix, String gm);

  /// No description provided for @campaignShellMenuChangeRequests.
  ///
  /// In en, this message translates to:
  /// **'Change requests'**
  String get campaignShellMenuChangeRequests;

  /// No description provided for @campaignShellMenuTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get campaignShellMenuTransactions;

  /// No description provided for @campaignShellMenuSettings.
  ///
  /// In en, this message translates to:
  /// **'Campaign settings'**
  String get campaignShellMenuSettings;

  /// No description provided for @campaignShellMenuDocuments.
  ///
  /// In en, this message translates to:
  /// **'Recommended documents'**
  String get campaignShellMenuDocuments;

  /// No description provided for @campaignShellDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get campaignShellDefaultName;

  /// No description provided for @campaignShellHomeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaignShellHomeTooltip;

  /// No description provided for @campaignShellMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get campaignShellMoreOptions;

  /// No description provided for @campaignShellRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get campaignShellRetry;

  /// No description provided for @campaignShellRoleDm.
  ///
  /// In en, this message translates to:
  /// **'{gm} table'**
  String campaignShellRoleDm(String gm);

  /// No description provided for @campaignShellRolePlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get campaignShellRolePlayer;

  /// No description provided for @campaignShellMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get campaignShellMessages;

  /// No description provided for @campaignShellToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get campaignShellToApprove;

  /// No description provided for @campaignShellNavDm.
  ///
  /// In en, this message translates to:
  /// **'{gm} table'**
  String campaignShellNavDm(String gm);

  /// No description provided for @campaignShellNavPlayer.
  ///
  /// In en, this message translates to:
  /// **'My session'**
  String get campaignShellNavPlayer;

  /// No description provided for @campaignShellNavCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get campaignShellNavCharacters;

  /// No description provided for @campaignShellNavGeneral.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get campaignShellNavGeneral;

  /// No description provided for @sheetEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit sheet'**
  String get sheetEditorTitle;

  /// No description provided for @sheetEditorRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sheetEditorRetry;

  /// No description provided for @notesTabNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTabNotes;

  /// No description provided for @notesTabNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes.'**
  String get notesTabNoNotes;

  /// No description provided for @notesTabBackstory.
  ///
  /// In en, this message translates to:
  /// **'Character backstory'**
  String get notesTabBackstory;

  /// No description provided for @notesTabNoBackstory.
  ///
  /// In en, this message translates to:
  /// **'No backstory.'**
  String get notesTabNoBackstory;

  /// No description provided for @changeOwnerCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get changeOwnerCurrent;

  /// No description provided for @changeOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}’s player'**
  String changeOwnerTitle(String name);

  /// No description provided for @changeOwnerNoPlayers.
  ///
  /// In en, this message translates to:
  /// **'There are no players in the campaign.'**
  String get changeOwnerNoPlayers;

  /// No description provided for @changeOwnerNpc.
  ///
  /// In en, this message translates to:
  /// **'Turn into NPC'**
  String get changeOwnerNpc;

  /// No description provided for @changeOwnerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get changeOwnerCancel;

  /// No description provided for @measuresError.
  ///
  /// In en, this message translates to:
  /// **'{label} must be a whole number between {min} and {max} {unit}'**
  String measuresError(String label, int min, int max, String unit);

  /// No description provided for @measuresHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'The height'**
  String get measuresHeightLabel;

  /// No description provided for @measuresWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'The weight'**
  String get measuresWeightLabel;

  /// No description provided for @heightWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Height and weight'**
  String get heightWeightTitle;

  /// No description provided for @newCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get newCharacterTitle;

  /// No description provided for @newCharacterName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get newCharacterName;

  /// No description provided for @newCharacterNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get newCharacterNameRequired;

  /// No description provided for @newCharacterFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get newCharacterFor;

  /// No description provided for @newCharacterNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC (no player)'**
  String get newCharacterNpc;

  /// No description provided for @newCharacterCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get newCharacterCancel;

  /// No description provided for @newCharacterCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get newCharacterCreate;

  /// No description provided for @characterAvatarPick.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get characterAvatarPick;

  /// No description provided for @characterAvatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove portrait'**
  String get characterAvatarRemove;

  /// No description provided for @characterAvatarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Portrait updated.'**
  String get characterAvatarUpdated;

  /// No description provided for @characterAvatarRemoved.
  ///
  /// In en, this message translates to:
  /// **'Portrait removed.'**
  String get characterAvatarRemoved;

  /// No description provided for @characterAvatarChange.
  ///
  /// In en, this message translates to:
  /// **'Change portrait'**
  String get characterAvatarChange;

  /// No description provided for @characterDetailInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get characterDetailInventory;

  /// No description provided for @characterDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get characterDetailNotes;

  /// No description provided for @characterDetailSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get characterDetailSession;

  /// No description provided for @charactersTabNew.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get charactersTabNew;

  /// No description provided for @charactersTabRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get charactersTabRetry;

  /// No description provided for @charactersTabCreated.
  ///
  /// In en, this message translates to:
  /// **'Character created.'**
  String get charactersTabCreated;

  /// No description provided for @charactersTabEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'There are no characters in this campaign yet'**
  String get charactersTabEmptyTitle;

  /// No description provided for @charactersTabEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Create yours with \"New character\": the wizard guides you step by step.'**
  String get charactersTabEmptyMessage;

  /// No description provided for @charactersTabMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get charactersTabMore;

  /// No description provided for @charactersTabQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick create (NPC)'**
  String get charactersTabQuick;

  /// No description provided for @charactersTabMine.
  ///
  /// In en, this message translates to:
  /// **'Your characters'**
  String get charactersTabMine;

  /// No description provided for @charactersTabParty.
  ///
  /// In en, this message translates to:
  /// **'The party'**
  String get charactersTabParty;

  /// No description provided for @charactersTabNpcs.
  ///
  /// In en, this message translates to:
  /// **'NPCs'**
  String get charactersTabNpcs;

  /// No description provided for @characterCardNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get characterCardNpc;

  /// No description provided for @characterCardNoPlayer.
  ///
  /// In en, this message translates to:
  /// **'No player'**
  String get characterCardNoPlayer;

  /// No description provided for @characterCardPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player: {name}'**
  String characterCardPlayer(String name);

  /// No description provided for @characterCardUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get characterCardUnknown;

  /// No description provided for @characterPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get characterPageTitle;

  /// No description provided for @characterPageRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get characterPageRetry;

  /// No description provided for @characterPageDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete character'**
  String get characterPageDeleteTitle;

  /// No description provided for @characterPageDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This cannot be undone.'**
  String characterPageDeleteMessage(String name);

  /// No description provided for @characterPageDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get characterPageDeleteConfirm;

  /// No description provided for @characterPageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Character deleted.'**
  String get characterPageDeleted;

  /// No description provided for @characterPageOwnerNpc.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an NPC.'**
  String characterPageOwnerNpc(String name);

  /// No description provided for @characterPageOwnerChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} now belongs to {owner}.'**
  String characterPageOwnerChanged(String name, String owner);

  /// No description provided for @characterPageSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Sent to the {gm} for approval'**
  String characterPageSubmitted(String gm);

  /// No description provided for @characterPageActivated.
  ///
  /// In en, this message translates to:
  /// **'Character activated.'**
  String get characterPageActivated;

  /// No description provided for @characterPageTabCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get characterPageTabCombat;

  /// No description provided for @characterPageTabDetail.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get characterPageTabDetail;

  /// No description provided for @characterPageMenuOwner.
  ///
  /// In en, this message translates to:
  /// **'Change player'**
  String get characterPageMenuOwner;

  /// No description provided for @characterPageMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get characterPageMenuDelete;

  /// No description provided for @characterHeaderNpc.
  ///
  /// In en, this message translates to:
  /// **'NPC'**
  String get characterHeaderNpc;

  /// No description provided for @characterHeaderPlayer.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get characterHeaderPlayer;

  /// No description provided for @characterHeaderPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending request} other{{count} pending requests}}'**
  String characterHeaderPending(int count);

  /// No description provided for @characterHeaderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit sheet'**
  String get characterHeaderEdit;

  /// No description provided for @characterHeaderSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send to {gm}'**
  String characterHeaderSubmit(String gm);

  /// No description provided for @characterHeaderActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get characterHeaderActivate;

  /// No description provided for @characterDiceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get characterDiceTooltip;

  /// No description provided for @desktopLocationApp.
  ///
  /// In en, this message translates to:
  /// **'OpenTRPG'**
  String get desktopLocationApp;

  /// No description provided for @desktopLocationCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get desktopLocationCampaigns;

  /// No description provided for @desktopLocationCompendium.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get desktopLocationCompendium;

  /// No description provided for @desktopLocationDice.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get desktopLocationDice;

  /// No description provided for @desktopLocationDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get desktopLocationDocument;

  /// No description provided for @desktopLocationLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get desktopLocationLibrary;

  /// No description provided for @desktopLocationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get desktopLocationProfile;

  /// No description provided for @desktopLocationCustomization.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get desktopLocationCustomization;

  /// No description provided for @desktopLocationAttributions.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get desktopLocationAttributions;

  /// No description provided for @desktopLocationPacks.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get desktopLocationPacks;

  /// No description provided for @desktopLocationUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get desktopLocationUsers;

  /// No description provided for @desktopLocationCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get desktopLocationCharacter;

  /// No description provided for @desktopLocationCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get desktopLocationCampaign;

  /// No description provided for @desktopLocationCombatAndMap.
  ///
  /// In en, this message translates to:
  /// **'Combat and map'**
  String get desktopLocationCombatAndMap;

  /// No description provided for @desktopLocationDmTable.
  ///
  /// In en, this message translates to:
  /// **'{gm} table'**
  String desktopLocationDmTable(String gm);

  /// No description provided for @desktopLocationMySession.
  ///
  /// In en, this message translates to:
  /// **'My session'**
  String get desktopLocationMySession;

  /// No description provided for @desktopLocationCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get desktopLocationCombat;

  /// No description provided for @desktopLocationToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get desktopLocationToApprove;

  /// No description provided for @desktopLocationChangeRequests.
  ///
  /// In en, this message translates to:
  /// **'Change requests'**
  String get desktopLocationChangeRequests;

  /// No description provided for @desktopLocationNewCharacter.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get desktopLocationNewCharacter;

  /// No description provided for @desktopLocationCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get desktopLocationCharacters;

  /// No description provided for @desktopLocationMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get desktopLocationMap;

  /// No description provided for @desktopLocationNewEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get desktopLocationNewEntry;

  /// No description provided for @desktopLocationEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get desktopLocationEntry;

  /// No description provided for @desktopLocationNewSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get desktopLocationNewSession;

  /// No description provided for @desktopLocationJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get desktopLocationJournal;

  /// No description provided for @desktopLocationSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get desktopLocationSession;

  /// No description provided for @desktopLocationShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get desktopLocationShop;

  /// No description provided for @desktopLocationTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get desktopLocationTransactions;

  /// No description provided for @desktopLocationAssignCharacters.
  ///
  /// In en, this message translates to:
  /// **'Assign characters'**
  String get desktopLocationAssignCharacters;

  /// No description provided for @desktopTabNew.
  ///
  /// In en, this message translates to:
  /// **'New tab (Ctrl+T)'**
  String get desktopTabNew;

  /// No description provided for @desktopTabDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get desktopTabDuplicate;

  /// No description provided for @desktopTabCloseOthers.
  ///
  /// In en, this message translates to:
  /// **'Close the others'**
  String get desktopTabCloseOthers;

  /// No description provided for @desktopTabClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get desktopTabClose;

  /// No description provided for @desktopTabCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close (Ctrl+W)'**
  String get desktopTabCloseTooltip;

  /// No description provided for @desktopSidebarCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get desktopSidebarCampaigns;

  /// No description provided for @desktopSidebarDmTable.
  ///
  /// In en, this message translates to:
  /// **'{gm} table'**
  String desktopSidebarDmTable(String gm);

  /// No description provided for @desktopSidebarMySession.
  ///
  /// In en, this message translates to:
  /// **'My session'**
  String get desktopSidebarMySession;

  /// No description provided for @desktopSidebarGroupGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get desktopSidebarGroupGame;

  /// No description provided for @desktopSidebarGroupWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get desktopSidebarGroupWorld;

  /// No description provided for @desktopSidebarGroupTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get desktopSidebarGroupTrade;

  /// No description provided for @desktopSidebarGroupReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get desktopSidebarGroupReference;

  /// No description provided for @desktopSidebarGroupCampaign.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get desktopSidebarGroupCampaign;

  /// No description provided for @desktopSidebarCombatAndMap.
  ///
  /// In en, this message translates to:
  /// **'Combat and map'**
  String get desktopSidebarCombatAndMap;

  /// No description provided for @desktopSidebarCompendium.
  ///
  /// In en, this message translates to:
  /// **'Codex'**
  String get desktopSidebarCompendium;

  /// No description provided for @desktopSidebarDice.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get desktopSidebarDice;

  /// No description provided for @desktopSidebarLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get desktopSidebarLibrary;

  /// No description provided for @desktopSidebarProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get desktopSidebarProfile;

  /// No description provided for @desktopSidebarFold.
  ///
  /// In en, this message translates to:
  /// **'Fold the sidebar'**
  String get desktopSidebarFold;

  /// No description provided for @desktopSidebarFoldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fold the sidebar (Ctrl+B)'**
  String get desktopSidebarFoldTooltip;

  /// No description provided for @desktopSidebarUnfoldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unfold the sidebar (Ctrl+B)'**
  String get desktopSidebarUnfoldTooltip;

  /// No description provided for @desktopPickerChoose.
  ///
  /// In en, this message translates to:
  /// **'Pick a campaign'**
  String get desktopPickerChoose;

  /// No description provided for @desktopPickerAll.
  ///
  /// In en, this message translates to:
  /// **'All campaigns'**
  String get desktopPickerAll;

  /// No description provided for @desktopPickerChange.
  ///
  /// In en, this message translates to:
  /// **'Change campaign'**
  String get desktopPickerChange;

  /// No description provided for @desktopItemOpenHere.
  ///
  /// In en, this message translates to:
  /// **'Open here'**
  String get desktopItemOpenHere;

  /// No description provided for @desktopItemOpenNewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in a new tab'**
  String get desktopItemOpenNewTab;

  /// No description provided for @diceErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a dice expression, for example 2d6+3.'**
  String get diceErrorEmpty;

  /// No description provided for @diceErrorIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The expression is incomplete: a value is missing next to a sign.'**
  String get diceErrorIncomplete;

  /// No description provided for @diceErrorTooManyParts.
  ///
  /// In en, this message translates to:
  /// **'The expression has too many parts (maximum 20).'**
  String get diceErrorTooManyParts;

  /// No description provided for @diceErrorNumberTooBig.
  ///
  /// In en, this message translates to:
  /// **'The number \"{term}\" is too large.'**
  String diceErrorNumberTooBig(String term);

  /// No description provided for @diceErrorInvalidPart.
  ///
  /// In en, this message translates to:
  /// **'\"{term}\" is not a valid part. Use NdM, numbers, kh, kl, r, adv or dis.'**
  String diceErrorInvalidPart(String term);

  /// No description provided for @diceErrorCount.
  ///
  /// In en, this message translates to:
  /// **'You can roll between 1 and 100 dice per part.'**
  String get diceErrorCount;

  /// No description provided for @diceErrorSides.
  ///
  /// In en, this message translates to:
  /// **'Dice must have between 2 and 1000 sides.'**
  String get diceErrorSides;

  /// No description provided for @diceErrorUnknownModifier.
  ///
  /// In en, this message translates to:
  /// **'\"{term}\" has an unknown modifier: \"{rest}\".'**
  String diceErrorUnknownModifier(String term, String rest);

  /// No description provided for @diceErrorNoNumber.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" does not take a number.'**
  String diceErrorNoNumber(String name);

  /// No description provided for @diceErrorAdvantageRepeated.
  ///
  /// In en, this message translates to:
  /// **'You cannot combine advantage and disadvantage several times.'**
  String get diceErrorAdvantageRepeated;

  /// No description provided for @diceErrorNeedsNumber.
  ///
  /// In en, this message translates to:
  /// **'The modifier \"{name}\" needs a number, for example {name}2.'**
  String diceErrorNeedsNumber(String name);

  /// No description provided for @diceErrorKeepHighestTwice.
  ///
  /// In en, this message translates to:
  /// **'\"kh\" appears twice.'**
  String get diceErrorKeepHighestTwice;

  /// No description provided for @diceErrorKeepLowestTwice.
  ///
  /// In en, this message translates to:
  /// **'\"kl\" appears twice.'**
  String get diceErrorKeepLowestTwice;

  /// No description provided for @diceErrorRerollTwice.
  ///
  /// In en, this message translates to:
  /// **'\"r\" appears twice.'**
  String get diceErrorRerollTwice;

  /// No description provided for @diceErrorKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'You cannot combine \"kh\" and \"kl\" in the same part.'**
  String get diceErrorKeepBoth;

  /// No description provided for @diceErrorKeepRange.
  ///
  /// In en, this message translates to:
  /// **'You can only keep between 1 and {count} dice in \"{term}\".'**
  String diceErrorKeepRange(int count, String term);

  /// No description provided for @diceErrorRerollRange.
  ///
  /// In en, this message translates to:
  /// **'\"r{reroll}\" must be between 1 and {max} in \"{term}\".'**
  String diceErrorRerollRange(int reroll, int max, String term);

  /// No description provided for @diceTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice'**
  String get diceTitle;

  /// No description provided for @rollInputTooltip.
  ///
  /// In en, this message translates to:
  /// **'Roll {expression}'**
  String rollInputTooltip(String expression);

  /// No description provided for @diceSettingsPackLoaded.
  ///
  /// In en, this message translates to:
  /// **'Dice \"{name}\" loaded.'**
  String diceSettingsPackLoaded(String name);

  /// No description provided for @diceSettingsPackReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the dice pack.'**
  String get diceSettingsPackReadFailed;

  /// No description provided for @diceSettings3dTitle.
  ///
  /// In en, this message translates to:
  /// **'Dice in 3D'**
  String get diceSettings3dTitle;

  /// No description provided for @diceSettings3dSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you roll, the dice fall and show the result'**
  String get diceSettings3dSubtitle;

  /// No description provided for @diceSettingsPackLoad.
  ///
  /// In en, this message translates to:
  /// **'Load dice pack'**
  String get diceSettingsPackLoad;

  /// No description provided for @diceSettingsPackActive.
  ///
  /// In en, this message translates to:
  /// **'Dice: {name}'**
  String diceSettingsPackActive(String name);

  /// No description provided for @diceSettingsPackHint.
  ///
  /// In en, this message translates to:
  /// **'A .json file with models and texture'**
  String get diceSettingsPackHint;

  /// No description provided for @diceSettingsPackChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change it'**
  String get diceSettingsPackChange;

  /// No description provided for @diceSettingsPackRemove.
  ///
  /// In en, this message translates to:
  /// **'Back to the app dice'**
  String get diceSettingsPackRemove;

  /// No description provided for @dicePackNotJson.
  ///
  /// In en, this message translates to:
  /// **'The file is not a dice pack (JSON).'**
  String get dicePackNotJson;

  /// No description provided for @dicePackMissingParts.
  ///
  /// In en, this message translates to:
  /// **'The pack is missing the dice or the texture.'**
  String get dicePackMissingParts;

  /// No description provided for @dicePackNoDice.
  ///
  /// In en, this message translates to:
  /// **'The pack has no dice.'**
  String get dicePackNoDice;

  /// No description provided for @dicePackBadTexture.
  ///
  /// In en, this message translates to:
  /// **'The texture of the pack could not be read.'**
  String get dicePackBadTexture;

  /// No description provided for @dicePackDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Dice pack'**
  String get dicePackDefaultName;

  /// No description provided for @dicePackDieIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The d{sides} of the pack is incomplete.'**
  String dicePackDieIncomplete(int sides);

  /// No description provided for @dicePackDieBadTriangles.
  ///
  /// In en, this message translates to:
  /// **'The d{sides} of the pack has triangles out of range.'**
  String dicePackDieBadTriangles(int sides);

  /// No description provided for @dicePackDieMissingFace.
  ///
  /// In en, this message translates to:
  /// **'The d{sides} of the pack is missing face {value}.'**
  String dicePackDieMissingFace(int sides, int value);

  /// No description provided for @diceExpressionLabel.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get diceExpressionLabel;

  /// No description provided for @diceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get diceClear;

  /// No description provided for @diceModeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get diceModeNormal;

  /// No description provided for @diceModeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'Advantage'**
  String get diceModeAdvantage;

  /// No description provided for @diceModeDisadvantage.
  ///
  /// In en, this message translates to:
  /// **'Disadvantage'**
  String get diceModeDisadvantage;

  /// No description provided for @diceRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get diceRoll;

  /// No description provided for @diceFavoriteSave.
  ///
  /// In en, this message translates to:
  /// **'Save as favorite'**
  String get diceFavoriteSave;

  /// No description provided for @diceFavoriteInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid expression to save it.'**
  String get diceFavoriteInvalid;

  /// No description provided for @diceFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get diceFavorites;

  /// No description provided for @diceFavoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get diceFavoriteRemove;

  /// No description provided for @diceHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get diceHistory;

  /// No description provided for @diceHistoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get diceHistoryClear;

  /// No description provided for @diceHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not rolled any dice yet.'**
  String get diceHistoryEmpty;

  /// No description provided for @itemsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get itemsCancel;

  /// No description provided for @itemsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get itemsSave;

  /// No description provided for @itemsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get itemsRetry;

  /// No description provided for @itemsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get itemsEdit;

  /// No description provided for @itemsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get itemsDelete;

  /// No description provided for @itemsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get itemsRemove;

  /// No description provided for @itemsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get itemsQuantity;

  /// No description provided for @itemsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Item updated.'**
  String get itemsUpdated;

  /// No description provided for @itemsSentToDm.
  ///
  /// In en, this message translates to:
  /// **'Sent to the {gm} for approval'**
  String itemsSentToDm(String gm);

  /// No description provided for @itemsPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid price'**
  String get itemsPriceInvalid;

  /// No description provided for @itemsPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price ({unit})'**
  String itemsPriceLabel(String unit);

  /// No description provided for @itemsStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get itemsStock;

  /// No description provided for @itemsStockHelper.
  ///
  /// In en, this message translates to:
  /// **'Empty = unlimited'**
  String get itemsStockHelper;

  /// No description provided for @itemsStockInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid stock'**
  String get itemsStockInvalid;

  /// No description provided for @quantityDialogLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get quantityDialogLess;

  /// No description provided for @quantityDialogMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get quantityDialogMore;

  /// No description provided for @itemSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get itemSourceAll;

  /// No description provided for @itemSourceHomebrew.
  ///
  /// In en, this message translates to:
  /// **'Campaign'**
  String get itemSourceHomebrew;

  /// No description provided for @transactionTypePurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get transactionTypePurchase;

  /// No description provided for @transactionTypeSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get transactionTypeSale;

  /// No description provided for @transactionTypeStashAdd.
  ///
  /// In en, this message translates to:
  /// **'Loot added'**
  String get transactionTypeStashAdd;

  /// No description provided for @transactionTypeStashRemove.
  ///
  /// In en, this message translates to:
  /// **'Loot removed'**
  String get transactionTypeStashRemove;

  /// No description provided for @transactionTypeStashTake.
  ///
  /// In en, this message translates to:
  /// **'Taken from the loot'**
  String get transactionTypeStashTake;

  /// No description provided for @transactionTypeStashReturn.
  ///
  /// In en, this message translates to:
  /// **'Returned to the loot'**
  String get transactionTypeStashReturn;

  /// No description provided for @transactionTypeStashMoneyAdd.
  ///
  /// In en, this message translates to:
  /// **'Party {currency}'**
  String transactionTypeStashMoneyAdd(String currency, String Currency);

  /// No description provided for @transactionTypeStashMoneySplit.
  ///
  /// In en, this message translates to:
  /// **'{Currency} split'**
  String transactionTypeStashMoneySplit(String currency, String Currency);

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @transactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get transactionsEmpty;

  /// No description provided for @transactionBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String transactionBy(String name);

  /// No description provided for @shopsNew.
  ///
  /// In en, this message translates to:
  /// **'New shop'**
  String get shopsNew;

  /// No description provided for @shopsCreated.
  ///
  /// In en, this message translates to:
  /// **'Shop created.'**
  String get shopsCreated;

  /// No description provided for @shopsOpenNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} is open.'**
  String shopsOpenNotice(String name);

  /// No description provided for @shopsClosedNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} is closed.'**
  String shopsClosedNotice(String name);

  /// No description provided for @shopsEmptyDm.
  ///
  /// In en, this message translates to:
  /// **'There are no shops in this campaign yet'**
  String get shopsEmptyDm;

  /// No description provided for @shopsEmptyPlayer.
  ///
  /// In en, this message translates to:
  /// **'There are no open shops'**
  String get shopsEmptyPlayer;

  /// No description provided for @shopsBuyback.
  ///
  /// In en, this message translates to:
  /// **'Buyback {percent} %'**
  String shopsBuyback(int percent);

  /// No description provided for @shopsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shopsOpen;

  /// No description provided for @shopsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get shopsClosed;

  /// No description provided for @addItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItemTitle;

  /// No description provided for @addItemTabQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get addItemTabQuick;

  /// No description provided for @addItemTabAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get addItemTabAdvanced;

  /// No description provided for @addItemDone.
  ///
  /// In en, this message translates to:
  /// **'Item added to the inventory.'**
  String get addItemDone;

  /// No description provided for @addItemChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose an item'**
  String get addItemChoose;

  /// No description provided for @addItemAddNamed.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String addItemAddNamed(String name);

  /// No description provided for @addItemSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addItemSubmit;

  /// No description provided for @effectiveItemOverrideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Changed from the template'**
  String get effectiveItemOverrideTooltip;

  /// No description provided for @effectiveItemCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get effectiveItemCharges;

  /// No description provided for @effectiveItemNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get effectiveItemNotes;

  /// No description provided for @effectiveItemCustomNote.
  ///
  /// In en, this message translates to:
  /// **'Custom item, without a template.'**
  String get effectiveItemCustomNote;

  /// No description provided for @effectiveItemOverriddenNote.
  ///
  /// In en, this message translates to:
  /// **'Fields marked with the icon have been changed from the template.'**
  String get effectiveItemOverriddenNote;

  /// No description provided for @effectiveItemEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get effectiveItemEffects;

  /// No description provided for @effectiveItemDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get effectiveItemDescription;

  /// No description provided for @homebrewDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get homebrewDeleteTitle;

  /// No description provided for @homebrewDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This cannot be undone.'**
  String homebrewDeleteMessage(String name);

  /// No description provided for @homebrewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Item deleted.'**
  String get homebrewDeleted;

  /// No description provided for @homebrewInUse.
  ///
  /// In en, this message translates to:
  /// **'It is in use: an item of a character or a shop uses it.'**
  String get homebrewInUse;

  /// No description provided for @homebrewNew.
  ///
  /// In en, this message translates to:
  /// **'New item'**
  String get homebrewNew;

  /// No description provided for @homebrewPacks.
  ///
  /// In en, this message translates to:
  /// **'Content packs'**
  String get homebrewPacks;

  /// No description provided for @homebrewCreated.
  ///
  /// In en, this message translates to:
  /// **'Item created.'**
  String get homebrewCreated;

  /// No description provided for @homebrewMissing.
  ///
  /// In en, this message translates to:
  /// **'The item no longer exists or is not from this campaign.'**
  String get homebrewMissing;

  /// No description provided for @homebrewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get homebrewEditTitle;

  /// No description provided for @composerFromScratch.
  ///
  /// In en, this message translates to:
  /// **'From scratch'**
  String get composerFromScratch;

  /// No description provided for @composerFillHint.
  ///
  /// In en, this message translates to:
  /// **'Fill in every field or choose a template.'**
  String get composerFillHint;

  /// No description provided for @composerOverridesHint.
  ///
  /// In en, this message translates to:
  /// **'The fields you change are saved as modifications.'**
  String get composerOverridesHint;

  /// No description provided for @composerClearTemplate.
  ///
  /// In en, this message translates to:
  /// **'Remove template'**
  String get composerClearTemplate;

  /// No description provided for @composerTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get composerTemplate;

  /// No description provided for @composerQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get composerQuantityInvalid;

  /// No description provided for @composerFooter.
  ///
  /// In en, this message translates to:
  /// **'The data above starts from the chosen template; if you choose none, a custom item is created.'**
  String get composerFooter;

  /// No description provided for @itemSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search item'**
  String get itemSearchHint;

  /// No description provided for @itemSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No items match.'**
  String get itemSearchNoResults;

  /// No description provided for @itemFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get itemFilterCategory;

  /// No description provided for @itemFilterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get itemFilterType;

  /// No description provided for @itemFilterSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get itemFilterSort;

  /// No description provided for @itemFilterName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemFilterName;

  /// No description provided for @itemFilterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get itemFilterPrice;

  /// No description provided for @itemFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemFilterCount(int count);

  /// No description provided for @itemFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get itemFilterClear;

  /// No description provided for @itemPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose template'**
  String get itemPickerTitle;

  /// No description provided for @inventoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get inventoryAdd;

  /// No description provided for @inventoryMoneyEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit money'**
  String get inventoryMoneyEdit;

  /// No description provided for @inventoryMoneyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Money updated.'**
  String get inventoryMoneyUpdated;

  /// No description provided for @inventoryWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight} / {capacity}'**
  String inventoryWeight(String weight, String capacity);

  /// No description provided for @inventoryWeightOnly.
  ///
  /// In en, this message translates to:
  /// **'Weight {weight}'**
  String inventoryWeightOnly(String weight);

  /// No description provided for @inventoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The backpack is empty'**
  String get inventoryEmptyTitle;

  /// No description provided for @inventoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'What you buy in the campaign shops or the {gm} gives you appears here. You can also add an item yourself.'**
  String inventoryEmptyMessage(String gm);

  /// No description provided for @inventoryGroupEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get inventoryGroupEquipped;

  /// No description provided for @inventoryGroupBackpack.
  ///
  /// In en, this message translates to:
  /// **'Backpack'**
  String get inventoryGroupBackpack;

  /// No description provided for @inventoryGroupConsumables.
  ///
  /// In en, this message translates to:
  /// **'Consumables'**
  String get inventoryGroupConsumables;

  /// No description provided for @inventoryUnequipped.
  ///
  /// In en, this message translates to:
  /// **'Item unequipped.'**
  String get inventoryUnequipped;

  /// No description provided for @inventoryEquippedDone.
  ///
  /// In en, this message translates to:
  /// **'Item equipped.'**
  String get inventoryEquippedDone;

  /// No description provided for @inventoryCannotEquip.
  ///
  /// In en, this message translates to:
  /// **'This item cannot be equipped.'**
  String get inventoryCannotEquip;

  /// No description provided for @inventoryUsed.
  ///
  /// In en, this message translates to:
  /// **'You used {name}.'**
  String inventoryUsed(String name);

  /// No description provided for @inventoryCannotUse.
  ///
  /// In en, this message translates to:
  /// **'This item cannot be used.'**
  String get inventoryCannotUse;

  /// No description provided for @inventoryNotesSaved.
  ///
  /// In en, this message translates to:
  /// **'Notes saved.'**
  String get inventoryNotesSaved;

  /// No description provided for @inventoryGiveBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Return to the party'**
  String get inventoryGiveBackTitle;

  /// No description provided for @inventoryGiveBackMessage.
  ///
  /// In en, this message translates to:
  /// **'Return \"{name}\" to the party loot?'**
  String inventoryGiveBackMessage(String name);

  /// No description provided for @inventoryGiveBackConfirm.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get inventoryGiveBackConfirm;

  /// No description provided for @inventoryGivenBack.
  ///
  /// In en, this message translates to:
  /// **'Returned to the party loot.'**
  String get inventoryGivenBack;

  /// No description provided for @inventoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item removed from the inventory.'**
  String get inventoryRemoved;

  /// No description provided for @inventoryChipEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get inventoryChipEquipped;

  /// No description provided for @inventoryChipCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges {current}/{max}'**
  String inventoryChipCharges(int current, int max);

  /// No description provided for @inventoryBadgeOverridden.
  ///
  /// In en, this message translates to:
  /// **'With changes from the template'**
  String get inventoryBadgeOverridden;

  /// No description provided for @inventoryBadgeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom item'**
  String get inventoryBadgeCustom;

  /// No description provided for @inventoryMenuUnequip.
  ///
  /// In en, this message translates to:
  /// **'Unequip'**
  String get inventoryMenuUnequip;

  /// No description provided for @inventoryMenuEquip.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get inventoryMenuEquip;

  /// No description provided for @inventoryMenuUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get inventoryMenuUse;

  /// No description provided for @inventoryMenuNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get inventoryMenuNotes;

  /// No description provided for @inventoryMenuDetail.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get inventoryMenuDetail;

  /// No description provided for @inventoryMenuSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get inventoryMenuSell;

  /// No description provided for @inventoryMoneyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current money: {amount}'**
  String inventoryMoneyCurrent(String amount);

  /// No description provided for @inventoryMoneyAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount in {unit}'**
  String inventoryMoneyAmountInvalid(String unit);

  /// No description provided for @inventoryMoneyAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount ({unit})'**
  String inventoryMoneyAmountLabel(String unit);

  /// No description provided for @inventoryMoneyAmountHelper.
  ///
  /// In en, this message translates to:
  /// **'Negative to subtract'**
  String get inventoryMoneyAmountHelper;

  /// No description provided for @inventoryMoneyReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get inventoryMoneyReason;

  /// No description provided for @inventoryMoneyReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the reason'**
  String get inventoryMoneyReasonRequired;

  /// No description provided for @inventoryNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Item notes'**
  String get inventoryNotesTitle;

  /// No description provided for @inventoryRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get inventoryRemoveTitle;

  /// No description provided for @inventoryRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from the inventory?'**
  String inventoryRemoveMessage(String name);

  /// No description provided for @sellCannotSell.
  ///
  /// In en, this message translates to:
  /// **'This item cannot be sold.'**
  String get sellCannotSell;

  /// No description provided for @sellDone.
  ///
  /// In en, this message translates to:
  /// **'Sale completed.'**
  String get sellDone;

  /// No description provided for @sellDoneWithTotal.
  ///
  /// In en, this message translates to:
  /// **'Sale completed: you receive {price}.'**
  String sellDoneWithTotal(String price);

  /// No description provided for @sellNoShops.
  ///
  /// In en, this message translates to:
  /// **'There are no open shops in this campaign.'**
  String get sellNoShops;

  /// No description provided for @sellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell {name}'**
  String sellTitle(String name);

  /// No description provided for @sellConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sellConfirm;

  /// No description provided for @sellShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get sellShop;

  /// No description provided for @sellNoPayout.
  ///
  /// In en, this message translates to:
  /// **'The amount cannot be calculated: the shop will set it.'**
  String get sellNoPayout;

  /// No description provided for @sellPayout.
  ///
  /// In en, this message translates to:
  /// **'You will receive {payout} ({percent} % of {total})'**
  String sellPayout(String payout, int percent, String total);

  /// No description provided for @shopFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get shopFormNameRequired;

  /// No description provided for @shopFormName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get shopFormName;

  /// No description provided for @shopFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get shopFormDescription;

  /// No description provided for @shopFormBuyback.
  ///
  /// In en, this message translates to:
  /// **'Buyback (%)'**
  String get shopFormBuyback;

  /// No description provided for @shopFormBuybackHelper.
  ///
  /// In en, this message translates to:
  /// **'Percentage it pays when buying items from players'**
  String get shopFormBuybackHelper;

  /// No description provided for @shopFormBuybackRange.
  ///
  /// In en, this message translates to:
  /// **'Between 0 and 100'**
  String get shopFormBuybackRange;

  /// No description provided for @shopItemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String shopItemEditTitle(String name);

  /// No description provided for @buyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {name}'**
  String buyTitle(String name);

  /// No description provided for @buyBy.
  ///
  /// In en, this message translates to:
  /// **'{name} is buying'**
  String buyBy(String name);

  /// No description provided for @buyTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {price}'**
  String buyTotal(String price);

  /// No description provided for @buyMoney.
  ///
  /// In en, this message translates to:
  /// **'Available money: {amount}'**
  String buyMoney(String amount);

  /// No description provided for @buyLeftAfter.
  ///
  /// In en, this message translates to:
  /// **'Left after: {amount}'**
  String buyLeftAfter(String amount);

  /// No description provided for @buyInsufficient.
  ///
  /// In en, this message translates to:
  /// **'You do not have enough money.'**
  String get buyInsufficient;

  /// No description provided for @buyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyConfirm;

  /// No description provided for @shopMissing.
  ///
  /// In en, this message translates to:
  /// **'The shop is not available.'**
  String get shopMissing;

  /// No description provided for @shopClosedNotice.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed'**
  String get shopClosedNotice;

  /// No description provided for @shopNoCharacters.
  ///
  /// In en, this message translates to:
  /// **'You have no characters in this campaign to buy with.'**
  String get shopNoCharacters;

  /// No description provided for @buyErrorFunds.
  ///
  /// In en, this message translates to:
  /// **'You do not have enough money or there is not enough stock.'**
  String get buyErrorFunds;

  /// No description provided for @buyErrorNotYours.
  ///
  /// In en, this message translates to:
  /// **'That character is not yours.'**
  String get buyErrorNotYours;

  /// No description provided for @buyDone.
  ///
  /// In en, this message translates to:
  /// **'Purchase completed: {item} ×{quantity} for {price}.'**
  String buyDone(String item, int quantity, String price);

  /// No description provided for @shopOpened.
  ///
  /// In en, this message translates to:
  /// **'Shop opened.'**
  String get shopOpened;

  /// No description provided for @shopClosedDone.
  ///
  /// In en, this message translates to:
  /// **'Shop closed.'**
  String get shopClosedDone;

  /// No description provided for @shopEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit shop'**
  String get shopEditTitle;

  /// No description provided for @shopUpdated.
  ///
  /// In en, this message translates to:
  /// **'Shop updated.'**
  String get shopUpdated;

  /// No description provided for @shopDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete shop'**
  String get shopDeleteTitle;

  /// No description provided for @shopDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This cannot be undone.'**
  String shopDeleteMessage(String name);

  /// No description provided for @shopDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shopDeleteConfirm;

  /// No description provided for @shopDeleted.
  ///
  /// In en, this message translates to:
  /// **'Shop deleted.'**
  String get shopDeleted;

  /// No description provided for @shopItemRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get shopItemRemoveTitle;

  /// No description provided for @shopItemRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from the shop?'**
  String shopItemRemoveMessage(String name);

  /// No description provided for @shopItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item removed from the shop.'**
  String get shopItemRemoved;

  /// No description provided for @shopDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopDefaultTitle;

  /// No description provided for @shopAddFromCatalog.
  ///
  /// In en, this message translates to:
  /// **'Add from catalog'**
  String get shopAddFromCatalog;

  /// No description provided for @shopAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shopAddItem;

  /// No description provided for @shopOpenSwitch.
  ///
  /// In en, this message translates to:
  /// **'Shop open'**
  String get shopOpenSwitch;

  /// No description provided for @shopEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This shop has no items'**
  String get shopEmptyTitle;

  /// No description provided for @shopEmptyDm.
  ///
  /// In en, this message translates to:
  /// **'Add items from the catalog or create one with \"Add item\".'**
  String get shopEmptyDm;

  /// No description provided for @shopEmptyPlayer.
  ///
  /// In en, this message translates to:
  /// **'When the {gm} puts items up for sale, you will see them here.'**
  String shopEmptyPlayer(String gm);

  /// No description provided for @shopMoneyYouHave.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get shopMoneyYouHave;

  /// No description provided for @shopBuyerWith.
  ///
  /// In en, this message translates to:
  /// **'You buy with'**
  String get shopBuyerWith;

  /// No description provided for @shopItemMissing.
  ///
  /// In en, this message translates to:
  /// **'You are missing'**
  String get shopItemMissing;

  /// No description provided for @shopSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get shopSoldOut;

  /// No description provided for @shopStockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock {count}'**
  String shopStockCount(int count);

  /// No description provided for @shopStockUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Stock ∞'**
  String get shopStockUnlimited;

  /// No description provided for @shopYourCharacter.
  ///
  /// In en, this message translates to:
  /// **'Your character'**
  String get shopYourCharacter;

  /// No description provided for @shopBuyWhy.
  ///
  /// In en, this message translates to:
  /// **'{who} has {have} and this costs {price}: short by {short}.'**
  String shopBuyWhy(String who, String have, String price, String short);

  /// No description provided for @shopAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to shop'**
  String get shopAddTitle;

  /// No description provided for @shopItemAdded.
  ///
  /// In en, this message translates to:
  /// **'Item added to the shop.'**
  String get shopItemAdded;

  /// No description provided for @shopCatalogFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get shopCatalogFilterAll;

  /// No description provided for @shopCatalogPresetSelected.
  ///
  /// In en, this message translates to:
  /// **'{preset}: {count} items selected.'**
  String shopCatalogPresetSelected(String preset, int count);

  /// No description provided for @shopCatalogAddedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} items added to the shop.'**
  String shopCatalogAddedMany(int count);

  /// No description provided for @shopCatalogPresets.
  ///
  /// In en, this message translates to:
  /// **'Preset shops'**
  String get shopCatalogPresets;

  /// No description provided for @shopCatalogClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get shopCatalogClearSelection;

  /// No description provided for @shopCatalogSubmitNone.
  ///
  /// In en, this message translates to:
  /// **'Choose items'**
  String get shopCatalogSubmitNone;

  /// No description provided for @shopCatalogSubmitOne.
  ///
  /// In en, this message translates to:
  /// **'Add 1 item'**
  String get shopCatalogSubmitOne;

  /// No description provided for @shopCatalogSubmitMany.
  ///
  /// In en, this message translates to:
  /// **'Add {count} items'**
  String shopCatalogSubmitMany(int count);

  /// No description provided for @shopCatalogNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No list price (0 {unit})'**
  String shopCatalogNoPrice(String unit);

  /// No description provided for @projectorWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} · Table'**
  String projectorWindowTitle(String app);

  /// No description provided for @projectorHint.
  ///
  /// In en, this message translates to:
  /// **'Move this window to the TV and press F11 to view it in full screen.'**
  String get projectorHint;

  /// No description provided for @optionalRuleParameter.
  ///
  /// In en, this message translates to:
  /// **'{parameter}'**
  String optionalRuleParameter(String parameter);

  /// No description provided for @optionalRuleDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get optionalRuleDecrease;

  /// No description provided for @optionalRuleIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get optionalRuleIncrease;

  /// No description provided for @rechargeShortRest.
  ///
  /// In en, this message translates to:
  /// **'Short rest'**
  String get rechargeShortRest;

  /// No description provided for @rechargeLongRest.
  ///
  /// In en, this message translates to:
  /// **'Long rest'**
  String get rechargeLongRest;

  /// No description provided for @rechargeDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get rechargeDawn;

  /// No description provided for @rechargeDay.
  ///
  /// In en, this message translates to:
  /// **'Each day'**
  String get rechargeDay;

  /// No description provided for @rechargeScene.
  ///
  /// In en, this message translates to:
  /// **'Each scene'**
  String get rechargeScene;

  /// No description provided for @rechargeSession.
  ///
  /// In en, this message translates to:
  /// **'Each session'**
  String get rechargeSession;

  /// No description provided for @rechargeTurnStart.
  ///
  /// In en, this message translates to:
  /// **'Start of turn'**
  String get rechargeTurnStart;

  /// No description provided for @rechargeRoundStart.
  ///
  /// In en, this message translates to:
  /// **'Start of round'**
  String get rechargeRoundStart;

  /// No description provided for @rechargeInitiative.
  ///
  /// In en, this message translates to:
  /// **'On rolling initiative'**
  String get rechargeInitiative;

  /// No description provided for @rechargeNever.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get rechargeNever;

  /// No description provided for @rechargeCustom.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get rechargeCustom;

  /// No description provided for @sessionsStart.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get sessionsStart;

  /// No description provided for @sessionsStarted.
  ///
  /// In en, this message translates to:
  /// **'Session started.'**
  String get sessionsStarted;

  /// No description provided for @originalTextShow.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get originalTextShow;

  /// No description provided for @originalTextHide.
  ///
  /// In en, this message translates to:
  /// **'Hide original'**
  String get originalTextHide;

  /// No description provided for @alertsSecretBody.
  ///
  /// In en, this message translates to:
  /// **'Secret message from the DM'**
  String get alertsSecretBody;

  /// No description provided for @alertsOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get alertsOpenAction;

  /// No description provided for @alertsChannelAlerts.
  ///
  /// In en, this message translates to:
  /// **'Session alerts'**
  String get alertsChannelAlerts;

  /// No description provided for @alertsChannelStill.
  ///
  /// In en, this message translates to:
  /// **'Session alerts without vibration'**
  String get alertsChannelStill;

  /// No description provided for @alertsChannelQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet session alerts'**
  String get alertsChannelQuiet;

  /// No description provided for @backgroundConnectionChannel.
  ///
  /// In en, this message translates to:
  /// **'Session connection'**
  String get backgroundConnectionChannel;

  /// No description provided for @backgroundConnectionText.
  ///
  /// In en, this message translates to:
  /// **'Connected to {campaign}'**
  String backgroundConnectionText(String campaign);

  /// No description provided for @backgroundConnectionDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get backgroundConnectionDisconnect;

  /// No description provided for @todoTitle.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get todoTitle;

  /// No description provided for @todoFold.
  ///
  /// In en, this message translates to:
  /// **'Fold'**
  String get todoFold;

  /// No description provided for @todoUnfold.
  ///
  /// In en, this message translates to:
  /// **'Show {count}'**
  String todoUnfold(int count);

  /// No description provided for @todoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get todoOpen;

  /// No description provided for @todoStep.
  ///
  /// In en, this message translates to:
  /// **'step {step} of {steps}'**
  String todoStep(int step, int steps);

  /// No description provided for @todoMessage.
  ///
  /// In en, this message translates to:
  /// **'Secret message'**
  String get todoMessage;

  /// No description provided for @todoMessageUnread.
  ///
  /// In en, this message translates to:
  /// **'unread'**
  String get todoMessageUnread;

  /// No description provided for @listFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listFilterAll;

  /// No description provided for @listFilterChip.
  ///
  /// In en, this message translates to:
  /// **'{label} {count}'**
  String listFilterChip(String label, int count);

  /// No description provided for @listSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count, plural, =1{1 entry} other{{count} entries}}'**
  String listSearchHint(int count);

  /// No description provided for @inventorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search {count, plural, =1{1 item} other{{count} items}}'**
  String inventorySearchHint(int count);

  /// No description provided for @inventoryNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No item matches the search.'**
  String get inventoryNoMatch;

  /// No description provided for @sessionInboxUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get sessionInboxUnread;

  /// No description provided for @sessionInboxUnreadHeader.
  ///
  /// In en, this message translates to:
  /// **'Unread · {count}'**
  String sessionInboxUnreadHeader(int count);

  /// No description provided for @sessionInboxReadHeader.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get sessionInboxReadHeader;

  /// No description provided for @sessionInboxSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the messages'**
  String get sessionInboxSearch;

  /// No description provided for @sessionInboxNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No message matches the search.'**
  String get sessionInboxNoMatch;

  /// No description provided for @sessionStashSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the party loot'**
  String get sessionStashSearch;

  /// No description provided for @sessionStashNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the loot matches the search.'**
  String get sessionStashNoMatch;

  /// No description provided for @sessionsJournalJump.
  ///
  /// In en, this message translates to:
  /// **'Go to session'**
  String get sessionsJournalJump;

  /// No description provided for @sessionsJournalJumpNumber.
  ///
  /// In en, this message translates to:
  /// **'Session number'**
  String get sessionsJournalJumpNumber;

  /// No description provided for @sessionsJournalJumpCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get sessionsJournalJumpCancel;

  /// No description provided for @sessionsJournalJumpGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get sessionsJournalJumpGo;

  /// No description provided for @sessionsJournalJumpMissing.
  ///
  /// In en, this message translates to:
  /// **'Session {number} is not in the journal.'**
  String sessionsJournalJumpMissing(int number);

  /// No description provided for @shopFilterAffordable.
  ///
  /// In en, this message translates to:
  /// **'Affordable'**
  String get shopFilterAffordable;

  /// No description provided for @campaignShellSessionStarted.
  ///
  /// In en, this message translates to:
  /// **'The session has started'**
  String get campaignShellSessionStarted;

  /// No description provided for @campaignShellShopOpened.
  ///
  /// In en, this message translates to:
  /// **'{shop} is open'**
  String campaignShellShopOpened(String shop);

  /// No description provided for @campaignShellRestApproved.
  ///
  /// In en, this message translates to:
  /// **'The {gm} approved the rest for {character}'**
  String campaignShellRestApproved(String character, String gm);

  /// No description provided for @campaignShellRestRejected.
  ///
  /// In en, this message translates to:
  /// **'The {gm} rejected the rest for {character}'**
  String campaignShellRestRejected(String character, String gm);

  /// No description provided for @campaignShellNewRequest.
  ///
  /// In en, this message translates to:
  /// **'{character} is waiting for your approval'**
  String campaignShellNewRequest(String character);

  /// No description provided for @alertSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts and sounds'**
  String get alertSettingsTitle;

  /// No description provided for @alertSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the table tells you and how it sounds'**
  String get alertSettingsSubtitle;

  /// No description provided for @alertSettingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get alertSettingsSectionNotifications;

  /// No description provided for @alertSettingsPermissionOn.
  ///
  /// In en, this message translates to:
  /// **'System notifications are allowed'**
  String get alertSettingsPermissionOn;

  /// No description provided for @alertSettingsPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'System notifications are off'**
  String get alertSettingsPermissionOff;

  /// No description provided for @alertSettingsTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get alertSettingsTurnOn;

  /// No description provided for @alertSettingsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Table alerts'**
  String get alertSettingsEnabled;

  /// No description provided for @alertSettingsSectionSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get alertSettingsSectionSound;

  /// No description provided for @alertSettingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get alertSettingsSound;

  /// No description provided for @alertSettingsVolume.
  ///
  /// In en, this message translates to:
  /// **'App volume'**
  String get alertSettingsVolume;

  /// No description provided for @alertSettingsVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get alertSettingsVibration;

  /// No description provided for @alertSettingsSectionAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertSettingsSectionAlerts;

  /// No description provided for @alertSettingsAlertSounds.
  ///
  /// In en, this message translates to:
  /// **'Alert sounds'**
  String get alertSettingsAlertSounds;

  /// No description provided for @alertSettingsSectionDm.
  ///
  /// In en, this message translates to:
  /// **'At the table, as DM'**
  String get alertSettingsSectionDm;

  /// No description provided for @alertSettingsSectionGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get alertSettingsSectionGame;

  /// No description provided for @alertSettingsGameSounds.
  ///
  /// In en, this message translates to:
  /// **'Game sounds'**
  String get alertSettingsGameSounds;

  /// No description provided for @alertSettingsGameVolume.
  ///
  /// In en, this message translates to:
  /// **'Game volume'**
  String get alertSettingsGameVolume;

  /// No description provided for @alertSettingsSectionPack.
  ///
  /// In en, this message translates to:
  /// **'Pack sounds'**
  String get alertSettingsSectionPack;

  /// No description provided for @alertSettingsPackSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds from the campaign\'s packs'**
  String get alertSettingsPackSounds;

  /// No description provided for @alertKindLevelGranted.
  ///
  /// In en, this message translates to:
  /// **'Level granted'**
  String get alertKindLevelGranted;

  /// No description provided for @alertKindSecretMessage.
  ///
  /// In en, this message translates to:
  /// **'Secret message'**
  String get alertKindSecretMessage;

  /// No description provided for @alertKindRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get alertKindRequestApproved;

  /// No description provided for @alertKindRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get alertKindRequestRejected;

  /// No description provided for @alertKindRest.
  ///
  /// In en, this message translates to:
  /// **'Party rest'**
  String get alertKindRest;

  /// No description provided for @alertKindNewDay.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get alertKindNewDay;

  /// No description provided for @alertKindShopOpened.
  ///
  /// In en, this message translates to:
  /// **'Shop opened'**
  String get alertKindShopOpened;

  /// No description provided for @alertKindYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get alertKindYourTurn;

  /// No description provided for @alertKindSessionStarted.
  ///
  /// In en, this message translates to:
  /// **'Session started'**
  String get alertKindSessionStarted;

  /// No description provided for @alertKindRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from a campaign'**
  String get alertKindRemoved;

  /// No description provided for @alertKindDmRequest.
  ///
  /// In en, this message translates to:
  /// **'Player request'**
  String get alertKindDmRequest;

  /// No description provided for @alertCueSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend a resource or slot'**
  String get alertCueSpend;

  /// No description provided for @alertCueRecover.
  ///
  /// In en, this message translates to:
  /// **'Resources recovered'**
  String get alertCueRecover;

  /// No description provided for @alertCueDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get alertCueDamage;

  /// No description provided for @alertCueHeal.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get alertCueHeal;

  /// No description provided for @alertCueDown.
  ///
  /// In en, this message translates to:
  /// **'Character down'**
  String get alertCueDown;

  /// No description provided for @alertCueConcentration.
  ///
  /// In en, this message translates to:
  /// **'Concentration broken'**
  String get alertCueConcentration;

  /// No description provided for @alertCueDice.
  ///
  /// In en, this message translates to:
  /// **'Virtual dice'**
  String get alertCueDice;

  /// No description provided for @alertCueActivation.
  ///
  /// In en, this message translates to:
  /// **'Activation'**
  String get alertCueActivation;

  /// No description provided for @alertPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Table alerts'**
  String get alertPermissionTitle;

  /// No description provided for @alertPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'We let you know when the DM levels you up, writes to you or approves what you asked for.'**
  String get alertPermissionBody;

  /// No description provided for @alertPermissionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on alerts'**
  String get alertPermissionTurnOn;

  /// No description provided for @alertPermissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get alertPermissionNotNow;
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
