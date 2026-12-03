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
  String get serverPageLiveTitle => 'Live connection';

  @override
  String get serverPageLiveConnected => 'Connected';

  @override
  String get serverPageLiveReconnecting => 'Reconnecting…';

  @override
  String get serverPageLiveOffline => 'No connection';

  @override
  String get serverPageLiveIdle => 'It connects when you open a campaign';

  @override
  String serverPageLiveLastConnected(String age) {
    return 'Last connected $age';
  }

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
  String contentVisibilityDmOnly(String gm) {
    return '$gm only';
  }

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
  String get connectionBannerReadOnly => 'Offline · read only';

  @override
  String get sessionEndedTitle => 'Your session ended';

  @override
  String get sessionEndedBody => 'Sign in again to keep playing. What you see is not lost.';

  @override
  String get sessionEndedSignIn => 'Sign in again';

  @override
  String get sessionEndedViewOffline => 'View offline';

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
  String diagnosticsLiveTransport(String transport) {
    return 'In use by the campaign: $transport';
  }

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
  String get changeRequestStatusPending => 'Pending';

  @override
  String get changeRequestStatusApproved => 'Approved';

  @override
  String get changeRequestStatusRejected => 'Rejected';

  @override
  String get changeRequestStatusCancelled => 'Cancelled';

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
  String updateDownloadIncomplete(int received, int expected) {
    return 'Incomplete download: $received of $expected bytes.';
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
  String get profileAdminContent => 'Packs';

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
      'Choose which packs the campaign uses. Character creation and advancement, shops and the campaign compendium only offer their content.';

  @override
  String contentPacksIntro(String gm) {
    return 'Packs the campaign uses. Only the owner or a $gm can change them.';
  }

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
  String contentPacksTranslation(String language) {
    return 'Translation · $language';
  }

  @override
  String contentPacksTranslates(String names) {
    return 'Translates: $names';
  }

  @override
  String get contentSetupTitle => 'Packs';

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
  String contentPacksErrorForbidden(String gm) {
    return 'Only the owner or a $gm can change the campaign packs.';
  }

  @override
  String get contentPacksErrorNotFound => 'The campaign does not exist or you have no access.';

  @override
  String unsupportedSystemNotice(String systemId) {
    return 'This app does not include the system $systemId.';
  }

  @override
  String get unsupportedSystemSheetTab => 'Sheet';

  @override
  String get unsupportedSystemWeight => 'Weight';

  @override
  String get unsupportedSystemMoneyUnit => 'units';

  @override
  String get systemTermGameMaster => 'Game Master';

  @override
  String get systemTermGameMasterShort => 'GM';

  @override
  String get systemTermCurrency => 'money';

  @override
  String get systemTermCurrencyCapitalized => 'Money';

  @override
  String contentPackCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountCreatures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count creatures',
      one: '1 creature',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rules',
      one: '1 rule',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountReference(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count glossary entries',
      one: '1 glossary entry',
    );
    return '$_temp0';
  }

  @override
  String get mapsPinIconPlace => 'Place';

  @override
  String get mapsPinIconCity => 'City';

  @override
  String get mapsPinIconDungeon => 'Dungeon';

  @override
  String get mapsPinIconQuest => 'Quest';

  @override
  String get mapsPinIconNpc => 'NPC';

  @override
  String get mapsPinIconDanger => 'Danger';

  @override
  String get mapsPinIconCustom => 'Other';

  @override
  String get mapsPinNewTitle => 'New pin';

  @override
  String get mapsPinAdded => 'Pin added.';

  @override
  String get mapsPinEditTitle => 'Edit pin';

  @override
  String get mapsPinUpdated => 'Pin updated.';

  @override
  String get mapsPinDeleteTitle => 'Delete pin';

  @override
  String mapsPinDeleteMessage(String title) {
    return 'Are you sure you want to delete \"$title\"?';
  }

  @override
  String get mapsPinDeleteConfirm => 'Delete';

  @override
  String get mapsPinDeleted => 'Pin deleted.';

  @override
  String mapsPinMissingEntry(String slug) {
    return 'There is no entry \"$slug\".';
  }

  @override
  String get mapsPinSheetNoNote => 'No note.';

  @override
  String get mapsPinSheetLoreLink => 'View lore entry';

  @override
  String mapsPinSheetLoreLinkTitled(String title) {
    return 'View \"$title\"';
  }

  @override
  String get mapsPinSheetOpenMap => 'Open map';

  @override
  String get mapsPinSheetEdit => 'Edit';

  @override
  String get mapsPinSheetDelete => 'Delete';

  @override
  String get mapsPinFormTitleLabel => 'Title';

  @override
  String get mapsPinFormTitleRequired => 'Enter a title.';

  @override
  String get mapsPinFormNoteLabel => 'Note (markdown)';

  @override
  String get mapsPinFormIcon => 'Icon';

  @override
  String get mapsPinFormColor => 'Color';

  @override
  String get mapsPinFormLoreLabel => 'Lore entry';

  @override
  String get mapsPinFormNoLore => 'None';

  @override
  String get mapsPinFormLinkedMapLabel => 'Leads to map';

  @override
  String get mapsPinFormNoMap => 'None';

  @override
  String get mapsPinFormVisibility => 'Visibility';

  @override
  String get mapsPinFormCancel => 'Cancel';

  @override
  String get mapsPinFormSave => 'Save';

  @override
  String get mapsTabNewTitle => 'New map';

  @override
  String get mapsTabCreated => 'Map created.';

  @override
  String get mapsTabEditTitle => 'Edit map';

  @override
  String get mapsTabUpdated => 'Map updated.';

  @override
  String get mapsTabDeleteTitle => 'Delete map';

  @override
  String mapsTabDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\" and all its pins?';
  }

  @override
  String get mapsTabDeleteConfirm => 'Delete';

  @override
  String get mapsTabDeleted => 'Map deleted.';

  @override
  String get mapsTabUpload => 'Upload map';

  @override
  String get mapsTabEmptyDm => 'There are no maps in this campaign yet';

  @override
  String mapsTabEmptyPlayer(String gm) {
    return 'The $gm has not published any maps yet';
  }

  @override
  String get mapsTabMenuEdit => 'Edit';

  @override
  String get mapsTabMenuDelete => 'Delete';

  @override
  String get mapsFormNameLabel => 'Name';

  @override
  String get mapsFormNameRequired => 'Enter a name.';

  @override
  String get mapsFormVisibility => 'Visibility';

  @override
  String get mapsFormCancel => 'Cancel';

  @override
  String get mapsFormSave => 'Save';

  @override
  String get mapsFormStartCovered => 'Start covered';

  @override
  String get mapsFormStartCoveredHint => 'Players see nothing until you reveal parts of it.';

  @override
  String get mapsFogShapeRectangle => 'Rectangle';

  @override
  String get mapsFogShapeBrush => 'Brush';

  @override
  String get mapsFogCoverAll => 'Cover all';

  @override
  String get mapsTableLoadError => 'The maps could not be loaded';

  @override
  String get mapsTableRetry => 'Retry';

  @override
  String get mapsTableTitle => 'Combat and map';

  @override
  String get mapsTableNoMaps => 'There are no maps yet';

  @override
  String get mapsTableNoMapsMessage =>
      'The table shows a campaign map and takes it to the TV or the projector. Upload one in Maps.';

  @override
  String get mapsTableGoMaps => 'Go to Maps';

  @override
  String get mapsToolMove => 'Move';

  @override
  String get mapsToolPin => 'New point';

  @override
  String get mapsToolReveal => 'Reveal';

  @override
  String get mapsToolCover => 'Cover';

  @override
  String get mapsShortcutMove => 'Move: drag the map or a point';

  @override
  String get mapsShortcutNewPin => 'New point: click where it goes';

  @override
  String get mapsShortcutReveal => 'Reveal: drag a rectangle or paint to remove the fog';

  @override
  String get mapsShortcutCover => 'Cover: drag a rectangle or paint to add fog';

  @override
  String get mapsShortcutUndo => 'Undo the last fog change';

  @override
  String get mapsShortcutBrushSmaller => 'Smaller brush';

  @override
  String get mapsShortcutBrushBigger => 'Bigger brush';

  @override
  String get mapsShortcutViewAsPlayers => 'View as players';

  @override
  String get mapsShortcutBringToTable => 'Bring what you see to the table';

  @override
  String get mapsShortcutPauseTable => 'Pause the table or show it again';

  @override
  String get mapsShortcutHelp => 'This sheet of shortcuts';

  @override
  String get mapsShortcutGroupTools => 'Tools';

  @override
  String get mapsShortcutGroupFog => 'Fog';

  @override
  String get mapsShortcutGroupTable => 'The table';

  @override
  String get mapsShortcutGroupHelp => 'Help';

  @override
  String get mapsShortcutsTitle => 'Shortcuts';

  @override
  String get mapsShortcutsTitleWithHints => 'Table tools';

  @override
  String get mapsShortcutsTypingNote => 'Single-letter keys do nothing while you type in a field.';

  @override
  String get mapsShortcutsClose => 'Close';

  @override
  String get mapsShortcutHelpKeys => '? or F1';

  @override
  String get mapsViewerFogConflict => 'Someone else changed this map\'s fog: theirs was loaded.';

  @override
  String get mapsFogSaveError =>
      'The fog could not be saved. It will be retried with the next stroke.';

  @override
  String get mapsViewerTitle => 'Map';

  @override
  String get mapsViewerFullScreen => 'Full screen';

  @override
  String get mapsViewerFogEnd => 'Finish with the fog';

  @override
  String get mapsViewerFogStart => 'Cover or reveal parts of the map';

  @override
  String get mapsViewerFog => 'Fog';

  @override
  String mapsViewerViewAsDm(String gm) {
    return 'View as $gm';
  }

  @override
  String get mapsViewerViewAsPlayers => 'View as players';

  @override
  String get mapsViewerAddPin => 'Add pin';

  @override
  String get mapsFogBarUnsaved => 'Unsaved changes';

  @override
  String get mapsFogBarSaving => 'Saving…';

  @override
  String get mapsFogBarSaved => 'Fog saved';

  @override
  String get mapsFogBarCover => 'Cover';

  @override
  String get mapsFogBarReveal => 'Reveal';

  @override
  String get mapsFogBarSmaller => 'Smaller brush';

  @override
  String get mapsFogBarBigger => 'Bigger brush';

  @override
  String get mapsFogBarUndo => 'Undo';

  @override
  String get mapsFogBarDone => 'Done';

  @override
  String get mapsTableFogConflict =>
      'The fog changed on another device: the latest version was reloaded.';

  @override
  String get mapsTableWindowError => 'The table window could not be opened or updated.';

  @override
  String mapsTableBrought(String name) {
    return 'On the table: $name';
  }

  @override
  String get mapsTableBringError => 'The map could not be brought to the table.';

  @override
  String mapsParentTitle(String name) {
    return 'Which map does $name hang from?';
  }

  @override
  String get mapsParentAuto => 'By its points (automatic)';

  @override
  String get mapsParentTop => 'At the very top';

  @override
  String get mapsParentShow => 'Show to players';

  @override
  String get mapsParentHide => 'Hide from players';

  @override
  String mapsParentNowDmOnly(String gm) {
    return 'Now it is $gm only';
  }

  @override
  String get mapsParentNowPlayers => 'Now players see it';

  @override
  String mapsVisibilityShowTitle(String name) {
    return 'Show «$name» to players';
  }

  @override
  String mapsVisibilityHideTitle(String name) {
    return 'Hide «$name» from players';
  }

  @override
  String get mapsVisibilityShowMessage =>
      'Players will be able to see this map and its visible points on their devices. Make sure it does not show anything they should not discover yet.';

  @override
  String get mapsVisibilityHideMessage =>
      'Players will no longer see this map and its points on their devices. The table (TV or projector) does not change: it only shows what you bring with \"Bring to the table\".';

  @override
  String get mapsVisibilityShowConfirm => 'Show';

  @override
  String get mapsVisibilityHideConfirm => 'Hide';

  @override
  String mapsVisibilityShown(String name) {
    return 'Players now see «$name».';
  }

  @override
  String mapsVisibilityHidden(String name, String gm) {
    return '«$name» is now $gm only.';
  }

  @override
  String get mapsTableStatusOff => 'The table is off.';

  @override
  String get mapsTableStatusPaused => 'Paused: the table shows nothing.';

  @override
  String get mapsTableStatusWaiting => 'The table is waiting: you have not brought anything yet.';

  @override
  String mapsTableStatusLive(String name) {
    return 'Live on the table: $name';
  }

  @override
  String mapsTableStatusLiveReframed(String name) {
    return 'Live on the table: $name (the TV has a different framing; L brings yours)';
  }

  @override
  String mapsTableStatusOn(String name) {
    return 'On the table: $name (not what you see)';
  }

  @override
  String get mapsTableViewAsPlayers => 'View as players';

  @override
  String get mapsTableViewAsPlayersTooltip => 'View as players (J)';

  @override
  String get mapsTableBringTooltip => 'Bring to the table (L)';

  @override
  String get mapsTableBring => 'Bring to the table';

  @override
  String get mapsTableResumeTooltip => 'Resume (B)';

  @override
  String get mapsTablePauseTooltip => 'Pause (B)';

  @override
  String get mapsTableResume => 'Resume';

  @override
  String get mapsTablePause => 'Pause';

  @override
  String get mapsTableCloseTooltip => 'Close the table window';

  @override
  String get mapsTableOpenTooltip => 'Open the table window on standby, showing nothing';

  @override
  String get mapsTableTurnOff => 'Turn off';

  @override
  String get mapsTableTurnOn => 'Turn on';

  @override
  String get mapsTableLive => 'Live on the table';

  @override
  String get mapsWorkbenchShowPanel => 'Show the maps panel';

  @override
  String get mapsWorkbenchHidePanel => 'Hide the maps panel';

  @override
  String get mapsWorkbenchBack => 'Back';

  @override
  String get mapsWorkbenchHideList => 'Hide the list of maps';

  @override
  String get mapsWorkbenchShowList => 'Show the list of maps';

  @override
  String get mapsWorkbenchSearch => 'Search map';

  @override
  String get mapsWorkbenchNoMaps => 'There are no maps yet.';

  @override
  String get mapsWorkbenchNoMatch => 'No map has that name.';

  @override
  String get mapsToolsUnsaved => 'Unsaved changes';

  @override
  String get mapsToolsSaving => 'Saving the fog…';

  @override
  String get mapsToolsSaved => 'Fog saved';

  @override
  String get mapsToolsSmallerTooltip => 'Smaller brush ([)';

  @override
  String get mapsToolsBiggerTooltip => 'Bigger brush (])';

  @override
  String get mapsToolsUndoTooltip => 'Undo (Ctrl+Z)';

  @override
  String get mapsToolsUndo => 'Undo';

  @override
  String get mapsToolsHelp => 'Shortcuts (?)';

  @override
  String get loreCategoryWorld => 'World';

  @override
  String get loreCategoryRegion => 'Regions';

  @override
  String get loreCategoryPlace => 'Places';

  @override
  String get loreCategoryNpc => 'NPCs';

  @override
  String get loreCategoryFaction => 'Factions';

  @override
  String get loreCategoryEvent => 'Events';

  @override
  String get loreCategoryQuest => 'Quests';

  @override
  String get loreCategoryNote => 'Notes';

  @override
  String get loreCategoryOther => 'Other';

  @override
  String get loreTabNew => 'New entry';

  @override
  String get loreTabSearch => 'Search the lore';

  @override
  String get loreTabEmptyDm => 'There are no lore entries in this campaign yet';

  @override
  String loreTabEmptyPlayer(String gm) {
    return 'The $gm has not published any lore yet';
  }

  @override
  String get loreTabNoMatch => 'No entry matches the search';

  @override
  String loreTabIn(String parent) {
    return 'In $parent';
  }

  @override
  String get loreEntryTitle => 'Lore';

  @override
  String get loreEntryEdit => 'Edit';

  @override
  String get loreEntryDelete => 'Delete';

  @override
  String get loreEntryDeleteTitle => 'Delete entry';

  @override
  String loreEntryDeleteMessage(String title) {
    return 'Are you sure you want to delete \"$title\"? Its sub-entries will move to the root level.';
  }

  @override
  String get loreEntryDeleteConfirm => 'Delete';

  @override
  String get loreEntryDeleted => 'Entry deleted.';

  @override
  String loreEntryMissing(String slug) {
    return 'There is no entry \"$slug\".';
  }

  @override
  String get loreEntryEmpty => 'This entry has no content.';

  @override
  String get loreEntryChildren => 'Sub-entries';

  @override
  String get loreEntryGallery => 'Gallery';

  @override
  String get loreEntryFiles => 'Attached files';

  @override
  String get loreEntryClose => 'Close';

  @override
  String get loreEditorNewTitle => 'New entry';

  @override
  String get loreEditorEditTitle => 'Edit entry';

  @override
  String loreEditorDmOnly(String gm) {
    return 'Only the $gm can edit the lore.';
  }

  @override
  String get loreEditorCreated => 'Entry created.';

  @override
  String get loreEditorSaved => 'Entry saved.';

  @override
  String get loreEditorSave => 'Save';

  @override
  String get loreEditorTabEdit => 'Edit';

  @override
  String get loreEditorTabPreview => 'Preview';

  @override
  String get loreEditorTitleLabel => 'Title';

  @override
  String get loreEditorTitleRequired => 'Enter a title.';

  @override
  String get loreEditorCategory => 'Category';

  @override
  String get loreEditorVisibility => 'Visibility';

  @override
  String get loreEditorParent => 'Parent entry';

  @override
  String get loreEditorNoParent => 'None (root)';

  @override
  String get loreEditorContent => 'Content (markdown)';

  @override
  String get loreEditorContentHelp => 'Link other entries with [[slug]].';

  @override
  String get loreEditorUntitled => 'Untitled';

  @override
  String get loreEditorImages => 'Attached images';

  @override
  String get loreEditorCoverHint => 'Tap the star on an image to use it as the cover.';

  @override
  String get loreEditorAttach => 'Attach image';

  @override
  String get loreEditorCoverRemove => 'Remove cover';

  @override
  String get loreEditorCoverSet => 'Use as cover';

  @override
  String get loreEditorImageRemove => 'Remove image';

  @override
  String get adminImportEntry => 'Entry';

  @override
  String adminImportEntryNumber(int number) {
    return 'Entry $number';
  }

  @override
  String get adminContentTitle => 'Packs';

  @override
  String get adminContentImportButton => 'Import pack';

  @override
  String get adminContentImporting => 'Importing pack';

  @override
  String adminContentReportTitle(String pack, String previous, String version) {
    return 'Replace $pack $previous with $version';
  }

  @override
  String adminContentReportSummary(int added, int changed, int removed, int renamed) {
    return '$added added · $changed changed · $removed removed · $renamed renamed';
  }

  @override
  String get adminContentReportNoCharacters => 'No character uses the changed content.';

  @override
  String adminContentReportAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters use what changed:',
      one: '1 character uses what changed:',
    );
    return '$_temp0';
  }

  @override
  String adminContentReportAdded(String names) {
    return 'New: $names';
  }

  @override
  String adminContentReportChanged(String names) {
    return 'Changed: $names';
  }

  @override
  String adminContentReportRemoved(String names) {
    return 'Removed: $names';
  }

  @override
  String adminContentReportMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String adminContentReportCharacter(String character, String player) {
    return '$character · $player';
  }

  @override
  String get adminContentReportNoPlayer => 'no player';

  @override
  String adminContentReportRemovedUse(String type, String name) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'races': 'Has to choose another race instead of $name.',
      'subraces': 'Has to choose another subrace instead of $name.',
      'backgrounds': 'Has to choose another background instead of $name.',
      'classes': 'Has to choose another class instead of $name.',
      'subclasses': 'Has to choose another subclass instead of $name.',
      'spells': 'Has to choose another spell instead of $name.',
      'feats': 'Has to choose another feat instead of $name.',
      'options': 'Has to choose another option instead of $name.',
      'creatures': 'Has to choose another companion instead of $name.',
      'items': 'Has to replace or drop the item $name.',
      'other': 'Has to replace $name.',
    });
    return '$_temp0';
  }

  @override
  String adminContentReportChangedUse(String name) {
    return 'Has to review what changed in $name.';
  }

  @override
  String adminContentReportRenamedUse(String name) {
    return 'Nothing to do: $name moves over by itself.';
  }

  @override
  String get adminContentReportCancel => 'Cancel';

  @override
  String get adminContentReportConfirm => 'Replace';

  @override
  String adminContentReportImportTitle(String pack, String version) {
    return 'Import $pack $version';
  }

  @override
  String get adminContentReportImport => 'Import';

  @override
  String get adminContentReportTranslated => 'Translated elements:';

  @override
  String adminContentReportWithoutTarget(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count translations will be left without their element:',
      one: '1 translation will be left without its element:',
    );
    return '$_temp0';
  }

  @override
  String adminContentReportElement(String name, String type) {
    return '$name ($type)';
  }

  @override
  String adminContentImported(String name) {
    return 'Pack \"$name\" imported.';
  }

  @override
  String adminContentImportedWithCounts(String name, String summary) {
    return 'Pack \"$name\" imported: $summary.';
  }

  @override
  String get adminContentErrorForbidden => 'Only an administrator can manage content packs.';

  @override
  String get adminContentErrorTooLarge => 'The pack exceeds the maximum allowed size (20 MB).';

  @override
  String get adminContentRetry => 'Retry';

  @override
  String adminContentEmpty(String source) {
    return 'There are no content packs. The $source content is always available.';
  }

  @override
  String get adminContentDeleteTitle => 'Delete pack';

  @override
  String adminContentDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? Its content will no longer be available; characters that use it will mark it as unavailable.';
  }

  @override
  String get adminContentDeleteConfirm => 'Delete';

  @override
  String get adminContentDeleted => 'Pack deleted.';

  @override
  String get adminContentDeleteBasePack => 'The base pack of the system cannot be deleted.';

  @override
  String get adminContentDeleteRequired => 'Other packs require it: delete them first.';

  @override
  String get adminContentDeleteGone => 'The pack no longer exists.';

  @override
  String adminContentSystem(String id) {
    return 'System $id';
  }

  @override
  String adminContentVersion(String version) {
    return 'Version $version';
  }

  @override
  String adminContentFormat(int version) {
    return 'Format $version';
  }

  @override
  String get adminContentBuiltIn => 'Built in';

  @override
  String adminContentImportedOn(String date) {
    return 'Imported on $date';
  }

  @override
  String adminContentEdition(String edition) {
    return 'Edition $edition';
  }

  @override
  String adminContentReleasedOn(String date) {
    return 'Released on $date';
  }

  @override
  String adminContentRequires(String packs) {
    return 'Requires: $packs';
  }

  @override
  String get adminContentInvalidTitle => 'The pack is not valid';

  @override
  String get adminContentClose => 'Close';

  @override
  String get adminCancel => 'Cancel';

  @override
  String get adminExportTitle => 'Export users';

  @override
  String get adminExportIntro =>
      'The file carries the email, name, role and status of each user. It never carries passwords: on the other server each user receives the setup email.';

  @override
  String get adminExportUsersLabel => 'Users';

  @override
  String get adminExportAll => 'All users';

  @override
  String adminExportMembersOf(String name) {
    return 'Members of $name';
  }

  @override
  String get adminExportSubmit => 'Export';

  @override
  String get adminImportTitle => 'Import users';

  @override
  String adminImportCreateTitle(int count) {
    return 'To be created ($count)';
  }

  @override
  String get adminImportCreateEmpty => 'No new users.';

  @override
  String adminImportInactive(String email) {
    return '$email · inactive';
  }

  @override
  String adminImportSkipTitle(int count) {
    return 'Skipped ($count)';
  }

  @override
  String adminImportInvalidTitle(int count) {
    return 'Invalid ($count)';
  }

  @override
  String get adminImportNone => 'None.';

  @override
  String get adminImportSendEmails => 'Send the setup emails';

  @override
  String get adminImportSendEmailsHint => 'If not, resend them later from the list.';

  @override
  String adminImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count users',
      one: 'Import 1 user',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersTitle => 'Users';

  @override
  String get adminUsersExportTooltip => 'Export users';

  @override
  String get adminUsersImportTooltip => 'Import users';

  @override
  String get adminUsersContentTooltip => 'Packs';

  @override
  String get adminUsersNewUser => 'New user';

  @override
  String get adminUsersSearchHint => 'Search by name or email';

  @override
  String get adminUsersRetry => 'Retry';

  @override
  String get adminUsersEmpty => 'No users found.';

  @override
  String get adminUsersCreated => 'User created. The setup email has been sent.';

  @override
  String get adminUsersErrorDuplicate => 'A user with that email already exists.';

  @override
  String get adminUsersErrorInvalid => 'Invalid data. Check the email and the name.';

  @override
  String get adminUsersExported => 'Users exported.';

  @override
  String get adminUsersErrorCampaignGone => 'The campaign no longer exists.';

  @override
  String get adminUsersErrorBadFile => 'The file is not a valid OpenTRPG users file.';

  @override
  String get adminUsersErrorFileTooLarge => 'The file exceeds 5 MB.';

  @override
  String adminUsersImportCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count users created',
      one: '1 user created',
    );
    return '$_temp0';
  }

  @override
  String adminUsersImportEmailsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emails sent',
      one: '1 email sent',
    );
    return '$_temp0';
  }

  @override
  String adminUsersImportEmailsFailed(int count) {
    return '$count emails not sent (resend them from the list)';
  }

  @override
  String adminUsersSetupResent(String email) {
    return 'Setup email resent to $email.';
  }

  @override
  String get adminUsersDeactivated => 'User deactivated.';

  @override
  String get adminUsersActivated => 'User activated.';

  @override
  String get adminUsersErrorSelfDeactivate => 'You cannot deactivate yourself.';

  @override
  String adminUsersRoleDialogTitle(String name) {
    return 'Role of $name';
  }

  @override
  String get adminUsersRoleUpdated => 'Role updated.';

  @override
  String get adminUsersErrorSelfDemote => 'You cannot remove your own administrator role.';

  @override
  String get adminUsersInactive => 'Inactive';

  @override
  String get adminUsersPendingSetup => 'Pending setup';

  @override
  String get adminUsersResendSetup => 'Resend setup email';

  @override
  String get adminUsersDeactivate => 'Deactivate';

  @override
  String get adminUsersActivate => 'Activate';

  @override
  String get adminUsersChangeRole => 'Change role';

  @override
  String get changeRequestsTitle => 'Change requests';

  @override
  String get changeRequestsTitleToApprove => 'To approve';

  @override
  String get changeRequestsFilterPending => 'Pending';

  @override
  String get changeRequestsFilterApproved => 'Approved';

  @override
  String get changeRequestsFilterRejected => 'Rejected';

  @override
  String get changeRequestsFilterCancelled => 'Cancelled';

  @override
  String get changeRequestsFilterAll => 'All';

  @override
  String get changeRequestsRetry => 'Retry';

  @override
  String get changeRequestsEmpty => 'There are no requests in this list';

  @override
  String get changeRequestsApproveTitle => 'Approve request';

  @override
  String get changeRequestsApproveLabel => 'Comment (optional)';

  @override
  String get changeRequestsApprove => 'Approve';

  @override
  String get changeRequestsApproved => 'Request approved.';

  @override
  String get changeRequestsRejectTitle => 'Reject request';

  @override
  String get changeRequestsRejectLabel => 'Reason for rejection';

  @override
  String get changeRequestsReject => 'Reject';

  @override
  String get changeRequestsRejected => 'Request rejected.';

  @override
  String get changeRequestsCancelTitle => 'Cancel request';

  @override
  String get changeRequestsCancelMessage => 'Are you sure you want to cancel this request?';

  @override
  String get changeRequestsCancelled => 'Request cancelled.';

  @override
  String get changeRequestsCharacter => 'Character';

  @override
  String changeRequestsRequestedBy(String name) {
    return 'Requested by $name';
  }

  @override
  String changeRequestsResolvedBy(String name) {
    return 'Resolved by $name';
  }

  @override
  String changeRequestsComment(String comment) {
    return 'Comment: $comment';
  }

  @override
  String get changeRequestsCommentRequired => 'Enter a comment';

  @override
  String get changeRequestsBack => 'Back';

  @override
  String get changeRequestsNoDetails => 'This request includes no detailed changes.';

  @override
  String get changeRequestsActivateDetail =>
      'The character will go from draft to active and enter play.';

  @override
  String get changeRequestsItem => 'Item';

  @override
  String get changeRequestsQuantityToRemove => 'Quantity to remove';

  @override
  String get changeRequestsHad => 'Had';

  @override
  String changeRequestsHadLeft(int had, int left) {
    return '$had; $left will remain';
  }

  @override
  String get changeRequestsReceives => 'Receives';

  @override
  String get changeRequestsGives => 'Gives';

  @override
  String get changeRequestsWillHave => 'Will have';

  @override
  String get changeRequestsReason => 'Reason';

  @override
  String get changeRequestsFieldColumn => 'Field';

  @override
  String get changeRequestsBeforeColumn => 'Before';

  @override
  String get changeRequestsAfterColumn => 'After';

  @override
  String get changeRequestsNoBefore => '? = previous value not saved';

  @override
  String get changeRequestsCustom => 'Custom';

  @override
  String get changeRequestsCatalog => 'Catalog';

  @override
  String get changeRequestsModifiers => 'Modifiers to the character';

  @override
  String get appearanceTitle => 'Customization';

  @override
  String get appearanceReset => 'Reset';

  @override
  String get appearanceResetDone => 'Customization reset.';

  @override
  String get appearanceSectionPalette => 'Palette';

  @override
  String get appearanceSectionMode => 'Mode';

  @override
  String get appearanceModeDark => 'Dark';

  @override
  String get appearanceModeLight => 'Light';

  @override
  String get appearanceModeSystem => 'System';

  @override
  String get appearanceSectionTitleFont => 'Title font';

  @override
  String get appearanceSectionBodyFont => 'Text font';

  @override
  String get appearanceTitleFontSample => 'The crypt of the forgotten king';

  @override
  String get appearanceBodyFontSampleGeneric => 'Roll 2d6 + 3: the result is 11.';

  @override
  String get appearanceSectionTextSize => 'Text size';

  @override
  String get appearanceTextSizeNormal => 'Normal';

  @override
  String get appearanceTextSizeLarge => 'Large';

  @override
  String get appearanceTextSizeExtraLarge => 'Extra large';

  @override
  String get appearanceSectionSurfaces => 'Surfaces';

  @override
  String get appearanceTextures => 'Textures';

  @override
  String get appearanceTexturesHint => 'A very subtle grain on the backgrounds.';

  @override
  String get appearanceSectionMotion => 'Animations';

  @override
  String get appearanceMotionAll => 'All';

  @override
  String get appearanceMotionReduced => 'Reduced';

  @override
  String get appearanceMotionHint =>
      'With “Reduced” effects are not animated: their result is shown directly.';

  @override
  String get appearanceSectionUnits => 'Units';

  @override
  String get appearanceUnitsMetric => 'Metric (m, kg)';

  @override
  String get appearanceUnitsImperial => 'Imperial (ft, lb)';

  @override
  String appearancePaletteSemantics(String name) {
    return 'Palette $name';
  }

  @override
  String get appearancePaletteSample => 'Aa';

  @override
  String get appearancePaletteOk => 'OK';

  @override
  String get appearanceSectionStyle => 'Style';

  @override
  String get appearanceStyleNotebook => 'Notebook';

  @override
  String get appearanceStyleNotebookHint => 'A faint grid, framed cards and boxes you cross out.';

  @override
  String get appearanceStyleSignage => 'Signage';

  @override
  String get appearanceStyleSignageHint =>
      'Filled cards, large numbers and icons in their meaning color.';

  @override
  String get appearanceSectionMeanings => 'Meaning colors';

  @override
  String get appearanceMeaningDamage => 'Damage';

  @override
  String get appearanceMeaningHealing => 'Healing';

  @override
  String get appearanceMeaningMagic => 'Magic';

  @override
  String get appearanceMeaningPending => 'Pending';

  @override
  String get appearanceMeaningsHint => 'They mean the same in every palette.';

  @override
  String get libraryCategoryRules => 'Rules';

  @override
  String get libraryCategoryAdventure => 'Adventures';

  @override
  String get libraryCategorySupplement => 'Supplements';

  @override
  String get libraryCategoryHomebrew => 'Homebrew';

  @override
  String get libraryCategoryOther => 'Other';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryUpload => 'Upload PDF';

  @override
  String get libraryAdded => 'Document added to the library.';

  @override
  String get libraryDeleteTitle => 'Delete document';

  @override
  String libraryDeleteMessage(String title) {
    return 'Are you sure you want to delete \"$title\" from the library for everyone?';
  }

  @override
  String get libraryDelete => 'Delete';

  @override
  String get libraryDeleted => 'Document deleted.';

  @override
  String libraryDownloaded(String title) {
    return '\"$title\" is now available offline.';
  }

  @override
  String get libraryOpenNoApp => 'There is no app to open PDFs on this device.';

  @override
  String get libraryOpenFailed => 'The document could not be opened with another app.';

  @override
  String get libraryViewInApp => 'View in the app';

  @override
  String get libraryDownloadRemoved => 'Download removed.';

  @override
  String get libraryRecommended => 'Document recommended.';

  @override
  String get libraryUnrecommended => 'No longer recommended.';

  @override
  String get libraryOfflineBanner => 'Offline: only downloaded documents are shown.';

  @override
  String get librarySearchHint => 'Search documents';

  @override
  String get libraryFilterRecommended => 'Recommended';

  @override
  String get libraryFilterAll => 'All';

  @override
  String get libraryEmptyLibrary => 'The library has no documents yet';

  @override
  String get libraryEmptyFilter => 'No document matches the filter';

  @override
  String libraryPagesShort(int count) {
    return '$count pp.';
  }

  @override
  String get libraryStatusIdle => 'Not downloaded';

  @override
  String get libraryStatusDownloading => 'Downloading…';

  @override
  String get libraryStatusAvailable => 'Available offline';

  @override
  String libraryDmNote(String note, String gm) {
    return '$gm note: $note';
  }

  @override
  String get libraryRemoveRecommended => 'Remove from recommended';

  @override
  String get libraryRecommendInCampaign => 'Recommend in the campaign';

  @override
  String get libraryDownload => 'Download';

  @override
  String get libraryCancelDownload => 'Cancel download';

  @override
  String get libraryRemoveDownload => 'Remove download';

  @override
  String get libraryFormTitle => 'New document';

  @override
  String get libraryFormTitleField => 'Title';

  @override
  String get libraryFormTitleRequired => 'Enter a title.';

  @override
  String get libraryFormDescription => 'Description (optional)';

  @override
  String get libraryFormCategory => 'Category';

  @override
  String get libraryCancel => 'Cancel';

  @override
  String get libraryFormSubmit => 'Upload';

  @override
  String get libraryDocumentDefaultTitle => 'Document';

  @override
  String get libraryPanelLoadFailed => 'Could not load. Retry';

  @override
  String get libraryPanelEmptyTitle => 'No documents';

  @override
  String get libraryPanelEmptyMessage => 'Upload PDFs to the library to read them from the table.';

  @override
  String get libraryPanelSearchHint => 'Search document';

  @override
  String get libraryPanelRecommendedHeading => 'Recommended for the campaign';

  @override
  String get libraryPanelLibraryHeading => 'Library';

  @override
  String get libraryPanelNoMatches => 'No document matches the search.';

  @override
  String libraryPanelPages(int count) {
    return '$count pages';
  }

  @override
  String get libraryGoToPage => 'Go to page';

  @override
  String libraryPageRange(int count) {
    return 'From 1 to $count';
  }

  @override
  String get libraryGo => 'Go';

  @override
  String get libraryBackToList => 'Back to the list';

  @override
  String get libraryPreviousPage => 'Previous page';

  @override
  String get libraryJumpToPage => 'Go to a page';

  @override
  String get libraryNextPage => 'Next page';

  @override
  String get libraryZoomOut => 'Zoom out';

  @override
  String get libraryZoomIn => 'Zoom in';

  @override
  String get libraryOpenInTab => 'Open in a tab';

  @override
  String get libraryPdfOpenFailed => 'The document could not be opened.';

  @override
  String get libraryPdfSearchTooltip => 'Search in the document (Ctrl+F)';

  @override
  String get libraryPdfOpening => 'Opening…';

  @override
  String get libraryPdfSearching => 'Searching…';

  @override
  String get libraryPdfNoResults => 'No results';

  @override
  String get libraryPdfSearchHint => 'Search in the document';

  @override
  String get libraryPdfPrevious => 'Previous (Shift+Enter)';

  @override
  String get libraryPdfNext => 'Next (Enter)';

  @override
  String get libraryPdfClose => 'Close (Esc)';

  @override
  String get levelUpContinue => 'Continue';

  @override
  String get titleFontSameAsBody => 'Same as the text';

  @override
  String get bodyFontSystem => 'System font';

  @override
  String get paletteEmberName => 'Nebula';

  @override
  String get paletteEmberDescription => 'Graphite with a hint of violet and a lavender accent.';

  @override
  String get paletteGraphiteName => 'Onyx';

  @override
  String get paletteGraphiteDescription => 'Neutral grey with a bone white accent. The most sober.';

  @override
  String get paletteGoldName => 'Amber';

  @override
  String get paletteGoldDescription => 'Warm brown with a copper accent.';

  @override
  String get paletteForestName => 'Abyss';

  @override
  String get paletteForestDescription => 'Very dark green with a turquoise accent.';

  @override
  String get paletteArcaneName => 'Glacier';

  @override
  String get paletteArcaneDescription => 'Night blue with an ice accent.';

  @override
  String get paletteBloodName => 'Dragon blood';

  @override
  String get paletteBloodDescription => 'Dark wine with a rosy ruby accent.';

  @override
  String get brandSemantics => 'OpenTRPG, tabletop RPG';

  @override
  String get brandRuby => 'tabletop RPG';

  @override
  String get contentErrorRetry => 'Retry';

  @override
  String dmOnlyBadge(String gm) {
    return '$gm only';
  }

  @override
  String get floatingPanelHelp => 'Help';

  @override
  String get floatingPanelUnpin => 'Unpin';

  @override
  String get floatingPanelPin => 'Pin to the side';

  @override
  String get floatingPanelClose => 'Close';

  @override
  String get infiniteScrollRetry => 'Retry';

  @override
  String get offlineNeedsConnection => 'You need a connection';

  @override
  String get offlineAgeMoment => 'a moment ago';

  @override
  String offlineAgeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String offlineAgeHours(int count) {
    return '$count h ago';
  }

  @override
  String offlineAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String offlineBanner(String age) {
    return 'Offline · data from $age';
  }

  @override
  String get selectionGridDetail => 'View details';

  @override
  String get sourceChipHomebrew => 'Campaign';

  @override
  String catalogProvenancePage(String page) {
    return 'p. $page';
  }

  @override
  String get breakdownEmpty => 'No breakdown available.';

  @override
  String get breakdownTotal => 'Total';

  @override
  String get statValueHint => 'View breakdown';

  @override
  String get moneyBreakdownTitle => 'Coins';

  @override
  String get moneyBreakdownHint => 'View the coins';

  @override
  String requirementUnmet(String label) {
    return 'Missing: $label';
  }

  @override
  String requirementUnmetReason(String label, String reason) {
    return 'Missing: $label ($reason)';
  }

  @override
  String requirementJudged(String label, String gm) {
    return '$label · The $gm decides';
  }

  @override
  String requirementUnknown(String label) {
    return '$label · No data';
  }

  @override
  String requirementMetSemantics(String label) {
    return 'Met: $label';
  }

  @override
  String requirementJudgedSemantics(String label, String gm) {
    return 'The $gm decides: $label';
  }

  @override
  String requirementUnknownSemantics(String label) {
    return 'No data: $label';
  }

  @override
  String get triggerLinePrefix => 'Triggers: ';

  @override
  String elementUsesPrefix(int current) {
    return 'Uses: $current of ';
  }

  @override
  String get sessionsStatusScheduled => 'Scheduled';

  @override
  String get sessionsStatusCancelled => 'Cancelled';

  @override
  String get sessionsStatusDone => 'Done';

  @override
  String get sessionsRsvpYes => 'Yes';

  @override
  String get sessionsRsvpNo => 'No';

  @override
  String get sessionsRsvpMaybe => 'Maybe';

  @override
  String get sessionsReminderPending => 'Pending';

  @override
  String get sessionsReminderSent => 'Sent';

  @override
  String get sessionsReminderFailed => 'Failed';

  @override
  String sessionsMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String sessionsHours(int hours) {
    return '$hours h';
  }

  @override
  String sessionsHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String sessionsDays(int days) {
    return '$days days';
  }

  @override
  String sessionsOffsetBefore(String duration) {
    return '$duration before';
  }

  @override
  String sessionsNumber(int number) {
    return 'Session $number';
  }

  @override
  String sessionsHeading(int number, String title) {
    return 'Session $number · $title';
  }

  @override
  String get sessionsTitle => 'Session';

  @override
  String get sessionsErrorBadRequest => 'The session data is not valid.';

  @override
  String get sessionsErrorForbidden => 'You do not have permission to do that in this session.';

  @override
  String get sessionsErrorNotFound => 'The session does not exist or you do not have access.';

  @override
  String get sessionsErrorConflict => 'There was a conflict while saving. Try again.';

  @override
  String get sessionsRetry => 'Retry';

  @override
  String sessionsCountChip(String status, int count) {
    return '$status $count';
  }

  @override
  String sessionsCountPending(int count) {
    return 'Pending $count';
  }

  @override
  String get sessionsMyRsvpNone => 'No answer yet';

  @override
  String sessionsMyRsvp(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get sessionsNew => 'New session';

  @override
  String get sessionsViewList => 'List';

  @override
  String get sessionsViewCalendar => 'Calendar';

  @override
  String get sessionsUpcoming => 'Upcoming';

  @override
  String get sessionsPast => 'Past';

  @override
  String get sessionsNoneUpcoming => 'No sessions scheduled.';

  @override
  String get sessionsNonePast => 'No past sessions yet.';

  @override
  String get sessionsCalendarMonth => 'Month';

  @override
  String sessionsCalendarHint(String zone) {
    return 'Tap a day to see its sessions. Time zone: $zone.';
  }

  @override
  String sessionsDayEmpty(String date) {
    return 'No sessions on $date.';
  }

  @override
  String get sessionsJournalSearch => 'Search the journal';

  @override
  String get sessionsJournalEmpty => 'The journal is empty: there are no session summaries yet.';

  @override
  String get sessionsJournalNoResults => 'No session matches the search.';

  @override
  String get sessionsSummaryNone => 'No summary yet';

  @override
  String get sessionsSummaryEdit => 'Edit summary';

  @override
  String get sessionsSummaryWrite => 'Write summary';

  @override
  String get sessionsNoticeSent => 'Notice sent to the members.';

  @override
  String get sessionsDeleteTitle => 'Delete session';

  @override
  String sessionsDeleteMessage(String title) {
    return 'Are you sure you want to delete \"$title\"? Its answers and summary will be deleted.';
  }

  @override
  String get sessionsDelete => 'Delete';

  @override
  String get sessionsDeleted => 'Session deleted.';

  @override
  String get sessionsActionsTooltip => 'Session actions';

  @override
  String get sessionsMarkedDone => 'Session marked as done.';

  @override
  String get sessionsCancelled => 'Session cancelled.';

  @override
  String get sessionsRescheduled => 'Session rescheduled.';

  @override
  String get sessionsEdit => 'Edit';

  @override
  String get sessionsMarkDone => 'Mark as done';

  @override
  String get sessionsCancel => 'Cancel session';

  @override
  String get sessionsReschedule => 'Schedule again';

  @override
  String get sessionsNotify => 'Send notice';

  @override
  String sessionsTimeZone(String zone) {
    return 'Time zone: $zone';
  }

  @override
  String sessionsDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get sessionsNotes => 'Notes';

  @override
  String get sessionsRsvpSaved => 'Answer saved.';

  @override
  String get sessionsIsCancelled => 'The session is cancelled.';

  @override
  String get sessionsRsvpQuestion => 'Are you coming?';

  @override
  String get sessionsCommentLabel => 'Comment (optional)';

  @override
  String get sessionsCommentHelper => 'Sent along with your answer.';

  @override
  String get sessionsCommentSave => 'Save comment';

  @override
  String get sessionsResponses => 'Responses';

  @override
  String get sessionsMemberPending => 'Pending';

  @override
  String get sessionsReminders => 'Email reminders';

  @override
  String get sessionsRemindersEmpty => 'There are no pending reminders.';

  @override
  String sessionsReminderDelivery(String when) {
    return 'Delivery: $when';
  }

  @override
  String get sessionsSummary => 'Summary';

  @override
  String get sessionsSummaryEmptyDm => 'No summary yet.';

  @override
  String get sessionsSummaryEmptyPlayer => 'There is no summary of this session yet.';

  @override
  String get sessionsNextTitle => 'Next session';

  @override
  String sessionsConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmed',
      one: '1 confirmed',
    );
    return '$_temp0';
  }

  @override
  String get sessionsOpenTable => 'Open the table';

  @override
  String get sessionsOpenCampaign => 'Open the campaign';

  @override
  String sessionsOpenCharacter(String name) {
    return 'Open $name';
  }

  @override
  String get sessionsNoticeIntro => 'An email will be sent now to the members who have it enabled.';

  @override
  String get sessionsNoticeSubject => 'Subject';

  @override
  String get sessionsNoticeSubjectRequired => 'Enter the subject.';

  @override
  String get sessionsNoticeMessage => 'Message';

  @override
  String get sessionsNoticeMessageRequired => 'Write the message.';

  @override
  String get sessionsNoticeSend => 'Send';

  @override
  String get sessionsDialogCancel => 'Cancel';

  @override
  String get sessionsSave => 'Save';

  @override
  String get sessionsEditTitle => 'Edit session';

  @override
  String sessionsFormDmOnly(String gm) {
    return 'Only the $gm can schedule sessions.';
  }

  @override
  String get sessionsPickDateHelp => 'Session date';

  @override
  String sessionsPickTimeHelp(String zone) {
    return 'Session time ($zone)';
  }

  @override
  String sessionsZoneUnknown(String zone) {
    return 'The time zone $zone is not recognized.';
  }

  @override
  String get sessionsScheduled => 'Session scheduled.';

  @override
  String get sessionsSaved => 'Session saved.';

  @override
  String get sessionsPreview => 'Preview';

  @override
  String get sessionsFieldTitle => 'Title';

  @override
  String get sessionsTitleRequired => 'Enter a title.';

  @override
  String get sessionsPickDate => 'Pick a date';

  @override
  String get sessionsPickTime => 'Pick a time';

  @override
  String sessionsCampaignZone(String zone) {
    return 'Campaign time zone: $zone';
  }

  @override
  String get sessionsDateRequired => 'Pick the date and time.';

  @override
  String get sessionsFieldDuration => 'Duration in minutes (optional)';

  @override
  String get sessionsDurationRange => 'Between 1 and 1440 minutes.';

  @override
  String get sessionsFieldLocation => 'Place (optional)';

  @override
  String get sessionsFieldNotes => 'Notes beforehand (markdown)';

  @override
  String get sessionsUntitled => 'Untitled';

  @override
  String get sessionsSummaryTitle => 'Session summary';

  @override
  String sessionsSummaryDmOnly(String gm) {
    return 'Only the $gm can edit the summary.';
  }

  @override
  String get sessionsSummaryRemoved => 'Summary removed.';

  @override
  String get sessionsSummarySaved => 'Summary saved.';

  @override
  String get sessionsSummaryField => 'Summary (markdown)';

  @override
  String get sessionsSummaryHelper => 'All the members can read it. Leave it empty to delete it.';

  @override
  String get sessionsSummaryPreviewEmpty => 'No content.';

  @override
  String get sessionsSettingsTitle => 'Calendar settings';

  @override
  String get sessionsSettingsZone => 'Time zone';

  @override
  String get sessionsUnitHours => 'hours';

  @override
  String get sessionsUnitMinutes => 'minutes';

  @override
  String get sessionsOffsetInvalid => 'Enter a number greater than 0.';

  @override
  String get sessionsOffsetMax => 'At most 30 days (720 hours).';

  @override
  String get sessionsOffsetDuplicate => 'That reminder already exists.';

  @override
  String sessionsOffsetLimit(int count) {
    return 'At most $count reminders.';
  }

  @override
  String get sessionsZoneInvalid =>
      'Unrecognized zone. Use an IANA identifier, e.g. Europe/Madrid.';

  @override
  String get sessionsZoneCustom => 'Other zone (optional)';

  @override
  String get sessionsZoneCustomHint => 'For example Asia/Tokyo';

  @override
  String get sessionsRemindersHint => 'They are sent before each scheduled session.';

  @override
  String get sessionsNoOffsets => 'No reminders.';

  @override
  String get sessionsOffsetBeforeLabel => 'Before';

  @override
  String get sessionsOffsetAdd => 'Add reminder';

  @override
  String get sessionErrorForbidden => 'You do not have permission to do that in this campaign.';

  @override
  String get sessionErrorNotFound =>
      'The character or the item no longer exists, or you do not have access.';

  @override
  String get sessionPickerEmpty => 'There are no active characters in the campaign.';

  @override
  String get sessionCancel => 'Cancel';

  @override
  String get sessionSave => 'Save';

  @override
  String get sessionRetry => 'Retry';

  @override
  String get sessionShopsError => 'The shops could not be loaded. Retry';

  @override
  String get sessionStashLootAdded => 'Loot added.';

  @override
  String get sessionStashAddTitle => 'Add loot';

  @override
  String get sessionStashCatalog => 'Catalog';

  @override
  String get sessionStashCustom => 'Custom';

  @override
  String get sessionStashQuantity => 'Quantity';

  @override
  String get sessionStashPickItem => 'Pick an item';

  @override
  String sessionStashAddItem(String name) {
    return 'Add $name';
  }

  @override
  String get sessionStashAddToLoot => 'Add to the loot';

  @override
  String get sessionComposerTitle => 'Secret message';

  @override
  String get sessionComposerIntro => 'Only the player of each chosen character will see it.';

  @override
  String get sessionComposerNoCharacters => 'There are no active characters.';

  @override
  String get sessionComposerMessage => 'Message';

  @override
  String get sessionComposerMarkdown => 'Markdown is supported';

  @override
  String get sessionComposerSend => 'Send';

  @override
  String sessionInboxTo(String name) {
    return 'To $name';
  }

  @override
  String get sessionInboxClose => 'Close';

  @override
  String sessionInboxFrom(String name) {
    return 'From $name';
  }

  @override
  String sessionInboxTitle(String gm) {
    return 'Messages from the $gm';
  }

  @override
  String sessionInboxRetry(String error) {
    return '$error Retry';
  }

  @override
  String sessionInboxEmpty(String gm) {
    return 'The $gm has not sent you any messages yet.';
  }

  @override
  String sessionInboxItem(String name, String from) {
    return 'To $name · $from';
  }

  @override
  String sessionStashMoneyAdded(String currency, String Currency) {
    return '$Currency added to the loot.';
  }

  @override
  String sessionStashMoneyWithdrawn(String currency, String Currency) {
    return '$Currency withdrawn from the loot.';
  }

  @override
  String sessionStashSplitTitle(String currency, String Currency) {
    return 'Split $currency';
  }

  @override
  String get sessionStashSplit => 'Split';

  @override
  String sessionStashMoneySplit(String currency, String Currency) {
    return '$Currency split.';
  }

  @override
  String get sessionStashPlayersCanTake => 'Players can now take items from the loot.';

  @override
  String sessionStashDmOnly(String gm) {
    return 'Only the $gm splits the loot.';
  }

  @override
  String get sessionStashTakeTitle => 'Take from the loot';

  @override
  String sessionStashTakeMessage(String name) {
    return 'Move \"$name\" to your inventory?';
  }

  @override
  String get sessionStashTake => 'Take';

  @override
  String get sessionStashTaken => 'Added to your inventory.';

  @override
  String get sessionStashGiveTitle => 'Give to…';

  @override
  String get sessionStashPick => 'Choose';

  @override
  String sessionStashGiveMessage(String name) {
    return 'How many units of \"$name\"?';
  }

  @override
  String get sessionStashGive => 'Give';

  @override
  String sessionStashGiven(String name) {
    return 'Given to $name.';
  }

  @override
  String get sessionStashUpdated => 'Loot updated.';

  @override
  String get sessionStashRemoveTitle => 'Remove from the loot';

  @override
  String sessionStashRemoveMessage(String name) {
    return 'Remove \"$name\" from the party loot?';
  }

  @override
  String get sessionStashRemove => 'Remove';

  @override
  String get sessionStashRemoved => 'Removed from the loot.';

  @override
  String get sessionStashTitle => 'Party loot';

  @override
  String sessionStashMoneyAdd(String currency, String Currency) {
    return 'Add $currency';
  }

  @override
  String get sessionStashPlayersTake => 'Players can take items';

  @override
  String get sessionStashEmpty => 'The loot is empty.';

  @override
  String sessionStashCharges(int current, int max) {
    return 'Charges $current/$max';
  }

  @override
  String get sessionStashEdit => 'Edit';

  @override
  String sessionStashMoneyTitle(String currency, String Currency) {
    return 'Party $currency';
  }

  @override
  String sessionStashGoldInvalid(String unit) {
    return 'Enter an amount in $unit';
  }

  @override
  String sessionStashGoldAmount(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String get sessionStashGoldNegative => 'Negative to withdraw';

  @override
  String get sessionStashQuantityInvalid => 'Enter a number from 1 up.';

  @override
  String get sessionStashNotes => 'Notes';

  @override
  String get sessionDmRollsHistory => 'Roll history';

  @override
  String get sessionDmRolls => 'Rolls';

  @override
  String get sessionDmRollsAll => 'See all';

  @override
  String get sessionDmSent => 'Sent to the table';

  @override
  String get sessionDmSentEmpty => 'What you send to the table shows up here.';

  @override
  String sessionDmSentLine(String title, String character) {
    return '$title → $character';
  }

  @override
  String sessionDmSentAt(String time) {
    return 'Sent $time';
  }

  @override
  String sessionDmSeenAt(String time) {
    return 'Seen $time';
  }

  @override
  String sessionDmReadAt(String time) {
    return 'Read $time';
  }

  @override
  String sessionDmCompletedAt(String time) {
    return 'Completed $time';
  }

  @override
  String sessionDmShopOpened(String name) {
    return '$name is open.';
  }

  @override
  String sessionDmShopClosed(String name) {
    return '$name is closed.';
  }

  @override
  String get sessionDmShops => 'Shops';

  @override
  String get sessionDmNoShops => 'There are no shops in this campaign yet.';

  @override
  String get sessionDmShopOpen => 'Open';

  @override
  String get sessionDmShopClosedState => 'Closed';

  @override
  String get sessionDmShopOpenTooltip => 'Open shop';

  @override
  String sessionDmRestApproved(String name) {
    return 'Rest approved for $name.';
  }

  @override
  String sessionDmRestRejected(String name) {
    return 'Rest rejected for $name.';
  }

  @override
  String get sessionDmReject => 'Reject';

  @override
  String get sessionDmApprove => 'Approve';

  @override
  String get sessionDmRequestApproved => 'Request approved.';

  @override
  String get sessionDmPending => 'Pending approval';

  @override
  String sessionDmChangeRequests(int count) {
    return 'See change requests ($count)';
  }

  @override
  String get sessionDmSeeLess => 'See less';

  @override
  String sessionDmSeeAll(int count) {
    return 'See all ($count)';
  }

  @override
  String get sessionDmReview => 'Review';

  @override
  String get sessionPlayerCombat => 'Combat';

  @override
  String get sessionPlayerDetail => 'Detail';

  @override
  String get sessionPlayerCharacter => 'Character';

  @override
  String get sessionPlayerNoCharacter => 'You have no character in this campaign';

  @override
  String sessionPlayerCreateHint(String gm) {
    return 'Create one and send it to the $gm to activate it.';
  }

  @override
  String sessionPlayerDraftsHint(String gm) {
    return 'Your drafts will appear here when the $gm activates them.';
  }

  @override
  String get sessionPlayerCreate => 'Create character';

  @override
  String get sessionPlayerDrafts => 'Drafts';

  @override
  String get sessionPlayerOpenShops => 'Open shops';

  @override
  String get sessionPlayerNoShops => 'There are no open shops.';

  @override
  String elementUsesTitle(String title) {
    return 'Uses of $title';
  }

  @override
  String get availableNowFilter => 'Available now';

  @override
  String get conditionedEntryUnavailable => 'Not available now';

  @override
  String get expandableEntryEmpty => 'No description.';

  @override
  String get campaignRoleOwner => 'Owner';

  @override
  String campaignRoleDm(String gm) {
    return '$gm';
  }

  @override
  String get campaignRolePlayer => 'Player';

  @override
  String get campaignConfirmCancel => 'Cancel';

  @override
  String get campaignCharactersPlaceholder => 'Pick a character to see their sheet.';

  @override
  String get addMemberTitle => 'Add member';

  @override
  String get addMemberSearchHint => 'Search by email or name';

  @override
  String get addMemberMinChars => 'Type at least 2 characters to search.';

  @override
  String get addMemberNoResults => 'No users found.';

  @override
  String addMemberAsRole(String role) {
    return 'They will be added as $role.';
  }

  @override
  String get addMemberCancel => 'Cancel';

  @override
  String get archiveErrorForbidden => 'Only the campaign owner or an administrator can export it.';

  @override
  String get archiveErrorTooLarge => 'The file is too large for this server.';

  @override
  String get archiveProgressPreparing => 'Preparing…';

  @override
  String get archiveExportTitle => 'Exporting the campaign';

  @override
  String archiveExported(String size) {
    return 'Campaign exported ($size).';
  }

  @override
  String get archiveReadingTitle => 'Reading the file';

  @override
  String get archiveImportingTitle => 'Importing the campaign';

  @override
  String archiveImported(String name) {
    return 'Campaign “$name” imported.';
  }

  @override
  String archivePreviewTitle(String name) {
    return 'Import “$name”';
  }

  @override
  String get archivePreviewIntro =>
      'A new campaign is created and you become its owner. Users do not travel: you assign each character to a member afterwards.';

  @override
  String get archivePreviewContent => 'Content';

  @override
  String archivePreviewUnassigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters will be left unassigned.',
      one: '1 character will be left unassigned.',
    );
    return '$_temp0';
  }

  @override
  String get archivePreviewPacks => 'Content packs';

  @override
  String get archivePreviewMissingPacks =>
      'This server does not have every content pack of the campaign. You can import it anyway: what depends on them will appear for you to replace.';

  @override
  String get archivePreviewCancel => 'Cancel';

  @override
  String get archivePreviewImportWithoutPacks => 'Import without those packs';

  @override
  String get archivePreviewImport => 'Import';

  @override
  String get archivePackInstalled => 'Installed';

  @override
  String get archivePackMissing => 'Missing on this server';

  @override
  String archivePackVersion(String version) {
    return 'This server has version $version';
  }

  @override
  String get archiveCountCharacters => 'Characters';

  @override
  String get archiveCountCharacterItems => 'Character items';

  @override
  String get archiveCountItemTemplates => 'Custom items';

  @override
  String get archiveCountShops => 'Shops';

  @override
  String get archiveCountStashItems => 'Stash items';

  @override
  String get archiveCountTransactions => 'Transactions';

  @override
  String get archiveCountLore => 'Lore entries';

  @override
  String get archiveCountMaps => 'Maps';

  @override
  String get archiveCountMapPins => 'Map pins';

  @override
  String get archiveCountSessions => 'Sessions';

  @override
  String get archiveCountMessages => 'Secret messages';

  @override
  String get archiveCountCampaignDocuments => 'Recommended documents';

  @override
  String get archiveCountFiles => 'Files';

  @override
  String get assignCharactersTitle => 'Assign characters';

  @override
  String assignCharactersNpc(String name) {
    return '$name stays as an NPC.';
  }

  @override
  String assignCharactersAssigned(String name) {
    return '$name assigned.';
  }

  @override
  String get assignCharactersOnlyPlayers => 'Only a player of the campaign can be assigned.';

  @override
  String get assignCharactersIntro =>
      'Choose which player runs each character. Whoever ran it on the other server appears only as a hint.';

  @override
  String get assignCharactersNoPlayers =>
      'There are no players in the campaign yet: invite them from Members and come back here.';

  @override
  String get assignCharactersInvite => 'Invite players';

  @override
  String get assignCharactersAllAssigned => 'Every character has a player.';

  @override
  String assignCharactersPrevious(String name) {
    return 'Previously played by $name';
  }

  @override
  String get assignCharactersPlayerLabel => 'Player';

  @override
  String get assignCharactersLeaveNpc => 'Leave as NPC';

  @override
  String get assignCharactersFinish => 'Go to the campaign';

  @override
  String unassignedBannerText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters unassigned',
      one: '1 character unassigned',
    );
    return '$_temp0';
  }

  @override
  String get unassignedBannerAction => 'Assign';

  @override
  String get transferOwnershipTitle => 'Transfer ownership';

  @override
  String get transferOwnershipNoMembers =>
      'Add another campaign member first so you can transfer ownership to them.';

  @override
  String get transferOwnershipClose => 'Close';

  @override
  String get transferOwnershipBadTarget => 'The target must be another member of the campaign.';

  @override
  String get transferOwnershipNewOwner => 'New owner';

  @override
  String get transferOwnershipMyRole => 'Your role after transferring';

  @override
  String get transferOwnershipCancel => 'Cancel';

  @override
  String get transferOwnershipSubmit => 'Transfer';

  @override
  String membersInvitationSent(String name, String role) {
    return 'Invitation sent to $name as $role.';
  }

  @override
  String get membersAlreadyMember => 'That person is already a member or has a pending invitation.';

  @override
  String membersInvitationCancelled(String name) {
    return 'Invitation to $name cancelled.';
  }

  @override
  String get membersRoleUpdated => 'Role updated.';

  @override
  String membersRemoved(String name) {
    return '$name is no longer a member of the campaign.';
  }

  @override
  String get membersCannotRemoveOwner => 'The campaign owner cannot be removed.';

  @override
  String get membersInvite => 'Invite';

  @override
  String get membersPendingInvitations => 'Pending invitations';

  @override
  String membersInvitedBy(String role, String name) {
    return '$role · invited by $name';
  }

  @override
  String get membersCancelInvitation => 'Cancel invitation';

  @override
  String membersYou(String name) {
    return '$name (you)';
  }

  @override
  String get membersChangeRole => 'Change role';

  @override
  String get membersRemove => 'Remove';

  @override
  String membersRoleOf(String name) {
    return '$name’s role';
  }

  @override
  String campaignFormSystem(String name) {
    return 'Game system: $name';
  }

  @override
  String get campaignFormSystemLabel => 'Game system';

  @override
  String get campaignFormName => 'Name';

  @override
  String get campaignFormNameRequired => 'Enter a name';

  @override
  String get campaignFormDescription => 'Description';

  @override
  String get campaignFormCancel => 'Cancel';

  @override
  String get campaignInvalidData => 'Invalid data. Check the name and description.';

  @override
  String get campaignsNew => 'New campaign';

  @override
  String get campaignsCreate => 'Create';

  @override
  String get campaignsCreated => 'Campaign created.';

  @override
  String get campaignsRetry => 'Retry';

  @override
  String get campaignsEmptyTitle => 'You have no campaigns yet';

  @override
  String campaignsEmptyMessage(String gm) {
    return 'Create one to run it or import one you already have. If your $gm invites you, you will see it here.';
  }

  @override
  String get campaignsImport => 'Import campaign';

  @override
  String get campaignsYours => 'Your campaigns';

  @override
  String campaignCardToApprove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to approve',
      one: '1 to approve',
    );
    return '$_temp0';
  }

  @override
  String campaignCardToDo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to do',
      one: '1 to do',
    );
    return '$_temp0';
  }

  @override
  String get campaignCardDm => 'You run it';

  @override
  String campaignCardDmPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
    );
    return 'You run it · $_temp0';
  }

  @override
  String get campaignCardPlayer => 'Player';

  @override
  String get campaignCardPlayerNoCharacter => 'Player · no character';

  @override
  String campaignInvitationJoined(String name) {
    return 'You joined $name.';
  }

  @override
  String get campaignInvitationGone => 'The invitation no longer exists.';

  @override
  String get campaignInvitationAlreadyMember => 'You are already a member of this campaign.';

  @override
  String get campaignInvitationDeclined => 'Invitation declined.';

  @override
  String campaignInvitationTitle(String name) {
    return 'Invitation to $name';
  }

  @override
  String campaignInvitationBody(String name, String role) {
    return '$name invites you as $role.';
  }

  @override
  String get campaignInvitationDecline => 'Decline';

  @override
  String get campaignInvitationAccept => 'Accept';

  @override
  String campaignGeneralMeta(String owner, String role) {
    return 'Owner: $owner · Your role: $role';
  }

  @override
  String campaignGeneralSystem(String name) {
    return 'Game system: $name';
  }

  @override
  String get campaignGeneralSections => 'Sections';

  @override
  String get campaignSectionCharacters => 'Characters';

  @override
  String get campaignSectionLore => 'Lore';

  @override
  String get campaignSectionMaps => 'Maps';

  @override
  String get campaignSectionSessions => 'Sessions';

  @override
  String get campaignSectionJournal => 'Journal';

  @override
  String get campaignSectionMembers => 'Members';

  @override
  String get campaignSectionShops => 'Shops';

  @override
  String get campaignSectionLibrary => 'Library';

  @override
  String get campaignSectionItems => 'Items';

  @override
  String get campaignSectionSettings => 'Settings';

  @override
  String get campaignSectionLorePlaceholder => 'Pick an entry to read it.';

  @override
  String get campaignSectionMapsPlaceholder => 'Pick a map to view it.';

  @override
  String get campaignSectionRetry => 'Retry';

  @override
  String get campaignSettingsEditTitle => 'Edit campaign';

  @override
  String get campaignSettingsSave => 'Save';

  @override
  String get campaignSettingsUpdated => 'Campaign updated.';

  @override
  String get campaignSettingsCalendarSaved => 'Calendar settings saved.';

  @override
  String get campaignSettingsCalendarInvalid => 'Invalid time zone or reminders.';

  @override
  String campaignSettingsOwnershipTransferred(String name) {
    return 'Ownership transferred to $name.';
  }

  @override
  String get campaignSettingsLeaveTitle => 'Leave the campaign';

  @override
  String campaignSettingsLeaveMessage(String name) {
    return 'Are you sure you want to leave \"$name\"? You will lose access to it.';
  }

  @override
  String get campaignSettingsLeaveConfirm => 'Leave';

  @override
  String get campaignSettingsLeft => 'You left the campaign.';

  @override
  String get campaignSettingsOwnerMustTransfer =>
      'The owner must transfer ownership before leaving.';

  @override
  String get campaignSettingsDeleteTitle => 'Delete campaign';

  @override
  String campaignSettingsDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? All its data will be erased and this cannot be undone.';
  }

  @override
  String get campaignSettingsDeleteConfirm => 'Delete';

  @override
  String get campaignSettingsDeleted => 'Campaign deleted.';

  @override
  String campaignSettingsMeta(String owner, String role) {
    return 'Owner: $owner · Your role: $role';
  }

  @override
  String get campaignSettingsNoDescription => 'This campaign has no description.';

  @override
  String campaignSettingsTimeZone(String zone) {
    return 'Time zone: $zone';
  }

  @override
  String get campaignSettingsNoReminders => 'No email reminders.';

  @override
  String campaignSettingsReminders(String list) {
    return 'Reminders: $list.';
  }

  @override
  String get campaignSettingsCalendarTooltip => 'Calendar settings';

  @override
  String get campaignSettingsDocuments => 'Recommended documents';

  @override
  String get campaignSettingsEdit => 'Edit';

  @override
  String get campaignSettingsExport => 'Export campaign';

  @override
  String get campaignSettingsTransfer => 'Transfer ownership';

  @override
  String get campaignSettingsDelete => 'Delete campaign';

  @override
  String get campaignSettingsLeave => 'Leave the campaign';

  @override
  String campaignShellRemoved(String campaign) {
    return 'You are no longer part of $campaign';
  }

  @override
  String get campaignShellView => 'View';

  @override
  String campaignShellDmMessage(String gm) {
    return 'Message from the $gm';
  }

  @override
  String campaignShellActivateAccepted(String character, String suffix, String gm) {
    return 'The $gm accepted your character $character$suffix';
  }

  @override
  String campaignShellActivateRejected(String character, String suffix, String gm) {
    return 'The $gm rejected your character $character$suffix';
  }

  @override
  String campaignShellRequestAccepted(String type, String character, String suffix, String gm) {
    return 'The $gm accepted your request ($type) for $character$suffix';
  }

  @override
  String campaignShellRequestRejected(String type, String character, String suffix, String gm) {
    return 'The $gm rejected your request ($type) for $character$suffix';
  }

  @override
  String get campaignShellMenuChangeRequests => 'Change requests';

  @override
  String get campaignShellMenuTransactions => 'Transactions';

  @override
  String get campaignShellMenuSettings => 'Campaign settings';

  @override
  String get campaignShellMenuDocuments => 'Recommended documents';

  @override
  String get campaignShellDefaultName => 'Campaign';

  @override
  String get campaignShellHomeTooltip => 'Campaigns';

  @override
  String get campaignShellMoreOptions => 'More options';

  @override
  String get campaignShellRetry => 'Retry';

  @override
  String campaignShellRoleDm(String gm) {
    return '$gm table';
  }

  @override
  String get campaignShellRolePlayer => 'Player';

  @override
  String get campaignShellMessages => 'Messages';

  @override
  String get campaignShellToApprove => 'To approve';

  @override
  String campaignShellNavDm(String gm) {
    return '$gm table';
  }

  @override
  String get campaignShellNavPlayer => 'My session';

  @override
  String get campaignShellNavCharacters => 'Characters';

  @override
  String get campaignShellNavGeneral => 'Campaign';

  @override
  String get sheetEditorTitle => 'Edit sheet';

  @override
  String get sheetEditorRetry => 'Retry';

  @override
  String get notesTabNotes => 'Notes';

  @override
  String get notesTabNoNotes => 'No notes.';

  @override
  String get notesTabBackstory => 'Character backstory';

  @override
  String get notesTabNoBackstory => 'No backstory.';

  @override
  String get changeOwnerCurrent => 'Current';

  @override
  String changeOwnerTitle(String name) {
    return '$name’s player';
  }

  @override
  String get changeOwnerNoPlayers => 'There are no players in the campaign.';

  @override
  String get changeOwnerNpc => 'Turn into NPC';

  @override
  String get changeOwnerCancel => 'Cancel';

  @override
  String measuresError(String label, int min, int max, String unit) {
    return '$label must be a whole number between $min and $max $unit';
  }

  @override
  String get measuresHeightLabel => 'The height';

  @override
  String get measuresWeightLabel => 'The weight';

  @override
  String get heightWeightTitle => 'Height and weight';

  @override
  String get newCharacterTitle => 'New character';

  @override
  String get newCharacterName => 'Name';

  @override
  String get newCharacterNameRequired => 'Enter a name';

  @override
  String get newCharacterFor => 'For';

  @override
  String get newCharacterNpc => 'NPC (no player)';

  @override
  String get newCharacterCancel => 'Cancel';

  @override
  String get newCharacterCreate => 'Create';

  @override
  String get characterAvatarPick => 'Choose from gallery';

  @override
  String get characterAvatarRemove => 'Remove portrait';

  @override
  String get characterAvatarUpdated => 'Portrait updated.';

  @override
  String get characterAvatarRemoved => 'Portrait removed.';

  @override
  String get characterAvatarChange => 'Change portrait';

  @override
  String get characterDetailInventory => 'Inventory';

  @override
  String get characterDetailNotes => 'Notes';

  @override
  String get characterDetailSession => 'Session';

  @override
  String get charactersTabNew => 'New character';

  @override
  String get charactersTabRetry => 'Retry';

  @override
  String get charactersTabCreated => 'Character created.';

  @override
  String get charactersTabEmptyTitle => 'There are no characters in this campaign yet';

  @override
  String get charactersTabEmptyMessage =>
      'Create yours with \"New character\": the wizard guides you step by step.';

  @override
  String get charactersTabMore => 'More options';

  @override
  String get charactersTabQuick => 'Quick create (NPC)';

  @override
  String get charactersTabMine => 'Your characters';

  @override
  String get charactersTabParty => 'The party';

  @override
  String get charactersTabNpcs => 'NPCs';

  @override
  String get characterCardNpc => 'NPC';

  @override
  String get characterCardNoPlayer => 'No player';

  @override
  String characterCardPlayer(String name) {
    return 'Player: $name';
  }

  @override
  String get characterCardUnknown => 'Unknown';

  @override
  String get characterPageTitle => 'Character';

  @override
  String get characterPageRetry => 'Retry';

  @override
  String get characterPageDeleteTitle => 'Delete character';

  @override
  String characterPageDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This cannot be undone.';
  }

  @override
  String get characterPageDeleteConfirm => 'Delete';

  @override
  String get characterPageDeleted => 'Character deleted.';

  @override
  String characterPageOwnerNpc(String name) {
    return '$name is now an NPC.';
  }

  @override
  String characterPageOwnerChanged(String name, String owner) {
    return '$name now belongs to $owner.';
  }

  @override
  String characterPageSubmitted(String gm) {
    return 'Sent to the $gm for approval';
  }

  @override
  String get characterPageActivated => 'Character activated.';

  @override
  String get characterPageTabCombat => 'Combat';

  @override
  String get characterPageTabDetail => 'Detail';

  @override
  String get characterPageMenuOwner => 'Change player';

  @override
  String get characterPageMenuDelete => 'Delete';

  @override
  String get characterHeaderNpc => 'NPC';

  @override
  String get characterHeaderPlayer => 'Player';

  @override
  String characterHeaderPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests',
      one: '1 pending request',
    );
    return '$_temp0';
  }

  @override
  String get characterHeaderEdit => 'Edit sheet';

  @override
  String characterHeaderSubmit(String gm) {
    return 'Send to $gm';
  }

  @override
  String get characterHeaderActivate => 'Activate';

  @override
  String get characterDiceTooltip => 'Dice';

  @override
  String get desktopLocationApp => 'OpenTRPG';

  @override
  String get desktopLocationCampaigns => 'Campaigns';

  @override
  String get desktopLocationCompendium => 'Codex';

  @override
  String get desktopLocationDice => 'Dice';

  @override
  String get desktopLocationDocument => 'Document';

  @override
  String get desktopLocationLibrary => 'Library';

  @override
  String get desktopLocationProfile => 'Profile';

  @override
  String get desktopLocationCustomization => 'Customization';

  @override
  String get desktopLocationAttributions => 'Attributions';

  @override
  String get desktopLocationPacks => 'Packs';

  @override
  String get desktopLocationUsers => 'Users';

  @override
  String get desktopLocationCharacter => 'Character';

  @override
  String get desktopLocationCampaign => 'Campaign';

  @override
  String get desktopLocationCombatAndMap => 'Combat and map';

  @override
  String desktopLocationDmTable(String gm) {
    return '$gm table';
  }

  @override
  String get desktopLocationMySession => 'My session';

  @override
  String get desktopLocationCombat => 'Combat';

  @override
  String get desktopLocationToApprove => 'To approve';

  @override
  String get desktopLocationChangeRequests => 'Change requests';

  @override
  String get desktopLocationNewCharacter => 'New character';

  @override
  String get desktopLocationCharacters => 'Characters';

  @override
  String get desktopLocationMap => 'Map';

  @override
  String get desktopLocationNewEntry => 'New entry';

  @override
  String get desktopLocationEntry => 'Entry';

  @override
  String get desktopLocationNewSession => 'New session';

  @override
  String get desktopLocationJournal => 'Journal';

  @override
  String get desktopLocationSession => 'Session';

  @override
  String get desktopLocationShop => 'Shop';

  @override
  String get desktopLocationTransactions => 'Transactions';

  @override
  String get desktopLocationAssignCharacters => 'Assign characters';

  @override
  String get desktopTabNew => 'New tab (Ctrl+T)';

  @override
  String get desktopTabDuplicate => 'Duplicate';

  @override
  String get desktopTabCloseOthers => 'Close the others';

  @override
  String get desktopTabClose => 'Close';

  @override
  String get desktopTabCloseTooltip => 'Close (Ctrl+W)';

  @override
  String get desktopSidebarCampaigns => 'Campaigns';

  @override
  String desktopSidebarDmTable(String gm) {
    return '$gm table';
  }

  @override
  String get desktopSidebarMySession => 'My session';

  @override
  String get desktopSidebarGroupGame => 'Game';

  @override
  String get desktopSidebarGroupWorld => 'World';

  @override
  String get desktopSidebarGroupTrade => 'Trade';

  @override
  String get desktopSidebarGroupReference => 'Reference';

  @override
  String get desktopSidebarGroupCampaign => 'Campaign';

  @override
  String get desktopSidebarCombatAndMap => 'Combat and map';

  @override
  String get desktopSidebarCompendium => 'Codex';

  @override
  String get desktopSidebarDice => 'Dice';

  @override
  String get desktopSidebarLibrary => 'Library';

  @override
  String get desktopSidebarProfile => 'Profile';

  @override
  String get desktopSidebarFold => 'Fold the sidebar';

  @override
  String get desktopSidebarFoldTooltip => 'Fold the sidebar (Ctrl+B)';

  @override
  String get desktopSidebarUnfoldTooltip => 'Unfold the sidebar (Ctrl+B)';

  @override
  String get desktopPickerChoose => 'Pick a campaign';

  @override
  String get desktopPickerAll => 'All campaigns';

  @override
  String get desktopPickerChange => 'Change campaign';

  @override
  String get desktopItemOpenHere => 'Open here';

  @override
  String get desktopItemOpenNewTab => 'Open in a new tab';

  @override
  String get diceErrorEmpty => 'Type a dice expression, for example 2d6+3.';

  @override
  String get diceErrorIncomplete =>
      'The expression is incomplete: a value is missing next to a sign.';

  @override
  String get diceErrorTooManyParts => 'The expression has too many parts (maximum 20).';

  @override
  String diceErrorNumberTooBig(String term) {
    return 'The number \"$term\" is too large.';
  }

  @override
  String diceErrorInvalidPart(String term) {
    return '\"$term\" is not a valid part. Use NdM, numbers, kh, kl, r, adv or dis.';
  }

  @override
  String get diceErrorCount => 'You can roll between 1 and 100 dice per part.';

  @override
  String get diceErrorSides => 'Dice must have between 2 and 1000 sides.';

  @override
  String diceErrorUnknownModifier(String term, String rest) {
    return '\"$term\" has an unknown modifier: \"$rest\".';
  }

  @override
  String diceErrorNoNumber(String name) {
    return '\"$name\" does not take a number.';
  }

  @override
  String get diceErrorAdvantageRepeated =>
      'You cannot combine advantage and disadvantage several times.';

  @override
  String diceErrorNeedsNumber(String name) {
    return 'The modifier \"$name\" needs a number, for example ${name}2.';
  }

  @override
  String get diceErrorKeepHighestTwice => '\"kh\" appears twice.';

  @override
  String get diceErrorKeepLowestTwice => '\"kl\" appears twice.';

  @override
  String get diceErrorRerollTwice => '\"r\" appears twice.';

  @override
  String get diceErrorKeepBoth => 'You cannot combine \"kh\" and \"kl\" in the same part.';

  @override
  String diceErrorKeepRange(int count, String term) {
    return 'You can only keep between 1 and $count dice in \"$term\".';
  }

  @override
  String diceErrorRerollRange(int reroll, int max, String term) {
    return '\"r$reroll\" must be between 1 and $max in \"$term\".';
  }

  @override
  String get diceTitle => 'Dice';

  @override
  String rollInputTooltip(String expression) {
    return 'Roll $expression';
  }

  @override
  String diceSettingsPackLoaded(String name) {
    return 'Dice \"$name\" loaded.';
  }

  @override
  String get diceSettingsPackReadFailed => 'Could not read the dice pack.';

  @override
  String get diceSettings3dTitle => 'Dice in 3D';

  @override
  String get diceSettings3dSubtitle => 'When you roll, the dice fall and show the result';

  @override
  String get diceSettingsPackLoad => 'Load dice pack';

  @override
  String diceSettingsPackActive(String name) {
    return 'Dice: $name';
  }

  @override
  String get diceSettingsPackHint => 'A .json file with models and texture';

  @override
  String get diceSettingsPackChange => 'Tap to change it';

  @override
  String get diceSettingsPackRemove => 'Back to the app dice';

  @override
  String get dicePackNotJson => 'The file is not a dice pack (JSON).';

  @override
  String get dicePackMissingParts => 'The pack is missing the dice or the texture.';

  @override
  String get dicePackNoDice => 'The pack has no dice.';

  @override
  String get dicePackBadTexture => 'The texture of the pack could not be read.';

  @override
  String get dicePackDefaultName => 'Dice pack';

  @override
  String dicePackDieIncomplete(int sides) {
    return 'The d$sides of the pack is incomplete.';
  }

  @override
  String dicePackDieBadTriangles(int sides) {
    return 'The d$sides of the pack has triangles out of range.';
  }

  @override
  String dicePackDieMissingFace(int sides, int value) {
    return 'The d$sides of the pack is missing face $value.';
  }

  @override
  String get diceExpressionLabel => 'Expression';

  @override
  String get diceClear => 'Clear';

  @override
  String get diceModeNormal => 'Normal';

  @override
  String get diceModeAdvantage => 'Advantage';

  @override
  String get diceModeDisadvantage => 'Disadvantage';

  @override
  String get diceRoll => 'Roll';

  @override
  String get diceFavoriteSave => 'Save as favorite';

  @override
  String get diceFavoriteInvalid => 'Enter a valid expression to save it.';

  @override
  String get diceFavorites => 'Favorites';

  @override
  String get diceFavoriteRemove => 'Remove from favorites';

  @override
  String get diceHistory => 'History';

  @override
  String get diceHistoryClear => 'Clear history';

  @override
  String get diceHistoryEmpty => 'You have not rolled any dice yet.';

  @override
  String get itemsCancel => 'Cancel';

  @override
  String get itemsSave => 'Save';

  @override
  String get itemsRetry => 'Retry';

  @override
  String get itemsEdit => 'Edit';

  @override
  String get itemsDelete => 'Delete';

  @override
  String get itemsRemove => 'Remove';

  @override
  String get itemsQuantity => 'Quantity';

  @override
  String get itemsUpdated => 'Item updated.';

  @override
  String itemsSentToDm(String gm) {
    return 'Sent to the $gm for approval';
  }

  @override
  String get itemsPriceInvalid => 'Invalid price';

  @override
  String itemsPriceLabel(String unit) {
    return 'Price ($unit)';
  }

  @override
  String get itemsStock => 'Stock';

  @override
  String get itemsStockHelper => 'Empty = unlimited';

  @override
  String get itemsStockInvalid => 'Invalid stock';

  @override
  String get quantityDialogLess => 'Less';

  @override
  String get quantityDialogMore => 'More';

  @override
  String get itemSourceAll => 'All';

  @override
  String get itemSourceHomebrew => 'Campaign';

  @override
  String get transactionTypePurchase => 'Purchase';

  @override
  String get transactionTypeSale => 'Sale';

  @override
  String get transactionTypeStashAdd => 'Loot added';

  @override
  String get transactionTypeStashRemove => 'Loot removed';

  @override
  String get transactionTypeStashTake => 'Taken from the loot';

  @override
  String get transactionTypeStashReturn => 'Returned to the loot';

  @override
  String transactionTypeStashMoneyAdd(String currency, String Currency) {
    return 'Party $currency';
  }

  @override
  String transactionTypeStashMoneySplit(String currency, String Currency) {
    return '$Currency split';
  }

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get transactionsEmpty => 'No transactions yet';

  @override
  String transactionBy(String name) {
    return 'by $name';
  }

  @override
  String get shopsNew => 'New shop';

  @override
  String get shopsCreated => 'Shop created.';

  @override
  String shopsOpenNotice(String name) {
    return '$name is open.';
  }

  @override
  String shopsClosedNotice(String name) {
    return '$name is closed.';
  }

  @override
  String get shopsEmptyDm => 'There are no shops in this campaign yet';

  @override
  String get shopsEmptyPlayer => 'There are no open shops';

  @override
  String shopsBuyback(int percent) {
    return 'Buyback $percent %';
  }

  @override
  String get shopsOpen => 'Open';

  @override
  String get shopsClosed => 'Closed';

  @override
  String get addItemTitle => 'Add item';

  @override
  String get addItemTabQuick => 'Quick';

  @override
  String get addItemTabAdvanced => 'Advanced';

  @override
  String get addItemDone => 'Item added to the inventory.';

  @override
  String get addItemChoose => 'Choose an item';

  @override
  String addItemAddNamed(String name) {
    return 'Add $name';
  }

  @override
  String get addItemSubmit => 'Add';

  @override
  String get effectiveItemOverrideTooltip => 'Changed from the template';

  @override
  String get effectiveItemCharges => 'Charges';

  @override
  String get effectiveItemNotes => 'Notes';

  @override
  String get effectiveItemCustomNote => 'Custom item, without a template.';

  @override
  String get effectiveItemOverriddenNote =>
      'Fields marked with the icon have been changed from the template.';

  @override
  String get effectiveItemEffects => 'Effects';

  @override
  String get effectiveItemDescription => 'Description';

  @override
  String get homebrewDeleteTitle => 'Delete item';

  @override
  String homebrewDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This cannot be undone.';
  }

  @override
  String get homebrewDeleted => 'Item deleted.';

  @override
  String get homebrewInUse => 'It is in use: an item of a character or a shop uses it.';

  @override
  String get homebrewNew => 'New item';

  @override
  String get homebrewPacks => 'Content packs';

  @override
  String get homebrewCreated => 'Item created.';

  @override
  String get homebrewMissing => 'The item no longer exists or is not from this campaign.';

  @override
  String get homebrewEditTitle => 'Edit item';

  @override
  String get composerFromScratch => 'From scratch';

  @override
  String get composerFillHint => 'Fill in every field or choose a template.';

  @override
  String get composerOverridesHint => 'The fields you change are saved as modifications.';

  @override
  String get composerClearTemplate => 'Remove template';

  @override
  String get composerTemplate => 'Template';

  @override
  String get composerQuantityInvalid => 'Enter a valid quantity';

  @override
  String get composerFooter =>
      'The data above starts from the chosen template; if you choose none, a custom item is created.';

  @override
  String get itemSearchHint => 'Search item';

  @override
  String get itemSearchNoResults => 'No items match.';

  @override
  String get itemFilterCategory => 'Category';

  @override
  String get itemFilterType => 'Type';

  @override
  String get itemFilterSort => 'Sort';

  @override
  String get itemFilterName => 'Name';

  @override
  String get itemFilterPrice => 'Price';

  @override
  String itemFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get itemFilterClear => 'Clear filters';

  @override
  String get itemPickerTitle => 'Choose template';

  @override
  String get inventoryAdd => 'Add item';

  @override
  String get inventoryMoneyEdit => 'Edit money';

  @override
  String get inventoryMoneyUpdated => 'Money updated.';

  @override
  String inventoryWeight(String weight, String capacity) {
    return 'Weight $weight / $capacity';
  }

  @override
  String inventoryWeightOnly(String weight) {
    return 'Weight $weight';
  }

  @override
  String get inventoryEmptyTitle => 'The backpack is empty';

  @override
  String inventoryEmptyMessage(String gm) {
    return 'What you buy in the campaign shops or the $gm gives you appears here. You can also add an item yourself.';
  }

  @override
  String get inventoryGroupEquipped => 'Equipped';

  @override
  String get inventoryGroupBackpack => 'Backpack';

  @override
  String get inventoryGroupConsumables => 'Consumables';

  @override
  String get inventoryUnequipped => 'Item unequipped.';

  @override
  String get inventoryEquippedDone => 'Item equipped.';

  @override
  String get inventoryCannotEquip => 'This item cannot be equipped.';

  @override
  String inventoryUsed(String name) {
    return 'You used $name.';
  }

  @override
  String get inventoryCannotUse => 'This item cannot be used.';

  @override
  String get inventoryNotesSaved => 'Notes saved.';

  @override
  String get inventoryGiveBackTitle => 'Return to the party';

  @override
  String inventoryGiveBackMessage(String name) {
    return 'Return \"$name\" to the party loot?';
  }

  @override
  String get inventoryGiveBackConfirm => 'Return';

  @override
  String get inventoryGivenBack => 'Returned to the party loot.';

  @override
  String get inventoryRemoved => 'Item removed from the inventory.';

  @override
  String get inventoryChipEquipped => 'Equipped';

  @override
  String inventoryChipCharges(int current, int max) {
    return 'Charges $current/$max';
  }

  @override
  String get inventoryBadgeOverridden => 'With changes from the template';

  @override
  String get inventoryBadgeCustom => 'Custom item';

  @override
  String get inventoryMenuUnequip => 'Unequip';

  @override
  String get inventoryMenuEquip => 'Equip';

  @override
  String get inventoryMenuUse => 'Use';

  @override
  String get inventoryMenuNotes => 'Notes';

  @override
  String get inventoryMenuDetail => 'View details';

  @override
  String get inventoryMenuSell => 'Sell';

  @override
  String inventoryMoneyCurrent(String amount) {
    return 'Current money: $amount';
  }

  @override
  String inventoryMoneyAmountInvalid(String unit) {
    return 'Enter an amount in $unit';
  }

  @override
  String inventoryMoneyAmountLabel(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String get inventoryMoneyAmountHelper => 'Negative to subtract';

  @override
  String get inventoryMoneyReason => 'Reason';

  @override
  String get inventoryMoneyReasonRequired => 'Enter the reason';

  @override
  String get inventoryNotesTitle => 'Item notes';

  @override
  String get inventoryRemoveTitle => 'Remove item';

  @override
  String inventoryRemoveMessage(String name) {
    return 'Remove \"$name\" from the inventory?';
  }

  @override
  String get sellCannotSell => 'This item cannot be sold.';

  @override
  String get sellDone => 'Sale completed.';

  @override
  String sellDoneWithTotal(String price) {
    return 'Sale completed: you receive $price.';
  }

  @override
  String get sellNoShops => 'There are no open shops in this campaign.';

  @override
  String sellTitle(String name) {
    return 'Sell $name';
  }

  @override
  String get sellConfirm => 'Sell';

  @override
  String get sellShop => 'Shop';

  @override
  String get sellNoPayout => 'The amount cannot be calculated: the shop will set it.';

  @override
  String sellPayout(String payout, int percent, String total) {
    return 'You will receive $payout ($percent % of $total)';
  }

  @override
  String get shopFormNameRequired => 'Enter a name';

  @override
  String get shopFormName => 'Name';

  @override
  String get shopFormDescription => 'Description (optional)';

  @override
  String get shopFormBuyback => 'Buyback (%)';

  @override
  String get shopFormBuybackHelper => 'Percentage it pays when buying items from players';

  @override
  String get shopFormBuybackRange => 'Between 0 and 100';

  @override
  String shopItemEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String buyTitle(String name) {
    return 'Buy $name';
  }

  @override
  String buyBy(String name) {
    return '$name is buying';
  }

  @override
  String buyTotal(String price) {
    return 'Total: $price';
  }

  @override
  String buyMoney(String amount) {
    return 'Available money: $amount';
  }

  @override
  String buyLeftAfter(String amount) {
    return 'Left after: $amount';
  }

  @override
  String get buyInsufficient => 'You do not have enough money.';

  @override
  String get buyConfirm => 'Buy';

  @override
  String get shopMissing => 'The shop is not available.';

  @override
  String get shopClosedNotice => 'The shop is closed';

  @override
  String get shopNoCharacters => 'You have no characters in this campaign to buy with.';

  @override
  String get buyErrorFunds => 'You do not have enough money or there is not enough stock.';

  @override
  String get buyErrorNotYours => 'That character is not yours.';

  @override
  String buyDone(String item, int quantity, String price) {
    return 'Purchase completed: $item ×$quantity for $price.';
  }

  @override
  String get shopOpened => 'Shop opened.';

  @override
  String get shopClosedDone => 'Shop closed.';

  @override
  String get shopEditTitle => 'Edit shop';

  @override
  String get shopUpdated => 'Shop updated.';

  @override
  String get shopDeleteTitle => 'Delete shop';

  @override
  String shopDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This cannot be undone.';
  }

  @override
  String get shopDeleteConfirm => 'Delete';

  @override
  String get shopDeleted => 'Shop deleted.';

  @override
  String get shopItemRemoveTitle => 'Remove item';

  @override
  String shopItemRemoveMessage(String name) {
    return 'Remove \"$name\" from the shop?';
  }

  @override
  String get shopItemRemoved => 'Item removed from the shop.';

  @override
  String get shopDefaultTitle => 'Shop';

  @override
  String get shopAddFromCatalog => 'Add from catalog';

  @override
  String get shopAddItem => 'Add item';

  @override
  String get shopOpenSwitch => 'Shop open';

  @override
  String get shopEmptyTitle => 'This shop has no items';

  @override
  String get shopEmptyDm => 'Add items from the catalog or create one with \"Add item\".';

  @override
  String shopEmptyPlayer(String gm) {
    return 'When the $gm puts items up for sale, you will see them here.';
  }

  @override
  String get shopMoneyYouHave => 'You have';

  @override
  String get shopBuyerWith => 'You buy with';

  @override
  String get shopItemMissing => 'You are missing';

  @override
  String get shopSoldOut => 'Sold out';

  @override
  String shopStockCount(int count) {
    return 'Stock $count';
  }

  @override
  String get shopStockUnlimited => 'Stock ∞';

  @override
  String get shopYourCharacter => 'Your character';

  @override
  String shopBuyWhy(String who, String have, String price, String short) {
    return '$who has $have and this costs $price: short by $short.';
  }

  @override
  String get shopAddTitle => 'Add to shop';

  @override
  String get shopItemAdded => 'Item added to the shop.';

  @override
  String get shopCatalogFilterAll => 'All';

  @override
  String shopCatalogPresetSelected(String preset, int count) {
    return '$preset: $count items selected.';
  }

  @override
  String shopCatalogAddedMany(int count) {
    return '$count items added to the shop.';
  }

  @override
  String get shopCatalogPresets => 'Preset shops';

  @override
  String get shopCatalogClearSelection => 'Clear selection';

  @override
  String get shopCatalogSubmitNone => 'Choose items';

  @override
  String get shopCatalogSubmitOne => 'Add 1 item';

  @override
  String shopCatalogSubmitMany(int count) {
    return 'Add $count items';
  }

  @override
  String shopCatalogNoPrice(String unit) {
    return 'No list price (0 $unit)';
  }

  @override
  String projectorWindowTitle(String app) {
    return '$app · Table';
  }

  @override
  String get projectorHint => 'Move this window to the TV and press F11 to view it in full screen.';

  @override
  String optionalRuleParameter(String parameter) {
    return '$parameter';
  }

  @override
  String get optionalRuleDecrease => 'Decrease';

  @override
  String get optionalRuleIncrease => 'Increase';

  @override
  String get rechargeShortRest => 'Short rest';

  @override
  String get rechargeLongRest => 'Long rest';

  @override
  String get rechargeDawn => 'Dawn';

  @override
  String get rechargeDay => 'Each day';

  @override
  String get rechargeScene => 'Each scene';

  @override
  String get rechargeSession => 'Each session';

  @override
  String get rechargeTurnStart => 'Start of turn';

  @override
  String get rechargeRoundStart => 'Start of round';

  @override
  String get rechargeInitiative => 'On rolling initiative';

  @override
  String get rechargeNever => 'Manual';

  @override
  String get rechargeCustom => 'Special';

  @override
  String get sessionsStart => 'Start session';

  @override
  String get sessionsStarted => 'Session started.';

  @override
  String get originalTextShow => 'Show original';

  @override
  String get originalTextHide => 'Hide original';

  @override
  String get alertsSecretBody => 'Secret message from the DM';

  @override
  String get alertsOpenAction => 'Open';

  @override
  String get alertsChannelAlerts => 'Session alerts';

  @override
  String get alertsChannelStill => 'Session alerts without vibration';

  @override
  String get alertsChannelQuiet => 'Quiet session alerts';

  @override
  String get backgroundConnectionChannel => 'Session connection';

  @override
  String backgroundConnectionText(String campaign) {
    return 'Connected to $campaign';
  }

  @override
  String get backgroundConnectionDisconnect => 'Disconnect';

  @override
  String get todoTitle => 'To do';

  @override
  String get todoFold => 'Fold';

  @override
  String todoUnfold(int count) {
    return 'Show $count';
  }

  @override
  String get todoOpen => 'Open';

  @override
  String todoStep(int step, int steps) {
    return 'step $step of $steps';
  }

  @override
  String get todoMessage => 'Secret message';

  @override
  String get todoMessageUnread => 'unread';

  @override
  String get listFilterAll => 'All';

  @override
  String listFilterChip(String label, int count) {
    return '$label $count';
  }

  @override
  String listSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Search $_temp0';
  }

  @override
  String inventorySearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Search $_temp0';
  }

  @override
  String get inventoryNoMatch => 'No item matches the search.';

  @override
  String get sessionInboxUnread => 'Unread';

  @override
  String sessionInboxUnreadHeader(int count) {
    return 'Unread · $count';
  }

  @override
  String get sessionInboxReadHeader => 'Read';

  @override
  String get sessionInboxSearch => 'Search the messages';

  @override
  String get sessionInboxNoMatch => 'No message matches the search.';

  @override
  String get sessionStashSearch => 'Search the party loot';

  @override
  String get sessionStashNoMatch => 'Nothing in the loot matches the search.';

  @override
  String get sessionsJournalJump => 'Go to session';

  @override
  String get sessionsJournalJumpNumber => 'Session number';

  @override
  String get sessionsJournalJumpCancel => 'Cancel';

  @override
  String get sessionsJournalJumpGo => 'Go';

  @override
  String sessionsJournalJumpMissing(int number) {
    return 'Session $number is not in the journal.';
  }

  @override
  String get shopFilterAffordable => 'Affordable';

  @override
  String get campaignShellSessionStarted => 'The session has started';

  @override
  String campaignShellShopOpened(String shop) {
    return '$shop is open';
  }

  @override
  String campaignShellRestApproved(String character, String gm) {
    return 'The $gm approved the rest for $character';
  }

  @override
  String campaignShellRestRejected(String character, String gm) {
    return 'The $gm rejected the rest for $character';
  }

  @override
  String campaignShellNewRequest(String character) {
    return '$character is waiting for your approval';
  }

  @override
  String get alertSettingsTitle => 'Alerts and sounds';

  @override
  String get alertSettingsSubtitle => 'What the table tells you and how it sounds';

  @override
  String get alertSettingsSectionNotifications => 'Notifications';

  @override
  String get alertSettingsPermissionOn => 'System notifications are allowed';

  @override
  String get alertSettingsPermissionOff => 'System notifications are off';

  @override
  String get alertSettingsTurnOn => 'Turn on';

  @override
  String get alertSettingsEnabled => 'Table alerts';

  @override
  String get alertSettingsSectionSound => 'Sound';

  @override
  String get alertSettingsSound => 'Sounds';

  @override
  String get alertSettingsVolume => 'App volume';

  @override
  String get alertSettingsVibration => 'Vibration';

  @override
  String get alertSettingsSectionAlerts => 'Alerts';

  @override
  String get alertSettingsAlertSounds => 'Alert sounds';

  @override
  String get alertSettingsSectionDm => 'At the table, as DM';

  @override
  String get alertSettingsSectionGame => 'Game';

  @override
  String get alertSettingsGameSounds => 'Game sounds';

  @override
  String get alertSettingsGameVolume => 'Game volume';

  @override
  String get alertSettingsSectionPack => 'Pack sounds';

  @override
  String get alertSettingsPackSounds => 'Sounds from the campaign\'s packs';

  @override
  String get alertKindLevelGranted => 'Level granted';

  @override
  String get alertKindSecretMessage => 'Secret message';

  @override
  String get alertKindRequestApproved => 'Request approved';

  @override
  String get alertKindRequestRejected => 'Request rejected';

  @override
  String get alertKindRest => 'Party rest';

  @override
  String get alertKindNewDay => 'New day';

  @override
  String get alertKindShopOpened => 'Shop opened';

  @override
  String get alertKindYourTurn => 'Your turn';

  @override
  String get alertKindSessionStarted => 'Session started';

  @override
  String get alertKindRemoved => 'Removed from a campaign';

  @override
  String get alertKindDmRequest => 'Player request';

  @override
  String get alertCueSpend => 'Spend a resource or slot';

  @override
  String get alertCueRecover => 'Resources recovered';

  @override
  String get alertCueDamage => 'Damage';

  @override
  String get alertCueHeal => 'Healing';

  @override
  String get alertCueDown => 'Character down';

  @override
  String get alertCueConcentration => 'Concentration broken';

  @override
  String get alertCueDice => 'Virtual dice';

  @override
  String get alertCueActivation => 'Activation';

  @override
  String get alertPermissionTitle => 'Table alerts';

  @override
  String get alertPermissionBody =>
      'We let you know when the DM levels you up, writes to you or approves what you asked for.';

  @override
  String get alertPermissionTurnOn => 'Turn on alerts';

  @override
  String get alertPermissionNotNow => 'Not now';
}
