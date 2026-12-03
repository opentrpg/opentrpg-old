// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CoreLocalizationsEn extends CoreLocalizations {
  CoreLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get emailValidatorRequired => 'Enter your email';

  @override
  String get emailValidatorInvalid => 'Enter a valid email';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginWrongCredentials => 'Wrong email or password.';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String loginChangeServer(String url) {
    return 'Change server · $url';
  }

  @override
  String get forgotPasswordTitle => 'Recover password';

  @override
  String get forgotPasswordIntro =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Send link';

  @override
  String get forgotPasswordConfirmation =>
      'If the email exists, you will receive a link to reset your password.';

  @override
  String get forgotPasswordBackToLogin => 'Back to sign in';

  @override
  String get createUserTitle => 'New user';

  @override
  String get createUserEmailLabel => 'Email';

  @override
  String get createUserNameLabel => 'Name';

  @override
  String get createUserNameRequired => 'Enter a name';

  @override
  String get createUserCancel => 'Cancel';

  @override
  String get createUserSubmit => 'Create';

  @override
  String get serverPageTitle => 'Server';

  @override
  String get serverPageUrlLabel => 'Server address';

  @override
  String get serverPageUrlHelper =>
      'IP or domain, with port if needed. Without a scheme, http:// is used.';

  @override
  String serverPageUserCerts(int count) {
    return 'Recognized user certificates: $count';
  }

  @override
  String get serverPageTest => 'Test connection';

  @override
  String get serverPageDiagnose => 'Diagnose connection';

  @override
  String get serverPageDiagnoseHint =>
      'Checks the saved server, your session and the live connection.';

  @override
  String serverPageConnected(String name, String version) {
    return 'Connected to $name v$version';
  }

  @override
  String get serverPageCaHint =>
      'If your server uses its own CA, install it under Settings → Security → User credentials and reopen the app, or trust this certificate.';

  @override
  String get serverPageFingerprintLabel => 'SHA-256 fingerprint of the certificate:';

  @override
  String get serverPageTrustWarning => 'Trust it only if it matches your server\'s fingerprint.';

  @override
  String get serverPageTrust => 'Trust this certificate';

  @override
  String get serverPageSave => 'Save and continue';

  @override
  String get serverPageRecentTitle => 'Recent servers';

  @override
  String get serverPageRecentHint => 'Tap to select; swipe to remove.';

  @override
  String get serverProbeTimeout =>
      'The server did not answer in time. Check the address and that you are on the right network or VPN.';

  @override
  String get serverProbeDns => 'The server was not found. Check the name or IP address.';

  @override
  String get serverProbeCertificateChanged =>
      'The server certificate has changed and does not match the one you accepted.';

  @override
  String get serverProbeCertificateUntrusted => 'The server certificate is not trusted.';

  @override
  String get serverProbeNotAServer => 'This does not look like an OpenTRPG server.';

  @override
  String get serverProbeUnreachable =>
      'Could not connect to the server. Check that it is on and that you are on the same network or VPN.';

  @override
  String get serverUrlEmpty => 'Enter the server address.';

  @override
  String get serverUrlSpaces => 'The address cannot contain spaces.';

  @override
  String get serverUrlInvalid => 'The address is not valid.';

  @override
  String get serverUrlScheme => 'Only http:// or https:// addresses are supported.';

  @override
  String get serverUrlUserInfo => 'Do not include a user or password in the address.';

  @override
  String get serverUrlHost => 'The server name or IP is not valid.';

  @override
  String get serverUrlPort => 'The port must be between 1 and 65535.';

  @override
  String get contentVisibilityPlayers => 'Players';

  @override
  String get contentVisibilityDmOnly => 'DM only';

  @override
  String get compendiumSearchHint => 'Search the compendium';

  @override
  String get compendiumSearchClear => 'Clear search';

  @override
  String get compendiumSourceLabel => 'Source';

  @override
  String get compendiumSourceAll => 'All';

  @override
  String get compendiumCampaignOnly => 'Only what the campaign enables';

  @override
  String get apiErrorNetwork => 'Could not connect to the server. Check your connection.';

  @override
  String get apiErrorUnexpected => 'An unexpected error occurred. Try again.';

  @override
  String get apiErrorServerNotConfigured => 'You have not set up the server yet.';

  @override
  String get apiErrorBadRequest => 'The data sent is not valid.';

  @override
  String get apiErrorSessionExpired => 'Your session has expired. Sign in again.';

  @override
  String get apiErrorForbidden => 'You do not have permission to perform this action.';

  @override
  String get apiErrorNotFound => 'The requested resource was not found.';

  @override
  String get apiErrorConflict => 'The operation conflicts with existing data.';

  @override
  String get apiErrorServer => 'The server had a problem. Try again later.';

  @override
  String get apiErrorCampaignBadRequest => 'The operation is not valid for this member.';

  @override
  String get apiErrorCampaignForbidden => 'You do not have permission to do that in this campaign.';

  @override
  String get apiErrorCampaignNotFound =>
      'The campaign or the user does not exist, or you have no access.';

  @override
  String get apiErrorCampaignConflict => 'They are already a member of this campaign.';

  @override
  String get apiErrorCharacterBadRequest => 'The data sent is not valid for this character.';

  @override
  String get apiErrorCharacterForbidden =>
      'You do not have permission to do that with this character.';

  @override
  String get apiErrorCharacterNotFound =>
      'The character or the request does not exist, or you have no access.';

  @override
  String get apiErrorCharacterConflict => 'The request is no longer pending.';

  @override
  String get apiErrorItemBadRequest => 'The operation is not valid for this item.';

  @override
  String get apiErrorForbiddenShort => 'You do not have permission to do that.';

  @override
  String get apiErrorItemNotFound =>
      'The item, the shop or the character does not exist, or you have no access.';

  @override
  String get apiErrorContentNotFound => 'The content does not exist or you have no access.';

  @override
  String get apiErrorContentTooLarge => 'The file exceeds the maximum allowed size.';

  @override
  String get networkKindWifi => 'Wi-Fi';

  @override
  String get networkKindMobile => 'mobile data';

  @override
  String get networkKindEthernet => 'Ethernet';

  @override
  String get networkKindVpn => 'VPN';

  @override
  String get networkKindOther => 'other';

  @override
  String get networkNone => 'no network';

  @override
  String get realtimeTooltipConnected => 'Live';

  @override
  String get realtimeTooltipConnecting => 'Realtime: connecting…';

  @override
  String get realtimeTooltipReconnecting => 'Realtime: reconnecting…';

  @override
  String get realtimeTooltipDisconnected => 'Realtime: no connection to the server';

  @override
  String get realtimeTooltipOffline => 'Realtime: no network';

  @override
  String get connectionBannerRetry => 'Retry';

  @override
  String get connectionBannerReconnecting => 'Reconnecting…';

  @override
  String connectionBannerReconnectingIn(int seconds) {
    return 'Reconnecting… ($seconds s)';
  }

  @override
  String get connectionBannerOffline => 'No live connection';

  @override
  String connectionBannerOfflineAge(String age) {
    return 'No live connection · data from $age';
  }

  @override
  String get diagnosticStepHealth => 'API reachable';

  @override
  String get diagnosticStepSession => 'Session';

  @override
  String get diagnosticStepNegotiate => 'Hub negotiation';

  @override
  String get diagnosticStepHub => 'Live connection';

  @override
  String get diagnosticsSkipped => 'Skipped';

  @override
  String get diagnosticsSignInHint => 'Sign in to run steps 2-4';

  @override
  String get diagnosticsProxyHint =>
      'Your proxy does not forward Upgrade/Connection: it works, but slower.';

  @override
  String get diagnosticsTimeout => 'Timed out';

  @override
  String get diagnosticsBadCertificate => 'Invalid certificate';

  @override
  String get diagnosticsCouldNotConnect => 'Could not connect';

  @override
  String get diagnosticsCauseHealthUnreachable =>
      'The server is not reachable: check the address, the network or the VPN.';

  @override
  String get diagnosticsCauseHealthNotApi =>
      'Something answers, but it is not the API (or it is down): check the proxy and that the container is running.';

  @override
  String get diagnosticsCauseSessionExpired => 'The session expired: sign in again.';

  @override
  String get diagnosticsCauseSessionInvalid =>
      'The API answers but does not validate the session: check the server logs.';

  @override
  String get diagnosticsCauseNegotiateToken => 'The server rejects the token: sign in again.';

  @override
  String get diagnosticsCauseNegotiateRateLimit =>
      'Too many requests: wait a minute and try again.';

  @override
  String get diagnosticsCauseNegotiateProxy =>
      'The proxy does not forward /hubs/: add that route to the reverse proxy configuration.';

  @override
  String get diagnosticsCauseNegotiateOther =>
      'The hub does not answer as expected: check the proxy and the server logs.';

  @override
  String get diagnosticsCauseHub =>
      'The hub negotiates but the connection cannot be opened: check that the proxy forwards Upgrade/Connection and does not cut long connections.';

  @override
  String diagnosticsNetworkLine(String network) {
    return 'Current network: $network';
  }

  @override
  String diagnosticsResolveFailed(String host, String error) {
    return '$host → could not resolve ($error)';
  }

  @override
  String get diagnosticsNoAddresses => 'no addresses';

  @override
  String diagnosticsResolved(String host, String addresses) {
    return '$host → $addresses';
  }

  @override
  String get diagnosticsPrivateIpHint =>
      'On mobile data the server resolves to a private IP: it cannot be reached outside your network. Check the DNS (it must give the public IP away from home).';

  @override
  String diagnosticsNotApi(String response) {
    return 'The API does not answer: $response';
  }

  @override
  String diagnosticsSessionValid(String name) {
    return 'Valid session ($name)';
  }

  @override
  String diagnosticsInvalidResponse(String reason, String response) {
    return 'Invalid response ($reason): $response';
  }

  @override
  String diagnosticsNotJson(String message) {
    return 'not JSON: $message';
  }

  @override
  String get diagnosticsEmptyBody => 'empty body';

  @override
  String get diagnosticsNoContentType => 'no content-type';

  @override
  String get diagnosticsNoTransports => 'Response without availableTransports';

  @override
  String diagnosticsTransports(int status, String names) {
    return 'HTTP $status · transports: $names';
  }

  @override
  String get characterStatusDraft => 'Draft';

  @override
  String get characterStatusActive => 'Active';

  @override
  String get changeRequestTypeActivate => 'Activation';

  @override
  String get changeRequestTypeEditSheet => 'Sheet edit';

  @override
  String get changeRequestTypeAddItem => 'Add item';

  @override
  String get changeRequestTypeRemoveItem => 'Remove item';

  @override
  String get changeRequestTypeCustomItem => 'Custom item';

  @override
  String get changeRequestTypeAdjustMoney => 'Money adjustment';

  @override
  String get changeRequestTypeOther => 'Other';

  @override
  String get changeRequestTypeCompanion => 'Animal companion';

  @override
  String get changeRequestTypeItemEnhancement => 'Item enhancement';

  @override
  String get changeRequestTypeRetrainChoice => 'Enhancement or feat change';

  @override
  String get changeRequestStatusPending => 'Pending';

  @override
  String get changeRequestStatusApproved => 'Approved';

  @override
  String get changeRequestStatusRejected => 'Rejected';

  @override
  String get changeRequestStatusCancelled => 'Cancelled';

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
  String changeSummaryMore(int count) {
    return '+$count more';
  }

  @override
  String changeSummaryAddItem(String name, String quantity) {
    return 'Add $name$quantity';
  }

  @override
  String changeSummaryRemoveItem(String name, String quantity) {
    return 'Remove $name$quantity';
  }

  @override
  String changeSummaryReceive(String amount) {
    return 'Receives $amount';
  }

  @override
  String changeSummaryGive(String amount) {
    return 'Hands over $amount';
  }

  @override
  String get changeSummaryActivate => 'Goes from draft to active';

  @override
  String get userRoleAdmin => 'Administrator';

  @override
  String get userRoleUser => 'User';

  @override
  String get imageUploadTitle => 'Uploading file';

  @override
  String get updateOpenFailed => 'Could not open the download.';

  @override
  String updateVersion(String version) {
    return 'Version $version';
  }

  @override
  String updateVersionSize(String version, String size) {
    return 'Version $version · $size';
  }

  @override
  String get updateTitleInstalled => 'Update installed';

  @override
  String get updateTitleAvailable => 'New version available';

  @override
  String get updateReady => 'The new version has replaced this one. Restart to use it.';

  @override
  String updateDownloading(int percent) {
    return 'Downloading… $percent %';
  }

  @override
  String get updateFailed => 'Could not install. Try again or download it from GitHub.';

  @override
  String get updateKeepInBackground => 'Continue in background';

  @override
  String get updateLater => 'Later';

  @override
  String get updateRestartNow => 'Restart now';

  @override
  String get updateInstall => 'Install';

  @override
  String get updateViewOnGithub => 'View on GitHub';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateUpToDate => 'You have the latest version.';

  @override
  String get updateCannotCheck => 'The installed version cannot be checked.';

  @override
  String get updateCheckFailed => 'Could not reach GitHub.';

  @override
  String get updateTilesNotifyTitle => 'Notify about new versions';

  @override
  String get updateTilesNotifySubtitle => 'Checks GitHub when the app opens, once a day';

  @override
  String get updateTilesInstallTitle => 'Install updates automatically';

  @override
  String get updateTilesInstallSubtitle =>
      'Downloads the new version and installs it without asking';

  @override
  String get updateTilesCheckTitle => 'Check for updates';

  @override
  String get updateTilesCheckSubtitle => 'Checks GitHub now';

  @override
  String get rollHistoryLoadFailed => 'Could not load the rolls. Retry';

  @override
  String get rollHistoryEmpty =>
      'Nobody has rolled yet. Rolls made from character sheets appear here.';

  @override
  String dmFeedHitPoints(int before, int after, int max, String delta) {
    return '$before → $after / $max HP ($delta)';
  }

  @override
  String get attributionPageTitle => 'Attributions';

  @override
  String get attributionPageRules => 'Rules';

  @override
  String get attributionPageFonts => 'Typefaces';

  @override
  String get attributionPageFontsText =>
      'Almendra, Cinzel, IM Fell English, Source Sans 3, Atkinson Hyperlegible Next and Lora are distributed under the SIL Open Font License 1.1.';

  @override
  String attributionPageLicense(String font) {
    return '$font license';
  }

  @override
  String get attributionPageLoadFailed => 'Could not load the text.';

  @override
  String get appShellCampaigns => 'Campaigns';

  @override
  String get appShellCompendium => 'Codex';

  @override
  String get appShellDice => 'Dice';

  @override
  String get appShellLibrary => 'Library';

  @override
  String get appShellProfile => 'Profile';

  @override
  String get editNameTitle => 'Edit name';

  @override
  String get editNameLabel => 'Display name';

  @override
  String get editNameRequired => 'The name cannot be empty.';

  @override
  String get editNameCancel => 'Cancel';

  @override
  String get editNameSave => 'Save';

  @override
  String get homeImportCampaign => 'Import campaign';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileNameUpdated => 'Name updated.';

  @override
  String get profileNameInvalid => 'The name is not valid.';

  @override
  String get profileNotificationsOn => 'You will receive campaign emails.';

  @override
  String get profileNotificationsOff => 'You will not receive campaign emails.';

  @override
  String get profileClearCacheTitle => 'Clear cache';

  @override
  String get profileClearCacheMessage =>
      'Data saved for offline use and downloaded images will be deleted. Downloaded library PDFs are kept.';

  @override
  String get profileClearCacheConfirm => 'Clear';

  @override
  String get profileCacheCleared => 'Cache cleared.';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileEditName => 'Edit name';

  @override
  String get profileNotifications => 'Receive emails';

  @override
  String get profileNotificationsSubtitle => 'Notices about your campaigns’ sessions';

  @override
  String get profileSectionApp => 'App';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileAppearanceSubtitle => 'Palette, dark mode and fonts';

  @override
  String get profileServer => 'Server';

  @override
  String get profileSectionAdmin => 'Administration';

  @override
  String get profileAdminUsers => 'Users';

  @override
  String get profileAdminContent => 'Content';

  @override
  String get profileAdminContentSubtitle => 'Content packs and app versions';

  @override
  String get profileSectionAbout => 'About';

  @override
  String get profileAttributions => 'Attributions';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileServerChecking => 'Checking the server…';

  @override
  String profileServerConnected(String name, String version) {
    return 'Connected to $name v$version';
  }

  @override
  String get profileServerUnreachable => 'Could not connect to the server.';

  @override
  String get profileServerRetry => 'Retry';

  @override
  String get contentPacksSaved => 'Campaign packs saved.';

  @override
  String get contentPacksTitleEditable => 'Content and rules';

  @override
  String get contentPacksTitle => 'Content packs';

  @override
  String get contentPacksIntroEditable =>
      'Choose which packs the campaign uses. The wizard, level up, shops and the campaign compendium only offer their content.';

  @override
  String get contentPacksIntro =>
      'Packs the campaign uses. Only the owner or a DM can change them.';

  @override
  String get contentPacksRetry => 'Retry';

  @override
  String get contentPacksCompendium => 'View the campaign compendium';

  @override
  String contentPacksRequires(String names) {
    return 'Requires: $names';
  }

  @override
  String get contentPacksEmpty => 'No packs imported on the server: only the base content.';

  @override
  String contentPacksQuoted(String name) {
    return '“$name”';
  }

  @override
  String contentPacksMissing(String pack, String required) {
    return '$pack requires $required: enable it too.';
  }

  @override
  String get contentPacksDiscard => 'Discard';

  @override
  String get contentPacksSave => 'Save';

  @override
  String contentPacksVersion(String version) {
    return 'Version $version';
  }

  @override
  String get contentPacksAlwaysOn => 'Always on';

  @override
  String get contentPacksOn => 'On';

  @override
  String get contentPacksOff => 'Off';

  @override
  String get contentPacksEnable => 'Enable';

  @override
  String get contentPacksBase => 'Base';

  @override
  String get contentSetupTitle => 'Content';

  @override
  String get contentSetupIntro =>
      'Choose the content and rules of the campaign. You can change them any time in Settings.';

  @override
  String get contentSetupContinue => 'Continue to the campaign';

  @override
  String get contentPacksErrorMissingRequirement => 'A pack needs another one that is not enabled.';

  @override
  String get contentPacksErrorUnknownPack => 'One of the packs no longer exists.';

  @override
  String get contentPacksErrorInvalid => 'The pack selection is not valid.';

  @override
  String get contentPacksErrorForbidden => 'Only the owner or a DM can change the campaign packs.';

  @override
  String get contentPacksErrorNotFound => 'The campaign does not exist or you have no access.';
}
