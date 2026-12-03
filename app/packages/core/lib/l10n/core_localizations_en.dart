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
}
