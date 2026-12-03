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
}
