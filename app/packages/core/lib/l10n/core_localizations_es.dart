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

  @override
  String get serverPageTitle => 'Servidor';

  @override
  String get serverPageUrlLabel => 'Dirección del servidor';

  @override
  String get serverPageUrlHelper =>
      'IP o dominio, con puerto si hace falta. Sin esquema se usa http://.';

  @override
  String serverPageUserCerts(int count) {
    return 'Certificados de usuario reconocidos: $count';
  }

  @override
  String get serverPageTest => 'Probar conexión';

  @override
  String get serverPageDiagnose => 'Diagnosticar conexión';

  @override
  String get serverPageDiagnoseHint =>
      'Comprueba el servidor guardado, tu sesión y la conexión en vivo.';

  @override
  String serverPageConnected(String name, String version) {
    return 'Conectado a $name v$version';
  }

  @override
  String get serverPageCaHint =>
      'Si tu servidor usa una CA propia, instálala en Ajustes → Seguridad → Credenciales de usuario y vuelve a abrir la app, o confía en este certificado.';

  @override
  String get serverPageFingerprintLabel => 'Huella SHA-256 del certificado:';

  @override
  String get serverPageTrustWarning => 'Confía solo si coincide con la huella de tu servidor.';

  @override
  String get serverPageTrust => 'Confiar en este certificado';

  @override
  String get serverPageSave => 'Guardar y continuar';

  @override
  String get serverPageRecentTitle => 'Servidores recientes';

  @override
  String get serverPageRecentHint => 'Toca para seleccionar; desliza para quitar.';

  @override
  String get serverProbeTimeout =>
      'El servidor no respondió a tiempo. Comprueba la dirección y que estés en la red o la VPN correcta.';

  @override
  String get serverProbeDns => 'No se encontró el servidor. Revisa el nombre o la dirección IP.';

  @override
  String get serverProbeCertificateChanged =>
      'El certificado del servidor ha cambiado y no coincide con el que habías aceptado.';

  @override
  String get serverProbeCertificateUntrusted => 'El certificado del servidor no es de confianza.';

  @override
  String get serverProbeNotAServer => 'No parece un servidor de OpenTRPG.';

  @override
  String get serverProbeUnreachable =>
      'No se pudo conectar con el servidor. Comprueba que esté encendido y que estés en la misma red o VPN.';

  @override
  String get serverUrlEmpty => 'Introduce la dirección del servidor.';

  @override
  String get serverUrlSpaces => 'La dirección no puede contener espacios.';

  @override
  String get serverUrlInvalid => 'La dirección no es válida.';

  @override
  String get serverUrlScheme => 'Solo se admiten direcciones http:// o https://.';

  @override
  String get serverUrlUserInfo => 'No incluyas usuario ni contraseña en la dirección.';

  @override
  String get serverUrlHost => 'El nombre o la IP del servidor no es válido.';

  @override
  String get serverUrlPort => 'El puerto debe estar entre 1 y 65535.';

  @override
  String get contentVisibilityPlayers => 'Jugadores';

  @override
  String get contentVisibilityDmOnly => 'Solo DM';

  @override
  String get compendiumSearchHint => 'Buscar en el compendio';

  @override
  String get compendiumSearchClear => 'Borrar búsqueda';

  @override
  String get compendiumSourceLabel => 'Fuente';

  @override
  String get compendiumSourceAll => 'Todo';

  @override
  String get compendiumCampaignOnly => 'Solo lo activo en la campaña';
}
