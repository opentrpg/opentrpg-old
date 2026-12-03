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

  @override
  String get apiErrorNetwork => 'No se pudo conectar con el servidor. Revisa tu conexión.';

  @override
  String get apiErrorUnexpected => 'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get apiErrorServerNotConfigured => 'Aún no has configurado el servidor.';

  @override
  String get apiErrorBadRequest => 'Los datos enviados no son válidos.';

  @override
  String get apiErrorSessionExpired => 'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String get apiErrorForbidden => 'No tienes permiso para realizar esta acción.';

  @override
  String get apiErrorNotFound => 'No se encontró el recurso solicitado.';

  @override
  String get apiErrorConflict => 'La operación entra en conflicto con datos existentes.';

  @override
  String get apiErrorServer => 'El servidor tuvo un problema. Inténtalo más tarde.';

  @override
  String get apiErrorCampaignBadRequest => 'La operación no es válida para este miembro.';

  @override
  String get apiErrorCampaignForbidden => 'No tienes permiso para hacer eso en esta campaña.';

  @override
  String get apiErrorCampaignNotFound => 'La campaña o el usuario no existe, o no tienes acceso.';

  @override
  String get apiErrorCampaignConflict => 'Ya es miembro de esta campaña.';

  @override
  String get apiErrorCharacterBadRequest =>
      'Los datos enviados no son válidos para este personaje.';

  @override
  String get apiErrorCharacterForbidden => 'No tienes permiso para hacer eso con este personaje.';

  @override
  String get apiErrorCharacterNotFound =>
      'El personaje o la solicitud no existe, o no tienes acceso.';

  @override
  String get apiErrorCharacterConflict => 'La solicitud ya no está pendiente.';

  @override
  String get apiErrorItemBadRequest => 'La operación no es válida para este objeto.';

  @override
  String get apiErrorForbiddenShort => 'No tienes permiso para hacer eso.';

  @override
  String get apiErrorItemNotFound =>
      'El objeto, la tienda o el personaje no existe, o no tienes acceso.';

  @override
  String get apiErrorContentNotFound => 'El contenido no existe o no tienes acceso.';

  @override
  String get apiErrorContentTooLarge => 'El fichero supera el tamaño máximo permitido.';

  @override
  String get networkKindWifi => 'Wi-Fi';

  @override
  String get networkKindMobile => 'datos móviles';

  @override
  String get networkKindEthernet => 'Ethernet';

  @override
  String get networkKindVpn => 'VPN';

  @override
  String get networkKindOther => 'otra';

  @override
  String get networkNone => 'sin red';

  @override
  String get realtimeTooltipConnected => 'En vivo';

  @override
  String get realtimeTooltipConnecting => 'Tiempo real: conectando…';

  @override
  String get realtimeTooltipReconnecting => 'Tiempo real: reconectando…';

  @override
  String get realtimeTooltipDisconnected => 'Tiempo real: sin conexión con el servidor';

  @override
  String get realtimeTooltipOffline => 'Tiempo real: sin red';

  @override
  String get connectionBannerRetry => 'Reintentar';

  @override
  String get connectionBannerReconnecting => 'Reconectando…';

  @override
  String connectionBannerReconnectingIn(int seconds) {
    return 'Reconectando… ($seconds s)';
  }

  @override
  String get connectionBannerOffline => 'Sin conexión en vivo';

  @override
  String connectionBannerOfflineAge(String age) {
    return 'Sin conexión en vivo · datos de $age';
  }

  @override
  String get diagnosticStepHealth => 'API alcanzable';

  @override
  String get diagnosticStepSession => 'Sesión';

  @override
  String get diagnosticStepNegotiate => 'Negociación del hub';

  @override
  String get diagnosticStepHub => 'Conexión en vivo';

  @override
  String get diagnosticsSkipped => 'Omitido';

  @override
  String get diagnosticsSignInHint => 'Inicia sesión para probar los pasos 2-4';

  @override
  String get diagnosticsProxyHint =>
      'Tu proxy no reenvía Upgrade/Connection: funciona, pero más lento.';

  @override
  String get diagnosticsTimeout => 'Tiempo de espera agotado';

  @override
  String get diagnosticsBadCertificate => 'Certificado no válido';

  @override
  String get diagnosticsCouldNotConnect => 'No se pudo conectar';

  @override
  String get diagnosticsCauseHealthUnreachable =>
      'El servidor no es alcanzable: revisa la dirección, la red o la VPN.';

  @override
  String get diagnosticsCauseHealthNotApi =>
      'Algo responde, pero no es la API (o está caída): revisa el proxy y que el contenedor esté en marcha.';

  @override
  String get diagnosticsCauseSessionExpired => 'La sesión caducó: vuelve a iniciar sesión.';

  @override
  String get diagnosticsCauseSessionInvalid =>
      'La API responde pero no valida la sesión: mira los registros del servidor.';

  @override
  String get diagnosticsCauseNegotiateToken =>
      'El servidor rechaza el token: vuelve a iniciar sesión.';

  @override
  String get diagnosticsCauseNegotiateRateLimit =>
      'Demasiadas peticiones: espera un minuto y vuelve a probar.';

  @override
  String get diagnosticsCauseNegotiateProxy =>
      'El proxy no reenvía /hubs/: añade esa ruta a la configuración del reverse proxy.';

  @override
  String get diagnosticsCauseNegotiateOther =>
      'El hub no responde como se espera: revisa el proxy y los registros del servidor.';

  @override
  String get diagnosticsCauseHub =>
      'El hub negocia pero no se puede abrir la conexión: revisa que el proxy reenvíe Upgrade/Connection y no corte las conexiones largas.';

  @override
  String diagnosticsNetworkLine(String network) {
    return 'Red actual: $network';
  }

  @override
  String diagnosticsResolveFailed(String host, String error) {
    return '$host → no se pudo resolver ($error)';
  }

  @override
  String get diagnosticsNoAddresses => 'sin direcciones';

  @override
  String diagnosticsResolved(String host, String addresses) {
    return '$host → $addresses';
  }

  @override
  String get diagnosticsPrivateIpHint =>
      'Con datos móviles el servidor resuelve a una IP privada: fuera de tu red no se alcanza. Revisa el DNS (debe dar la IP pública fuera de casa).';

  @override
  String diagnosticsNotApi(String response) {
    return 'No responde la API: $response';
  }

  @override
  String diagnosticsSessionValid(String name) {
    return 'Sesión válida ($name)';
  }

  @override
  String diagnosticsInvalidResponse(String reason, String response) {
    return 'Respuesta no válida ($reason): $response';
  }

  @override
  String diagnosticsNotJson(String message) {
    return 'no es JSON: $message';
  }

  @override
  String get diagnosticsEmptyBody => 'cuerpo vacío';

  @override
  String get diagnosticsNoContentType => 'sin content-type';

  @override
  String get diagnosticsNoTransports => 'Respuesta sin availableTransports';

  @override
  String diagnosticsTransports(int status, String names) {
    return 'HTTP $status · transportes: $names';
  }
}
