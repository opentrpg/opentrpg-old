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
}
