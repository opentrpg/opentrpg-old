// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class CoreLocalizationsEs extends CoreLocalizations {
  CoreLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get emailValidatorRequired => 'Introduce tu correo electrónico';

  @override
  String get emailValidatorInvalid => 'Introduce un correo válido';

  @override
  String get loginEmailLabel => 'Correo electrónico';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginShowPassword => 'Mostrar contraseña';

  @override
  String get loginHidePassword => 'Ocultar contraseña';

  @override
  String get loginPasswordRequired => 'Introduce tu contraseña';

  @override
  String get loginWrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get loginSubmit => 'Entrar';

  @override
  String get loginForgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String loginChangeServer(String url) {
    return 'Cambiar servidor · $url';
  }

  @override
  String get forgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get forgotPasswordIntro =>
      'Introduce tu correo y te enviaremos un enlace para restablecer tu contraseña.';

  @override
  String get forgotPasswordEmailLabel => 'Correo electrónico';

  @override
  String get forgotPasswordSubmit => 'Enviar enlace';

  @override
  String get forgotPasswordConfirmation =>
      'Si el correo existe, recibirás un enlace para restablecer tu contraseña.';

  @override
  String get forgotPasswordBackToLogin => 'Volver al inicio de sesión';

  @override
  String get createUserTitle => 'Nuevo usuario';

  @override
  String get createUserEmailLabel => 'Correo electrónico';

  @override
  String get createUserNameLabel => 'Nombre';

  @override
  String get createUserNameRequired => 'Introduce un nombre';

  @override
  String get createUserCancel => 'Cancelar';

  @override
  String get createUserSubmit => 'Crear';
}
