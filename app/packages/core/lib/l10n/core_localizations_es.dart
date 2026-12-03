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
  String get serverPageLiveTitle => 'Conexión en vivo';

  @override
  String get serverPageLiveConnected => 'Conectada';

  @override
  String get serverPageLiveReconnecting => 'Reconectando…';

  @override
  String get serverPageLiveOffline => 'Sin conexión';

  @override
  String get serverPageLiveIdle => 'Se conecta cuando abres una campaña';

  @override
  String serverPageLiveLastConnected(String age) {
    return 'Última conexión $age';
  }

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
  String contentVisibilityDmOnly(String gm) {
    return 'Solo $gm';
  }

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
  String get connectionBannerReadOnly => 'Sin conexión · solo lectura';

  @override
  String get sessionEndedTitle => 'Tu sesión terminó';

  @override
  String get sessionEndedBody => 'Entra de nuevo para seguir jugando. Lo que ves no se pierde.';

  @override
  String get sessionEndedSignIn => 'Entrar de nuevo';

  @override
  String get sessionEndedViewOffline => 'Ver sin conexión';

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
  String diagnosticsLiveTransport(String transport) {
    return 'En uso por la campaña: $transport';
  }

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

  @override
  String get characterStatusDraft => 'Borrador';

  @override
  String get characterStatusActive => 'Activo';

  @override
  String get changeRequestStatusPending => 'Pendiente';

  @override
  String get changeRequestStatusApproved => 'Aprobada';

  @override
  String get changeRequestStatusRejected => 'Rechazada';

  @override
  String get changeRequestStatusCancelled => 'Cancelada';

  @override
  String changeSummaryMore(int count) {
    return '+$count más';
  }

  @override
  String changeSummaryAddItem(String name, String quantity) {
    return 'Añadir $name$quantity';
  }

  @override
  String changeSummaryRemoveItem(String name, String quantity) {
    return 'Quitar $name$quantity';
  }

  @override
  String changeSummaryReceive(String amount) {
    return 'Recibe $amount';
  }

  @override
  String changeSummaryGive(String amount) {
    return 'Entrega $amount';
  }

  @override
  String get changeSummaryActivate => 'Pasa de borrador a activo';

  @override
  String get userRoleAdmin => 'Administrador';

  @override
  String get userRoleUser => 'Usuario';

  @override
  String get imageUploadTitle => 'Subiendo fichero';

  @override
  String get updateOpenFailed => 'No se pudo abrir la descarga.';

  @override
  String updateVersion(String version) {
    return 'Versión $version';
  }

  @override
  String updateVersionSize(String version, String size) {
    return 'Versión $version · $size';
  }

  @override
  String get updateTitleInstalled => 'Actualización instalada';

  @override
  String get updateTitleAvailable => 'Nueva versión disponible';

  @override
  String get updateReady => 'La versión nueva ya reemplazó a esta. Reiniciá para usarla.';

  @override
  String updateDownloading(int percent) {
    return 'Descargando… $percent %';
  }

  @override
  String updateDownloadIncomplete(int received, int expected) {
    return 'Descarga incompleta: $received de $expected bytes.';
  }

  @override
  String get updateFailed => 'No se pudo instalar. Probá de nuevo o descargala desde GitHub.';

  @override
  String get updateKeepInBackground => 'Seguir en segundo plano';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get updateRestartNow => 'Reiniciar ahora';

  @override
  String get updateInstall => 'Instalar';

  @override
  String get updateViewOnGithub => 'Ver en GitHub';

  @override
  String get updateDownload => 'Descargar';

  @override
  String get updateUpToDate => 'Tienes la última versión.';

  @override
  String get updateCannotCheck => 'No se puede comprobar la versión instalada.';

  @override
  String get updateCheckFailed => 'No se pudo consultar GitHub.';

  @override
  String get updateTilesNotifyTitle => 'Avisar de versiones nuevas';

  @override
  String get updateTilesNotifySubtitle => 'Consulta GitHub al abrir la app, una vez al día';

  @override
  String get updateTilesInstallTitle => 'Instalar actualizaciones solas';

  @override
  String get updateTilesInstallSubtitle => 'Descarga la versión nueva e instálala sin preguntar';

  @override
  String get updateTilesCheckTitle => 'Buscar actualizaciones';

  @override
  String get updateTilesCheckSubtitle => 'Consulta GitHub ahora';

  @override
  String get rollHistoryLoadFailed => 'No se pudieron cargar las tiradas. Reintentar';

  @override
  String get rollHistoryEmpty =>
      'Todavía nadie tiró. Las tiradas hechas desde las hojas de los personajes aparecen acá.';

  @override
  String get attributionPageTitle => 'Atribuciones';

  @override
  String get attributionPageRules => 'Reglas';

  @override
  String get attributionPageFonts => 'Tipografías';

  @override
  String get attributionPageFontsText =>
      'Almendra, Cinzel, IM Fell English, Source Sans 3, Atkinson Hyperlegible Next y Lora se distribuyen bajo la SIL Open Font License 1.1.';

  @override
  String attributionPageLicense(String font) {
    return 'Licencia de $font';
  }

  @override
  String get attributionPageLoadFailed => 'No se pudo cargar el texto.';

  @override
  String get appShellCampaigns => 'Campañas';

  @override
  String get appShellCompendium => 'Compendio';

  @override
  String get appShellDice => 'Dados';

  @override
  String get appShellLibrary => 'Biblioteca';

  @override
  String get appShellProfile => 'Perfil';

  @override
  String get editNameTitle => 'Editar nombre';

  @override
  String get editNameLabel => 'Nombre visible';

  @override
  String get editNameRequired => 'El nombre no puede estar vacío.';

  @override
  String get editNameCancel => 'Cancelar';

  @override
  String get editNameSave => 'Guardar';

  @override
  String get homeImportCampaign => 'Importar campaña';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileNameUpdated => 'Nombre actualizado.';

  @override
  String get profileNameInvalid => 'El nombre no es válido.';

  @override
  String get profileNotificationsOn => 'Recibirás correos de la campaña.';

  @override
  String get profileNotificationsOff => 'No recibirás correos de la campaña.';

  @override
  String get profileClearCacheTitle => 'Vaciar caché';

  @override
  String get profileClearCacheMessage =>
      'Se borrarán los datos guardados para usar la app sin conexión y las imágenes descargadas. Los PDF descargados de la biblioteca se conservan.';

  @override
  String get profileClearCacheConfirm => 'Vaciar';

  @override
  String get profileCacheCleared => 'Caché vaciada.';

  @override
  String get profileSectionAccount => 'Cuenta';

  @override
  String get profileEditName => 'Editar nombre';

  @override
  String get profileNotifications => 'Recibir correos';

  @override
  String get profileNotificationsSubtitle => 'Avisos de sesiones de tus campañas';

  @override
  String get profileSectionApp => 'Aplicación';

  @override
  String get profileAppearance => 'Personalización';

  @override
  String get profileAppearanceSubtitle => 'Paleta, modo oscuro y fuentes';

  @override
  String get profileServer => 'Servidor';

  @override
  String get profileSectionAdmin => 'Administración';

  @override
  String get profileAdminUsers => 'Usuarios';

  @override
  String get profileAdminContent => 'Paquetes';

  @override
  String get profileAdminContentSubtitle => 'Paquetes de contenido y versiones de la app';

  @override
  String get profileSectionAbout => 'Acerca de';

  @override
  String get profileAttributions => 'Atribuciones';

  @override
  String get profileLogout => 'Cerrar sesión';

  @override
  String get profileServerChecking => 'Comprobando el servidor…';

  @override
  String profileServerConnected(String name, String version) {
    return 'Conectado a $name v$version';
  }

  @override
  String get profileServerUnreachable => 'No se pudo conectar con el servidor.';

  @override
  String get profileServerRetry => 'Reintentar';

  @override
  String get contentPacksSaved => 'Paquetes de la campaña guardados.';

  @override
  String get contentPacksTitleEditable => 'Contenido y reglas';

  @override
  String get contentPacksTitle => 'Paquetes de contenido';

  @override
  String get contentPacksIntroEditable =>
      'Elige qué paquetes usa la campaña. La creación y el avance de personajes, las tiendas y el compendio de la campaña solo ofrecen su contenido.';

  @override
  String contentPacksIntro(String gm) {
    return 'Paquetes que usa la campaña. Solo el dueño o un $gm pueden cambiarlos.';
  }

  @override
  String get contentPacksRetry => 'Reintentar';

  @override
  String get contentPacksCompendium => 'Ver el compendio de la campaña';

  @override
  String contentPacksRequires(String names) {
    return 'Requiere: $names';
  }

  @override
  String get contentPacksEmpty =>
      'No hay paquetes importados en el servidor: solo el contenido base.';

  @override
  String contentPacksQuoted(String name) {
    return '«$name»';
  }

  @override
  String contentPacksMissing(String pack, String required) {
    return '$pack requiere $required: actívalo también.';
  }

  @override
  String get contentPacksDiscard => 'Descartar';

  @override
  String get contentPacksSave => 'Guardar';

  @override
  String contentPacksVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get contentPacksAlwaysOn => 'Siempre activo';

  @override
  String get contentPacksOn => 'Activo';

  @override
  String get contentPacksOff => 'Desactivado';

  @override
  String get contentPacksEnable => 'Activar';

  @override
  String get contentPacksBase => 'Base';

  @override
  String contentPacksTranslation(String language) {
    return 'Traducción · $language';
  }

  @override
  String contentPacksTranslates(String names) {
    return 'Traduce: $names';
  }

  @override
  String get contentSetupTitle => 'Paquetes';

  @override
  String get contentSetupIntro =>
      'Elige el contenido y las reglas de la campaña. Puedes cambiarlos cuando quieras en Ajustes.';

  @override
  String get contentSetupContinue => 'Continuar a la campaña';

  @override
  String get contentPacksErrorMissingRequirement => 'Un paquete necesita otro que no está activo.';

  @override
  String get contentPacksErrorUnknownPack => 'Uno de los paquetes ya no existe.';

  @override
  String get contentPacksErrorInvalid => 'La selección de paquetes no es válida.';

  @override
  String contentPacksErrorForbidden(String gm) {
    return 'Solo el dueño o un $gm pueden cambiar los paquetes de la campaña.';
  }

  @override
  String get contentPacksErrorNotFound => 'La campaña no existe o no tienes acceso.';

  @override
  String unsupportedSystemNotice(String systemId) {
    return 'Esta app no incluye el sistema $systemId.';
  }

  @override
  String get unsupportedSystemSheetTab => 'Hoja';

  @override
  String get unsupportedSystemWeight => 'Peso';

  @override
  String get unsupportedSystemMoneyUnit => 'unidades';

  @override
  String get systemTermGameMaster => 'Director de juego';

  @override
  String get systemTermGameMasterShort => 'DJ';

  @override
  String get systemTermCurrency => 'dinero';

  @override
  String get systemTermCurrencyCapitalized => 'Dinero';

  @override
  String contentPackCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetos',
      one: '1 objeto',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountCreatures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count criaturas',
      one: '1 criatura',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reglas',
      one: '1 regla',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountReference(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas de vocabulario',
      one: '1 entrada de vocabulario',
    );
    return '$_temp0';
  }

  @override
  String get mapsPinIconPlace => 'Lugar';

  @override
  String get mapsPinIconCity => 'Ciudad';

  @override
  String get mapsPinIconDungeon => 'Mazmorra';

  @override
  String get mapsPinIconQuest => 'Misión';

  @override
  String get mapsPinIconNpc => 'PNJ';

  @override
  String get mapsPinIconDanger => 'Peligro';

  @override
  String get mapsPinIconCustom => 'Otro';

  @override
  String get mapsPinNewTitle => 'Nuevo pin';

  @override
  String get mapsPinAdded => 'Pin añadido.';

  @override
  String get mapsPinEditTitle => 'Editar pin';

  @override
  String get mapsPinUpdated => 'Pin actualizado.';

  @override
  String get mapsPinDeleteTitle => 'Eliminar pin';

  @override
  String mapsPinDeleteMessage(String title) {
    return '¿Seguro que quieres eliminar \"$title\"?';
  }

  @override
  String get mapsPinDeleteConfirm => 'Eliminar';

  @override
  String get mapsPinDeleted => 'Pin eliminado.';

  @override
  String mapsPinMissingEntry(String slug) {
    return 'No existe la entrada \"$slug\".';
  }

  @override
  String get mapsPinSheetNoNote => 'Sin nota.';

  @override
  String get mapsPinSheetLoreLink => 'Ver entrada de lore';

  @override
  String mapsPinSheetLoreLinkTitled(String title) {
    return 'Ver \"$title\"';
  }

  @override
  String get mapsPinSheetOpenMap => 'Abrir mapa';

  @override
  String get mapsPinSheetEdit => 'Editar';

  @override
  String get mapsPinSheetDelete => 'Eliminar';

  @override
  String get mapsPinFormTitleLabel => 'Título';

  @override
  String get mapsPinFormTitleRequired => 'Escribe un título.';

  @override
  String get mapsPinFormNoteLabel => 'Nota (markdown)';

  @override
  String get mapsPinFormIcon => 'Icono';

  @override
  String get mapsPinFormColor => 'Color';

  @override
  String get mapsPinFormLoreLabel => 'Entrada de lore';

  @override
  String get mapsPinFormNoLore => 'Ninguna';

  @override
  String get mapsPinFormLinkedMapLabel => 'Lleva al mapa';

  @override
  String get mapsPinFormNoMap => 'Ninguno';

  @override
  String get mapsPinFormVisibility => 'Visibilidad';

  @override
  String get mapsPinFormCancel => 'Cancelar';

  @override
  String get mapsPinFormSave => 'Guardar';

  @override
  String get mapsTabNewTitle => 'Nuevo mapa';

  @override
  String get mapsTabCreated => 'Mapa creado.';

  @override
  String get mapsTabEditTitle => 'Editar mapa';

  @override
  String get mapsTabUpdated => 'Mapa actualizado.';

  @override
  String get mapsTabDeleteTitle => 'Eliminar mapa';

  @override
  String mapsTabDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\" y todos sus pines?';
  }

  @override
  String get mapsTabDeleteConfirm => 'Eliminar';

  @override
  String get mapsTabDeleted => 'Mapa eliminado.';

  @override
  String get mapsTabUpload => 'Subir mapa';

  @override
  String get mapsTabEmptyDm => 'Aún no hay mapas en esta campaña';

  @override
  String mapsTabEmptyPlayer(String gm) {
    return 'El $gm aún no ha publicado mapas';
  }

  @override
  String get mapsTabMenuEdit => 'Editar';

  @override
  String get mapsTabMenuDelete => 'Eliminar';

  @override
  String get mapsFormNameLabel => 'Nombre';

  @override
  String get mapsFormNameRequired => 'Escribe un nombre.';

  @override
  String get mapsFormVisibility => 'Visibilidad';

  @override
  String get mapsFormCancel => 'Cancelar';

  @override
  String get mapsFormSave => 'Guardar';

  @override
  String get mapsFormStartCovered => 'Empezar tapado';

  @override
  String get mapsFormStartCoveredHint => 'Los jugadores no ven nada hasta que reveles partes.';

  @override
  String get mapsFogShapeRectangle => 'Rectángulo';

  @override
  String get mapsFogShapeBrush => 'Pincel';

  @override
  String get mapsFogCoverAll => 'Tapar todo';

  @override
  String get mapsTableLoadError => 'No se pudieron cargar los mapas';

  @override
  String get mapsTableRetry => 'Reintentar';

  @override
  String get mapsTableTitle => 'Combate y mapa';

  @override
  String get mapsTableNoMaps => 'Aún no hay mapas';

  @override
  String get mapsTableNoMapsMessage =>
      'La mesa muestra un mapa de la campaña y lo lleva a la TV o al proyector. Sube uno en Mapas.';

  @override
  String get mapsTableGoMaps => 'Ir a Mapas';

  @override
  String get mapsToolMove => 'Mover';

  @override
  String get mapsToolPin => 'Nuevo punto';

  @override
  String get mapsToolReveal => 'Revelar';

  @override
  String get mapsToolCover => 'Tapar';

  @override
  String get mapsShortcutMove => 'Mover: arrastra el mapa o un punto';

  @override
  String get mapsShortcutNewPin => 'Nuevo punto: haz clic donde va';

  @override
  String get mapsShortcutReveal => 'Revelar: arrastra un rectángulo o pinta para quitar la niebla';

  @override
  String get mapsShortcutCover => 'Tapar: arrastra un rectángulo o pinta para poner niebla';

  @override
  String get mapsShortcutUndo => 'Deshacer el último cambio de niebla';

  @override
  String get mapsShortcutBrushSmaller => 'Pincel más pequeño';

  @override
  String get mapsShortcutBrushBigger => 'Pincel más grande';

  @override
  String get mapsShortcutViewAsPlayers => 'Ver como jugadores';

  @override
  String get mapsShortcutBringToTable => 'Llevar a la mesa lo que ves';

  @override
  String get mapsShortcutPauseTable => 'Pausar la mesa o volver a mostrarla';

  @override
  String get mapsShortcutHelp => 'Esta hoja de atajos';

  @override
  String get mapsShortcutGroupTools => 'Herramientas';

  @override
  String get mapsShortcutGroupFog => 'Niebla';

  @override
  String get mapsShortcutGroupTable => 'La mesa';

  @override
  String get mapsShortcutGroupHelp => 'Ayuda';

  @override
  String get mapsShortcutsTitle => 'Atajos';

  @override
  String get mapsShortcutsTitleWithHints => 'Herramientas de la mesa';

  @override
  String get mapsShortcutsTypingNote =>
      'Las teclas de una letra no hacen nada mientras escribes en un campo.';

  @override
  String get mapsShortcutsClose => 'Cerrar';

  @override
  String get mapsShortcutHelpKeys => '? o F1';

  @override
  String get mapsViewerFogConflict =>
      'Otra persona cambió la niebla de este mapa: se cargó la suya.';

  @override
  String get mapsFogSaveError =>
      'No se pudo guardar la niebla. Se volverá a intentar con el próximo trazo.';

  @override
  String get mapsViewerTitle => 'Mapa';

  @override
  String get mapsViewerFullScreen => 'Pantalla completa';

  @override
  String get mapsViewerFogEnd => 'Terminar con la niebla';

  @override
  String get mapsViewerFogStart => 'Tapar o revelar partes del mapa';

  @override
  String get mapsViewerFog => 'Niebla';

  @override
  String mapsViewerViewAsDm(String gm) {
    return 'Ver como $gm';
  }

  @override
  String get mapsViewerViewAsPlayers => 'Ver como jugadores';

  @override
  String get mapsViewerAddPin => 'Añadir pin';

  @override
  String get mapsFogBarUnsaved => 'Cambios sin guardar';

  @override
  String get mapsFogBarSaving => 'Guardando…';

  @override
  String get mapsFogBarSaved => 'Niebla guardada';

  @override
  String get mapsFogBarCover => 'Tapar';

  @override
  String get mapsFogBarReveal => 'Revelar';

  @override
  String get mapsFogBarSmaller => 'Pincel más pequeño';

  @override
  String get mapsFogBarBigger => 'Pincel más grande';

  @override
  String get mapsFogBarUndo => 'Deshacer';

  @override
  String get mapsFogBarDone => 'Listo';

  @override
  String get mapsTableFogConflict =>
      'La niebla cambió en otro dispositivo: se recargó la última versión.';

  @override
  String get mapsTableWindowError => 'No se pudo abrir o actualizar la ventana de la mesa.';

  @override
  String mapsTableBrought(String name) {
    return 'En la mesa: $name';
  }

  @override
  String get mapsTableBringError => 'No se pudo llevar el mapa a la mesa.';

  @override
  String mapsParentTitle(String name) {
    return '¿De qué mapa cuelga $name?';
  }

  @override
  String get mapsParentAuto => 'Según sus puntos (automático)';

  @override
  String get mapsParentTop => 'Arriba de todo';

  @override
  String get mapsParentShow => 'Mostrar a los jugadores';

  @override
  String get mapsParentHide => 'Ocultar a los jugadores';

  @override
  String mapsParentNowDmOnly(String gm) {
    return 'Ahora es solo del $gm';
  }

  @override
  String get mapsParentNowPlayers => 'Ahora lo ven los jugadores';

  @override
  String mapsVisibilityShowTitle(String name) {
    return 'Mostrar «$name» a los jugadores';
  }

  @override
  String mapsVisibilityHideTitle(String name) {
    return 'Ocultar «$name» a los jugadores';
  }

  @override
  String get mapsVisibilityShowMessage =>
      'Los jugadores van a poder ver este mapa y sus puntos visibles en sus dispositivos. Revisa que no muestre nada que todavía no deban descubrir.';

  @override
  String get mapsVisibilityHideMessage =>
      'Los jugadores van a dejar de ver este mapa y sus puntos en sus dispositivos. La mesa (TV o proyector) no cambia: solo muestra lo que llevas con \"Llevar a la mesa\".';

  @override
  String get mapsVisibilityShowConfirm => 'Mostrar';

  @override
  String get mapsVisibilityHideConfirm => 'Ocultar';

  @override
  String mapsVisibilityShown(String name) {
    return 'Los jugadores ya ven «$name».';
  }

  @override
  String mapsVisibilityHidden(String name, String gm) {
    return '«$name» quedó solo para el $gm.';
  }

  @override
  String get mapsTableStatusOff => 'La mesa está apagada.';

  @override
  String get mapsTableStatusPaused => 'En pausa: la mesa no muestra nada.';

  @override
  String get mapsTableStatusWaiting => 'La mesa espera: aún no has llevado nada.';

  @override
  String mapsTableStatusLive(String name) {
    return 'En vivo en la mesa: $name';
  }

  @override
  String mapsTableStatusLiveReframed(String name) {
    return 'En vivo en la mesa: $name (la TV tiene otro encuadre; L lleva el tuyo)';
  }

  @override
  String mapsTableStatusOn(String name) {
    return 'En la mesa: $name (no es lo que ves)';
  }

  @override
  String get mapsTableViewAsPlayers => 'Ver como jugadores';

  @override
  String get mapsTableViewAsPlayersTooltip => 'Ver como jugadores (J)';

  @override
  String get mapsTableBringTooltip => 'Llevar a la mesa (L)';

  @override
  String get mapsTableBring => 'Llevar a la mesa';

  @override
  String get mapsTableResumeTooltip => 'Reanudar (B)';

  @override
  String get mapsTablePauseTooltip => 'Pausa (B)';

  @override
  String get mapsTableResume => 'Reanudar';

  @override
  String get mapsTablePause => 'Pausa';

  @override
  String get mapsTableCloseTooltip => 'Cerrar la ventana de la mesa';

  @override
  String get mapsTableOpenTooltip => 'Abrir la ventana de la mesa en espera, sin mostrar nada';

  @override
  String get mapsTableTurnOff => 'Apagar';

  @override
  String get mapsTableTurnOn => 'Encender';

  @override
  String get mapsTableLive => 'En vivo en la mesa';

  @override
  String get mapsWorkbenchShowPanel => 'Mostrar el panel de mapas';

  @override
  String get mapsWorkbenchHidePanel => 'Ocultar el panel de mapas';

  @override
  String get mapsWorkbenchBack => 'Volver';

  @override
  String get mapsWorkbenchHideList => 'Ocultar la lista de mapas';

  @override
  String get mapsWorkbenchShowList => 'Mostrar la lista de mapas';

  @override
  String get mapsWorkbenchSearch => 'Buscar mapa';

  @override
  String get mapsWorkbenchNoMaps => 'Aún no hay mapas.';

  @override
  String get mapsWorkbenchNoMatch => 'Ningún mapa se llama así.';

  @override
  String get mapsToolsUnsaved => 'Cambios sin guardar';

  @override
  String get mapsToolsSaving => 'Guardando la niebla…';

  @override
  String get mapsToolsSaved => 'Niebla guardada';

  @override
  String get mapsToolsSmallerTooltip => 'Pincel más pequeño ([)';

  @override
  String get mapsToolsBiggerTooltip => 'Pincel más grande (])';

  @override
  String get mapsToolsUndoTooltip => 'Deshacer (Ctrl+Z)';

  @override
  String get mapsToolsUndo => 'Deshacer';

  @override
  String get mapsToolsHelp => 'Atajos (?)';

  @override
  String get loreCategoryWorld => 'Mundo';

  @override
  String get loreCategoryRegion => 'Regiones';

  @override
  String get loreCategoryPlace => 'Lugares';

  @override
  String get loreCategoryNpc => 'PNJ';

  @override
  String get loreCategoryFaction => 'Facciones';

  @override
  String get loreCategoryEvent => 'Eventos';

  @override
  String get loreCategoryQuest => 'Misiones';

  @override
  String get loreCategoryNote => 'Notas';

  @override
  String get loreCategoryOther => 'Otros';

  @override
  String get loreTabNew => 'Nueva entrada';

  @override
  String get loreTabSearch => 'Buscar en el lore';

  @override
  String get loreTabEmptyDm => 'Aún no hay entradas de lore en esta campaña';

  @override
  String loreTabEmptyPlayer(String gm) {
    return 'El $gm aún no ha publicado lore';
  }

  @override
  String get loreTabNoMatch => 'Ninguna entrada coincide con la búsqueda';

  @override
  String loreTabIn(String parent) {
    return 'En $parent';
  }

  @override
  String get loreEntryTitle => 'Lore';

  @override
  String get loreEntryEdit => 'Editar';

  @override
  String get loreEntryDelete => 'Eliminar';

  @override
  String get loreEntryDeleteTitle => 'Eliminar entrada';

  @override
  String loreEntryDeleteMessage(String title) {
    return '¿Seguro que quieres eliminar \"$title\"? Sus subentradas pasarán al nivel raíz.';
  }

  @override
  String get loreEntryDeleteConfirm => 'Eliminar';

  @override
  String get loreEntryDeleted => 'Entrada eliminada.';

  @override
  String loreEntryMissing(String slug) {
    return 'No existe la entrada \"$slug\".';
  }

  @override
  String get loreEntryEmpty => 'Esta entrada no tiene contenido.';

  @override
  String get loreEntryChildren => 'Subentradas';

  @override
  String get loreEntryGallery => 'Galería';

  @override
  String get loreEntryFiles => 'Archivos adjuntos';

  @override
  String get loreEntryClose => 'Cerrar';

  @override
  String get loreEditorNewTitle => 'Nueva entrada';

  @override
  String get loreEditorEditTitle => 'Editar entrada';

  @override
  String loreEditorDmOnly(String gm) {
    return 'Solo el $gm puede editar el lore.';
  }

  @override
  String get loreEditorCreated => 'Entrada creada.';

  @override
  String get loreEditorSaved => 'Entrada guardada.';

  @override
  String get loreEditorSave => 'Guardar';

  @override
  String get loreEditorTabEdit => 'Editar';

  @override
  String get loreEditorTabPreview => 'Vista previa';

  @override
  String get loreEditorTitleLabel => 'Título';

  @override
  String get loreEditorTitleRequired => 'Escribe un título.';

  @override
  String get loreEditorCategory => 'Categoría';

  @override
  String get loreEditorVisibility => 'Visibilidad';

  @override
  String get loreEditorParent => 'Entrada padre';

  @override
  String get loreEditorNoParent => 'Ninguna (raíz)';

  @override
  String get loreEditorContent => 'Contenido (markdown)';

  @override
  String get loreEditorContentHelp => 'Enlaza otras entradas con [[slug]].';

  @override
  String get loreEditorUntitled => 'Sin título';

  @override
  String get loreEditorImages => 'Imágenes adjuntas';

  @override
  String get loreEditorCoverHint => 'Toca la estrella de una imagen para usarla como portada.';

  @override
  String get loreEditorAttach => 'Adjuntar imagen';

  @override
  String get loreEditorCoverRemove => 'Quitar portada';

  @override
  String get loreEditorCoverSet => 'Usar como portada';

  @override
  String get loreEditorImageRemove => 'Quitar imagen';

  @override
  String get adminImportEntry => 'Entrada';

  @override
  String adminImportEntryNumber(int number) {
    return 'Entrada $number';
  }

  @override
  String get adminContentTitle => 'Paquetes';

  @override
  String get adminContentImportButton => 'Importar paquete';

  @override
  String get adminContentImporting => 'Importando paquete';

  @override
  String adminContentReportTitle(String pack, String previous, String version) {
    return 'Sustituir $pack $previous por $version';
  }

  @override
  String adminContentReportSummary(int added, int changed, int removed, int renamed) {
    return '$added añadidos · $changed cambiados · $removed quitados · $renamed renombrados';
  }

  @override
  String get adminContentReportNoCharacters => 'Ningún personaje usa el contenido cambiado.';

  @override
  String adminContentReportAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personajes usan lo cambiado:',
      one: '1 personaje usa lo cambiado:',
    );
    return '$_temp0';
  }

  @override
  String adminContentReportAdded(String names) {
    return 'Nuevo: $names';
  }

  @override
  String adminContentReportChanged(String names) {
    return 'Cambiado: $names';
  }

  @override
  String adminContentReportRemoved(String names) {
    return 'Quitado: $names';
  }

  @override
  String adminContentReportMore(String names, int count) {
    return '$names y $count más';
  }

  @override
  String adminContentReportCharacter(String character, String player) {
    return '$character · $player';
  }

  @override
  String get adminContentReportNoPlayer => 'sin jugador';

  @override
  String adminContentReportRemovedUse(String type, String name) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'races': 'Tiene que elegir otra raza en lugar de $name.',
      'subraces': 'Tiene que elegir otra subraza en lugar de $name.',
      'backgrounds': 'Tiene que elegir otro trasfondo en lugar de $name.',
      'classes': 'Tiene que elegir otra clase en lugar de $name.',
      'subclasses': 'Tiene que elegir otra subclase en lugar de $name.',
      'spells': 'Tiene que elegir otro conjuro en lugar de $name.',
      'feats': 'Tiene que elegir otra dote en lugar de $name.',
      'options': 'Tiene que elegir otra opción en lugar de $name.',
      'creatures': 'Tiene que elegir otro compañero en lugar de $name.',
      'items': 'Tiene que cambiar o dejar el objeto $name.',
      'other': 'Tiene que sustituir $name.',
    });
    return '$_temp0';
  }

  @override
  String adminContentReportChangedUse(String name) {
    return 'Tiene que revisar lo que cambió en $name.';
  }

  @override
  String adminContentReportRenamedUse(String name) {
    return 'Nada que hacer: $name se actualiza solo.';
  }

  @override
  String get adminContentReportCancel => 'Cancelar';

  @override
  String get adminContentReportConfirm => 'Sustituir';

  @override
  String adminContentReportImportTitle(String pack, String version) {
    return 'Importar $pack $version';
  }

  @override
  String get adminContentReportImport => 'Importar';

  @override
  String get adminContentReportTranslated => 'Elementos traducidos:';

  @override
  String adminContentReportWithoutTarget(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count traducciones se quedarán sin su elemento:',
      one: '1 traducción se quedará sin su elemento:',
    );
    return '$_temp0';
  }

  @override
  String adminContentReportElement(String name, String type) {
    return '$name ($type)';
  }

  @override
  String adminContentImported(String name) {
    return 'Paquete \"$name\" importado.';
  }

  @override
  String adminContentImportedWithCounts(String name, String summary) {
    return 'Paquete \"$name\" importado: $summary.';
  }

  @override
  String get adminContentErrorForbidden =>
      'Solo un administrador puede gestionar los paquetes de contenido.';

  @override
  String get adminContentErrorTooLarge => 'El paquete supera el tamaño máximo permitido (20 MB).';

  @override
  String get adminContentRetry => 'Reintentar';

  @override
  String adminContentEmpty(String source) {
    return 'No hay paquetes de contenido. El contenido del $source siempre está disponible.';
  }

  @override
  String get adminContentDeleteTitle => 'Eliminar paquete';

  @override
  String adminContentDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Su contenido dejará de estar disponible; los personajes que lo usan lo marcarán como no disponible.';
  }

  @override
  String get adminContentDeleteConfirm => 'Eliminar';

  @override
  String get adminContentDeleted => 'Paquete eliminado.';

  @override
  String get adminContentDeleteBasePack => 'El paquete base del sistema no se puede borrar.';

  @override
  String get adminContentDeleteRequired => 'Otros paquetes lo requieren: bórralos antes.';

  @override
  String get adminContentDeleteGone => 'El paquete ya no existe.';

  @override
  String adminContentSystem(String id) {
    return 'Sistema $id';
  }

  @override
  String adminContentVersion(String version) {
    return 'Versión $version';
  }

  @override
  String adminContentFormat(int version) {
    return 'Formato $version';
  }

  @override
  String get adminContentBuiltIn => 'Integrado';

  @override
  String adminContentImportedOn(String date) {
    return 'Importado el $date';
  }

  @override
  String adminContentEdition(String edition) {
    return 'Edición $edition';
  }

  @override
  String adminContentReleasedOn(String date) {
    return 'Publicado el $date';
  }

  @override
  String adminContentRequires(String packs) {
    return 'Requiere: $packs';
  }

  @override
  String get adminContentInvalidTitle => 'El paquete no es válido';

  @override
  String get adminContentClose => 'Cerrar';

  @override
  String get adminCancel => 'Cancelar';

  @override
  String get adminExportTitle => 'Exportar usuarios';

  @override
  String get adminExportIntro =>
      'El archivo lleva correo, nombre, rol y estado de cada usuario. Nunca lleva contraseñas: en el otro servidor cada uno recibe el correo de alta.';

  @override
  String get adminExportUsersLabel => 'Usuarios';

  @override
  String get adminExportAll => 'Todos los usuarios';

  @override
  String adminExportMembersOf(String name) {
    return 'Miembros de $name';
  }

  @override
  String get adminExportSubmit => 'Exportar';

  @override
  String get adminImportTitle => 'Importar usuarios';

  @override
  String adminImportCreateTitle(int count) {
    return 'Se crearán ($count)';
  }

  @override
  String get adminImportCreateEmpty => 'Ningún usuario nuevo.';

  @override
  String adminImportInactive(String email) {
    return '$email · inactivo';
  }

  @override
  String adminImportSkipTitle(int count) {
    return 'Se omiten ($count)';
  }

  @override
  String adminImportInvalidTitle(int count) {
    return 'No válidos ($count)';
  }

  @override
  String get adminImportNone => 'Ninguno.';

  @override
  String get adminImportSendEmails => 'Enviar los correos de alta';

  @override
  String get adminImportSendEmailsHint => 'Si no, reenvíalos más tarde desde la lista.';

  @override
  String adminImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count usuarios',
      one: 'Importar 1 usuario',
    );
    return '$_temp0';
  }

  @override
  String get adminUsersTitle => 'Usuarios';

  @override
  String get adminUsersExportTooltip => 'Exportar usuarios';

  @override
  String get adminUsersImportTooltip => 'Importar usuarios';

  @override
  String get adminUsersContentTooltip => 'Paquetes';

  @override
  String get adminUsersNewUser => 'Nuevo usuario';

  @override
  String get adminUsersSearchHint => 'Buscar por nombre o correo';

  @override
  String get adminUsersRetry => 'Reintentar';

  @override
  String get adminUsersEmpty => 'No se encontraron usuarios.';

  @override
  String get adminUsersCreated => 'Usuario creado. Se ha enviado el correo de alta.';

  @override
  String get adminUsersErrorDuplicate => 'Ya existe un usuario con ese correo.';

  @override
  String get adminUsersErrorInvalid => 'Datos no válidos. Revisa el correo y el nombre.';

  @override
  String get adminUsersExported => 'Usuarios exportados.';

  @override
  String get adminUsersErrorCampaignGone => 'La campaña ya no existe.';

  @override
  String get adminUsersErrorBadFile =>
      'El archivo no es un archivo de usuarios de OpenTRPG válido.';

  @override
  String get adminUsersErrorFileTooLarge => 'El archivo supera los 5 MB.';

  @override
  String adminUsersImportCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usuarios creados',
      one: '1 usuario creado',
    );
    return '$_temp0';
  }

  @override
  String adminUsersImportEmailsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correos enviados',
      one: '1 correo enviado',
    );
    return '$_temp0';
  }

  @override
  String adminUsersImportEmailsFailed(int count) {
    return '$count correos sin enviar (reenvíalos desde la lista)';
  }

  @override
  String adminUsersSetupResent(String email) {
    return 'Correo de alta reenviado a $email.';
  }

  @override
  String get adminUsersDeactivated => 'Usuario desactivado.';

  @override
  String get adminUsersActivated => 'Usuario activado.';

  @override
  String get adminUsersErrorSelfDeactivate => 'No puedes desactivarte a ti mismo.';

  @override
  String adminUsersRoleDialogTitle(String name) {
    return 'Rol de $name';
  }

  @override
  String get adminUsersRoleUpdated => 'Rol actualizado.';

  @override
  String get adminUsersErrorSelfDemote => 'No puedes quitarte a ti mismo el rol de administrador.';

  @override
  String get adminUsersInactive => 'Inactivo';

  @override
  String get adminUsersPendingSetup => 'Pendiente de alta';

  @override
  String get adminUsersResendSetup => 'Reenviar correo de alta';

  @override
  String get adminUsersDeactivate => 'Desactivar';

  @override
  String get adminUsersActivate => 'Activar';

  @override
  String get adminUsersChangeRole => 'Cambiar rol';

  @override
  String get changeRequestsTitle => 'Solicitudes de cambio';

  @override
  String get changeRequestsTitleToApprove => 'Por aprobar';

  @override
  String get changeRequestsFilterPending => 'Pendientes';

  @override
  String get changeRequestsFilterApproved => 'Aprobadas';

  @override
  String get changeRequestsFilterRejected => 'Rechazadas';

  @override
  String get changeRequestsFilterCancelled => 'Canceladas';

  @override
  String get changeRequestsFilterAll => 'Todas';

  @override
  String get changeRequestsRetry => 'Reintentar';

  @override
  String get changeRequestsEmpty => 'No hay solicitudes en esta lista';

  @override
  String get changeRequestsApproveTitle => 'Aprobar solicitud';

  @override
  String get changeRequestsApproveLabel => 'Comentario (opcional)';

  @override
  String get changeRequestsApprove => 'Aprobar';

  @override
  String get changeRequestsApproved => 'Solicitud aprobada.';

  @override
  String get changeRequestsRejectTitle => 'Rechazar solicitud';

  @override
  String get changeRequestsRejectLabel => 'Motivo del rechazo';

  @override
  String get changeRequestsReject => 'Rechazar';

  @override
  String get changeRequestsRejected => 'Solicitud rechazada.';

  @override
  String get changeRequestsCancelTitle => 'Cancelar solicitud';

  @override
  String get changeRequestsCancelMessage => '¿Seguro que quieres cancelar esta solicitud?';

  @override
  String get changeRequestsCancelled => 'Solicitud cancelada.';

  @override
  String get changeRequestsCharacter => 'Personaje';

  @override
  String changeRequestsRequestedBy(String name) {
    return 'Solicitada por $name';
  }

  @override
  String changeRequestsResolvedBy(String name) {
    return 'Resuelta por $name';
  }

  @override
  String changeRequestsComment(String comment) {
    return 'Comentario: $comment';
  }

  @override
  String get changeRequestsCommentRequired => 'Escribe un comentario';

  @override
  String get changeRequestsBack => 'Volver';

  @override
  String get changeRequestsNoDetails => 'Esta solicitud no incluye cambios detallados.';

  @override
  String get changeRequestsActivateDetail =>
      'El personaje pasará de borrador a activo y entrará en juego.';

  @override
  String get changeRequestsItem => 'Objeto';

  @override
  String get changeRequestsQuantityToRemove => 'Cantidad a quitar';

  @override
  String get changeRequestsHad => 'Tenía';

  @override
  String changeRequestsHadLeft(int had, int left) {
    return '$had; quedarán $left';
  }

  @override
  String get changeRequestsReceives => 'Recibe';

  @override
  String get changeRequestsGives => 'Entrega';

  @override
  String get changeRequestsWillHave => 'Tendrá';

  @override
  String get changeRequestsReason => 'Motivo';

  @override
  String get changeRequestsFieldColumn => 'Campo';

  @override
  String get changeRequestsBeforeColumn => 'Antes';

  @override
  String get changeRequestsAfterColumn => 'Después';

  @override
  String get changeRequestsNoBefore => '? = valor anterior no guardado';

  @override
  String get changeRequestsCustom => 'Personalizado';

  @override
  String get changeRequestsCatalog => 'Catálogo';

  @override
  String get changeRequestsModifiers => 'Modificadores al personaje';

  @override
  String get appearanceTitle => 'Personalización';

  @override
  String get appearanceReset => 'Restablecer';

  @override
  String get appearanceResetDone => 'Personalización restablecida.';

  @override
  String get appearanceSectionPalette => 'Paleta';

  @override
  String get appearanceSectionMode => 'Modo';

  @override
  String get appearanceModeDark => 'Oscuro';

  @override
  String get appearanceModeLight => 'Claro';

  @override
  String get appearanceModeSystem => 'Sistema';

  @override
  String get appearanceSectionTitleFont => 'Fuente de títulos';

  @override
  String get appearanceSectionBodyFont => 'Fuente de texto';

  @override
  String get appearanceTitleFontSample => 'La cripta del rey olvidado';

  @override
  String get appearanceBodyFontSampleGeneric => 'Tira 2d6 + 3: el resultado es 11.';

  @override
  String get appearanceSectionTextSize => 'Tamaño de texto';

  @override
  String get appearanceTextSizeNormal => 'Normal';

  @override
  String get appearanceTextSizeLarge => 'Grande';

  @override
  String get appearanceTextSizeExtraLarge => 'Muy grande';

  @override
  String get appearanceSectionSurfaces => 'Superficies';

  @override
  String get appearanceTextures => 'Texturas';

  @override
  String get appearanceTexturesHint => 'Un grano muy sutil en los fondos.';

  @override
  String get appearanceSectionMotion => 'Animaciones';

  @override
  String get appearanceMotionAll => 'Todas';

  @override
  String get appearanceMotionReduced => 'Reducidas';

  @override
  String get appearanceMotionHint =>
      'Con «Reducidas» los efectos no se animan: se muestra directamente su resultado.';

  @override
  String get appearanceSectionUnits => 'Unidades';

  @override
  String get appearanceUnitsMetric => 'Métricas (m, kg)';

  @override
  String get appearanceUnitsImperial => 'Imperiales (pies, lb)';

  @override
  String appearancePaletteSemantics(String name) {
    return 'Paleta $name';
  }

  @override
  String get appearancePaletteSample => 'Aa';

  @override
  String get appearancePaletteOk => 'OK';

  @override
  String get appearanceSectionStyle => 'Estilo';

  @override
  String get appearanceStyleNotebook => 'Cuaderno';

  @override
  String get appearanceStyleNotebookHint =>
      'Cuadrícula tenue, tarjetas con marco y casillas que se tachan.';

  @override
  String get appearanceStyleSignage => 'Señalética';

  @override
  String get appearanceStyleSignageHint =>
      'Tarjetas rellenas, números grandes e íconos con el color de su significado.';

  @override
  String get appearanceSectionMeanings => 'Colores de significado';

  @override
  String get appearanceMeaningDamage => 'Daño';

  @override
  String get appearanceMeaningHealing => 'Curación';

  @override
  String get appearanceMeaningMagic => 'Magia';

  @override
  String get appearanceMeaningPending => 'Pendiente';

  @override
  String get appearanceMeaningsHint => 'Significan lo mismo en todas las paletas.';

  @override
  String get libraryCategoryRules => 'Reglas';

  @override
  String get libraryCategoryAdventure => 'Aventuras';

  @override
  String get libraryCategorySupplement => 'Suplementos';

  @override
  String get libraryCategoryHomebrew => 'Homebrew';

  @override
  String get libraryCategoryOther => 'Otros';

  @override
  String get libraryTitle => 'Biblioteca';

  @override
  String get libraryUpload => 'Subir PDF';

  @override
  String get libraryAdded => 'Documento añadido a la biblioteca.';

  @override
  String get libraryDeleteTitle => 'Eliminar documento';

  @override
  String libraryDeleteMessage(String title) {
    return '¿Seguro que quieres eliminar \"$title\" de la biblioteca para todos?';
  }

  @override
  String get libraryDelete => 'Eliminar';

  @override
  String get libraryDeleted => 'Documento eliminado.';

  @override
  String libraryDownloaded(String title) {
    return '\"$title\" ya está disponible sin conexión.';
  }

  @override
  String get libraryOpenNoApp => 'No hay ninguna aplicación para abrir PDF en este dispositivo.';

  @override
  String get libraryOpenFailed => 'No se pudo abrir el documento con otra aplicación.';

  @override
  String get libraryViewInApp => 'Ver en la app';

  @override
  String get libraryDownloadRemoved => 'Descarga eliminada.';

  @override
  String get libraryRecommended => 'Documento recomendado.';

  @override
  String get libraryUnrecommended => 'Ya no está recomendado.';

  @override
  String get libraryOfflineBanner => 'Sin conexión: solo se muestran los documentos descargados.';

  @override
  String get librarySearchHint => 'Buscar documentos';

  @override
  String get libraryFilterRecommended => 'Recomendados';

  @override
  String get libraryFilterAll => 'Todas';

  @override
  String get libraryEmptyLibrary => 'La biblioteca aún no tiene documentos';

  @override
  String get libraryEmptyFilter => 'Ningún documento coincide con el filtro';

  @override
  String libraryPagesShort(int count) {
    return '$count págs.';
  }

  @override
  String get libraryStatusIdle => 'No descargado';

  @override
  String get libraryStatusDownloading => 'Descargando…';

  @override
  String get libraryStatusAvailable => 'Disponible sin conexión';

  @override
  String libraryDmNote(String note, String gm) {
    return 'Nota del $gm: $note';
  }

  @override
  String get libraryRemoveRecommended => 'Quitar de recomendados';

  @override
  String get libraryRecommendInCampaign => 'Recomendar en la campaña';

  @override
  String get libraryDownload => 'Descargar';

  @override
  String get libraryCancelDownload => 'Cancelar descarga';

  @override
  String get libraryRemoveDownload => 'Eliminar descarga';

  @override
  String get libraryFormTitle => 'Nuevo documento';

  @override
  String get libraryFormTitleField => 'Título';

  @override
  String get libraryFormTitleRequired => 'Escribe un título.';

  @override
  String get libraryFormDescription => 'Descripción (opcional)';

  @override
  String get libraryFormCategory => 'Categoría';

  @override
  String get libraryCancel => 'Cancelar';

  @override
  String get libraryFormSubmit => 'Subir';

  @override
  String get libraryDocumentDefaultTitle => 'Documento';

  @override
  String get libraryPanelLoadFailed => 'No se pudo cargar. Reintentar';

  @override
  String get libraryPanelEmptyTitle => 'Sin documentos';

  @override
  String get libraryPanelEmptyMessage => 'Sube PDF a la biblioteca para leerlos desde la mesa.';

  @override
  String get libraryPanelSearchHint => 'Buscar documento';

  @override
  String get libraryPanelRecommendedHeading => 'Recomendados para la campaña';

  @override
  String get libraryPanelLibraryHeading => 'Biblioteca';

  @override
  String get libraryPanelNoMatches => 'Ningún documento coincide con la búsqueda.';

  @override
  String libraryPanelPages(int count) {
    return '$count páginas';
  }

  @override
  String get libraryGoToPage => 'Ir a la página';

  @override
  String libraryPageRange(int count) {
    return 'De 1 a $count';
  }

  @override
  String get libraryGo => 'Ir';

  @override
  String get libraryBackToList => 'Volver a la lista';

  @override
  String get libraryPreviousPage => 'Página anterior';

  @override
  String get libraryJumpToPage => 'Ir a una página';

  @override
  String get libraryNextPage => 'Página siguiente';

  @override
  String get libraryZoomOut => 'Alejar';

  @override
  String get libraryZoomIn => 'Acercar';

  @override
  String get libraryOpenInTab => 'Abrir en una pestaña';

  @override
  String get libraryPdfOpenFailed => 'No se pudo abrir el documento.';

  @override
  String get libraryPdfSearchTooltip => 'Buscar en el documento (Ctrl+F)';

  @override
  String get libraryPdfOpening => 'Abriendo…';

  @override
  String get libraryPdfSearching => 'Buscando…';

  @override
  String get libraryPdfNoResults => 'Sin resultados';

  @override
  String get libraryPdfSearchHint => 'Buscar en el documento';

  @override
  String get libraryPdfPrevious => 'Anterior (Shift+Enter)';

  @override
  String get libraryPdfNext => 'Siguiente (Enter)';

  @override
  String get libraryPdfClose => 'Cerrar (Esc)';

  @override
  String get levelUpContinue => 'Continuar';

  @override
  String get titleFontSameAsBody => 'Igual que el texto';

  @override
  String get bodyFontSystem => 'Fuente del sistema';

  @override
  String get paletteEmberName => 'Nebulosa';

  @override
  String get paletteEmberDescription => 'Grafito con un toque violeta y acento lavanda.';

  @override
  String get paletteGraphiteName => 'Ónix';

  @override
  String get paletteGraphiteDescription => 'Gris neutro con acento blanco hueso. La más sobria.';

  @override
  String get paletteGoldName => 'Ámbar';

  @override
  String get paletteGoldDescription => 'Marrón cálido con acento cobre.';

  @override
  String get paletteForestName => 'Abismo';

  @override
  String get paletteForestDescription => 'Verde muy oscuro con acento turquesa.';

  @override
  String get paletteArcaneName => 'Glaciar';

  @override
  String get paletteArcaneDescription => 'Azul noche con acento hielo.';

  @override
  String get paletteBloodName => 'Sangre de dragón';

  @override
  String get paletteBloodDescription => 'Vino oscuro con acento rubí rosado.';

  @override
  String get brandSemantics => 'OpenTRPG, rol de mesa';

  @override
  String get brandRuby => 'rol de mesa';

  @override
  String get contentErrorRetry => 'Reintentar';

  @override
  String dmOnlyBadge(String gm) {
    return 'Solo $gm';
  }

  @override
  String get floatingPanelHelp => 'Ayuda';

  @override
  String get floatingPanelUnpin => 'Soltar';

  @override
  String get floatingPanelPin => 'Fijar al costado';

  @override
  String get floatingPanelClose => 'Cerrar';

  @override
  String get infiniteScrollRetry => 'Reintentar';

  @override
  String get offlineNeedsConnection => 'Necesitas conexión';

  @override
  String get offlineAgeMoment => 'hace un momento';

  @override
  String offlineAgeMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String offlineAgeHours(int count) {
    return 'hace $count h';
  }

  @override
  String offlineAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String offlineBanner(String age) {
    return 'Sin conexión · datos de $age';
  }

  @override
  String get selectionGridDetail => 'Ver detalle';

  @override
  String get sourceChipHomebrew => 'Campaña';

  @override
  String catalogProvenancePage(String page) {
    return 'pág. $page';
  }

  @override
  String get breakdownEmpty => 'Sin desglose disponible.';

  @override
  String get breakdownTotal => 'Total';

  @override
  String get statValueHint => 'Ver desglose';

  @override
  String get moneyBreakdownTitle => 'Monedas';

  @override
  String get moneyBreakdownHint => 'Ver las monedas';

  @override
  String requirementUnmet(String label) {
    return 'Falta: $label';
  }

  @override
  String requirementUnmetReason(String label, String reason) {
    return 'Falta: $label ($reason)';
  }

  @override
  String requirementJudged(String label, String gm) {
    return '$label · Lo decide el $gm';
  }

  @override
  String requirementUnknown(String label) {
    return '$label · Sin datos';
  }

  @override
  String requirementMetSemantics(String label) {
    return 'Cumple: $label';
  }

  @override
  String requirementJudgedSemantics(String label, String gm) {
    return 'Lo decide el $gm: $label';
  }

  @override
  String requirementUnknownSemantics(String label) {
    return 'Sin datos: $label';
  }

  @override
  String get triggerLinePrefix => 'Se activa: ';

  @override
  String elementUsesPrefix(int current) {
    return 'Usos: $current de ';
  }

  @override
  String get sessionsStatusScheduled => 'Programada';

  @override
  String get sessionsStatusCancelled => 'Cancelada';

  @override
  String get sessionsStatusDone => 'Hecha';

  @override
  String get sessionsRsvpYes => 'Sí';

  @override
  String get sessionsRsvpNo => 'No';

  @override
  String get sessionsRsvpMaybe => 'Quizá';

  @override
  String get sessionsReminderPending => 'Pendiente';

  @override
  String get sessionsReminderSent => 'Enviado';

  @override
  String get sessionsReminderFailed => 'Fallido';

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
    return '$days días';
  }

  @override
  String sessionsOffsetBefore(String duration) {
    return '$duration antes';
  }

  @override
  String sessionsNumber(int number) {
    return 'Sesión $number';
  }

  @override
  String sessionsHeading(int number, String title) {
    return 'Sesión $number · $title';
  }

  @override
  String get sessionsTitle => 'Sesión';

  @override
  String get sessionsErrorBadRequest => 'Los datos de la sesión no son válidos.';

  @override
  String get sessionsErrorForbidden => 'No tienes permiso para hacer eso en esta sesión.';

  @override
  String get sessionsErrorNotFound => 'La sesión no existe o no tienes acceso.';

  @override
  String get sessionsErrorConflict => 'Hubo un conflicto al guardar. Inténtalo de nuevo.';

  @override
  String get sessionsRetry => 'Reintentar';

  @override
  String sessionsCountChip(String status, int count) {
    return '$status $count';
  }

  @override
  String sessionsCountPending(int count) {
    return 'Pendientes $count';
  }

  @override
  String get sessionsMyRsvpNone => 'Sin responder';

  @override
  String sessionsMyRsvp(String answer) {
    return 'Tu respuesta: $answer';
  }

  @override
  String get sessionsNew => 'Nueva sesión';

  @override
  String get sessionsViewList => 'Lista';

  @override
  String get sessionsViewCalendar => 'Calendario';

  @override
  String get sessionsUpcoming => 'Próximas';

  @override
  String get sessionsPast => 'Pasadas';

  @override
  String get sessionsNoneUpcoming => 'No hay sesiones programadas.';

  @override
  String get sessionsNonePast => 'Todavía no hay sesiones pasadas.';

  @override
  String get sessionsCalendarMonth => 'Mes';

  @override
  String sessionsCalendarHint(String zone) {
    return 'Toca un día para ver sus sesiones. Zona horaria: $zone.';
  }

  @override
  String sessionsDayEmpty(String date) {
    return 'No hay sesiones el $date.';
  }

  @override
  String get sessionsJournalSearch => 'Buscar en el diario';

  @override
  String get sessionsJournalEmpty => 'El diario está vacío: aún no hay resúmenes de sesiones.';

  @override
  String get sessionsJournalNoResults => 'Ninguna sesión coincide con la búsqueda.';

  @override
  String get sessionsSummaryNone => 'Sin resumen todavía';

  @override
  String get sessionsSummaryEdit => 'Editar resumen';

  @override
  String get sessionsSummaryWrite => 'Escribir resumen';

  @override
  String get sessionsNoticeSent => 'Aviso enviado a los miembros.';

  @override
  String get sessionsDeleteTitle => 'Eliminar sesión';

  @override
  String sessionsDeleteMessage(String title) {
    return '¿Seguro que quieres eliminar \"$title\"? Se borrarán sus respuestas y su resumen.';
  }

  @override
  String get sessionsDelete => 'Eliminar';

  @override
  String get sessionsDeleted => 'Sesión eliminada.';

  @override
  String get sessionsActionsTooltip => 'Acciones de la sesión';

  @override
  String get sessionsMarkedDone => 'Sesión marcada como hecha.';

  @override
  String get sessionsCancelled => 'Sesión cancelada.';

  @override
  String get sessionsRescheduled => 'Sesión reprogramada.';

  @override
  String get sessionsEdit => 'Editar';

  @override
  String get sessionsMarkDone => 'Marcar como hecha';

  @override
  String get sessionsCancel => 'Cancelar sesión';

  @override
  String get sessionsReschedule => 'Volver a programar';

  @override
  String get sessionsNotify => 'Enviar aviso';

  @override
  String sessionsTimeZone(String zone) {
    return 'Zona horaria: $zone';
  }

  @override
  String sessionsDuration(String duration) {
    return 'Duración: $duration';
  }

  @override
  String get sessionsNotes => 'Notas';

  @override
  String get sessionsRsvpSaved => 'Respuesta guardada.';

  @override
  String get sessionsIsCancelled => 'La sesión está cancelada.';

  @override
  String get sessionsRsvpQuestion => '¿Vienes?';

  @override
  String get sessionsCommentLabel => 'Comentario (opcional)';

  @override
  String get sessionsCommentHelper => 'Se envía junto con tu respuesta.';

  @override
  String get sessionsCommentSave => 'Guardar comentario';

  @override
  String get sessionsResponses => 'Respuestas';

  @override
  String get sessionsMemberPending => 'Pendiente';

  @override
  String get sessionsReminders => 'Recordatorios por correo';

  @override
  String get sessionsRemindersEmpty => 'No hay recordatorios pendientes.';

  @override
  String sessionsReminderDelivery(String when) {
    return 'Envío: $when';
  }

  @override
  String get sessionsSummary => 'Resumen';

  @override
  String get sessionsSummaryEmptyDm => 'Sin resumen todavía.';

  @override
  String get sessionsSummaryEmptyPlayer => 'Aún no hay resumen de esta sesión.';

  @override
  String get sessionsNextTitle => 'Próxima sesión';

  @override
  String sessionsConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count confirmados',
      one: '1 confirmado',
    );
    return '$_temp0';
  }

  @override
  String get sessionsOpenTable => 'Abrir la mesa';

  @override
  String get sessionsOpenCampaign => 'Abrir la campaña';

  @override
  String sessionsOpenCharacter(String name) {
    return 'Abrir a $name';
  }

  @override
  String get sessionsNoticeIntro =>
      'Se enviará un correo ahora a los miembros que lo tengan activado.';

  @override
  String get sessionsNoticeSubject => 'Asunto';

  @override
  String get sessionsNoticeSubjectRequired => 'Indica el asunto.';

  @override
  String get sessionsNoticeMessage => 'Mensaje';

  @override
  String get sessionsNoticeMessageRequired => 'Escribe el mensaje.';

  @override
  String get sessionsNoticeSend => 'Enviar';

  @override
  String get sessionsDialogCancel => 'Cancelar';

  @override
  String get sessionsSave => 'Guardar';

  @override
  String get sessionsEditTitle => 'Editar sesión';

  @override
  String sessionsFormDmOnly(String gm) {
    return 'Solo el $gm puede programar sesiones.';
  }

  @override
  String get sessionsPickDateHelp => 'Fecha de la sesión';

  @override
  String sessionsPickTimeHelp(String zone) {
    return 'Hora de la sesión ($zone)';
  }

  @override
  String sessionsZoneUnknown(String zone) {
    return 'No se reconoce la zona horaria $zone.';
  }

  @override
  String get sessionsScheduled => 'Sesión programada.';

  @override
  String get sessionsSaved => 'Sesión guardada.';

  @override
  String get sessionsPreview => 'Vista previa';

  @override
  String get sessionsFieldTitle => 'Título';

  @override
  String get sessionsTitleRequired => 'Escribe un título.';

  @override
  String get sessionsPickDate => 'Elegir fecha';

  @override
  String get sessionsPickTime => 'Elegir hora';

  @override
  String sessionsCampaignZone(String zone) {
    return 'Zona horaria de la campaña: $zone';
  }

  @override
  String get sessionsDateRequired => 'Elige la fecha y la hora.';

  @override
  String get sessionsFieldDuration => 'Duración en minutos (opcional)';

  @override
  String get sessionsDurationRange => 'Entre 1 y 1440 minutos.';

  @override
  String get sessionsFieldLocation => 'Lugar (opcional)';

  @override
  String get sessionsFieldNotes => 'Notas previas (markdown)';

  @override
  String get sessionsUntitled => 'Sin título';

  @override
  String get sessionsSummaryTitle => 'Resumen de la sesión';

  @override
  String sessionsSummaryDmOnly(String gm) {
    return 'Solo el $gm puede editar el resumen.';
  }

  @override
  String get sessionsSummaryRemoved => 'Resumen eliminado.';

  @override
  String get sessionsSummarySaved => 'Resumen guardado.';

  @override
  String get sessionsSummaryField => 'Resumen (markdown)';

  @override
  String get sessionsSummaryHelper => 'Lo leen todos los miembros. Déjalo vacío para borrarlo.';

  @override
  String get sessionsSummaryPreviewEmpty => 'Sin contenido.';

  @override
  String get sessionsSettingsTitle => 'Ajustes del calendario';

  @override
  String get sessionsSettingsZone => 'Zona horaria';

  @override
  String get sessionsUnitHours => 'horas';

  @override
  String get sessionsUnitMinutes => 'minutos';

  @override
  String get sessionsOffsetInvalid => 'Escribe un número mayor que 0.';

  @override
  String get sessionsOffsetMax => 'Como máximo 30 días (720 horas).';

  @override
  String get sessionsOffsetDuplicate => 'Ese recordatorio ya existe.';

  @override
  String sessionsOffsetLimit(int count) {
    return 'Como máximo $count recordatorios.';
  }

  @override
  String get sessionsZoneInvalid =>
      'Zona no reconocida. Usa un identificador IANA, p. ej. Europe/Madrid.';

  @override
  String get sessionsZoneCustom => 'Otra zona (opcional)';

  @override
  String get sessionsZoneCustomHint => 'Por ejemplo Asia/Tokyo';

  @override
  String get sessionsRemindersHint => 'Se envían antes de cada sesión programada.';

  @override
  String get sessionsNoOffsets => 'Sin recordatorios.';

  @override
  String get sessionsOffsetBeforeLabel => 'Antes';

  @override
  String get sessionsOffsetAdd => 'Añadir recordatorio';

  @override
  String get sessionErrorForbidden => 'No tienes permiso para hacer eso en esta campaña.';

  @override
  String get sessionErrorNotFound => 'El personaje o el objeto ya no existe, o no tienes acceso.';

  @override
  String get sessionPickerEmpty => 'No hay personajes activos en la campaña.';

  @override
  String get sessionCancel => 'Cancelar';

  @override
  String get sessionSave => 'Guardar';

  @override
  String get sessionRetry => 'Reintentar';

  @override
  String get sessionShopsError => 'No se pudieron cargar las tiendas. Reintentar';

  @override
  String get sessionStashLootAdded => 'Botín añadido.';

  @override
  String get sessionStashAddTitle => 'Añadir botín';

  @override
  String get sessionStashCatalog => 'Catálogo';

  @override
  String get sessionStashCustom => 'Personalizado';

  @override
  String get sessionStashQuantity => 'Cantidad';

  @override
  String get sessionStashPickItem => 'Elige un objeto';

  @override
  String sessionStashAddItem(String name) {
    return 'Añadir $name';
  }

  @override
  String get sessionStashAddToLoot => 'Añadir al botín';

  @override
  String get sessionComposerTitle => 'Mensaje secreto';

  @override
  String get sessionComposerIntro => 'Solo lo verá el jugador de cada personaje elegido.';

  @override
  String get sessionComposerNoCharacters => 'No hay personajes activos.';

  @override
  String get sessionComposerMessage => 'Mensaje';

  @override
  String get sessionComposerMarkdown => 'Admite markdown';

  @override
  String get sessionComposerSend => 'Enviar';

  @override
  String sessionInboxTo(String name) {
    return 'Para $name';
  }

  @override
  String get sessionInboxClose => 'Cerrar';

  @override
  String sessionInboxFrom(String name) {
    return 'De $name';
  }

  @override
  String sessionInboxTitle(String gm) {
    return 'Mensajes del $gm';
  }

  @override
  String sessionInboxRetry(String error) {
    return '$error Reintentar';
  }

  @override
  String sessionInboxEmpty(String gm) {
    return 'El $gm aún no te ha enviado mensajes.';
  }

  @override
  String sessionInboxItem(String name, String from) {
    return 'Para $name · $from';
  }

  @override
  String sessionStashMoneyAdded(String currency, String Currency) {
    return '$Currency añadido al botín.';
  }

  @override
  String sessionStashMoneyWithdrawn(String currency, String Currency) {
    return '$Currency retirado del botín.';
  }

  @override
  String sessionStashSplitTitle(String currency, String Currency) {
    return 'Repartir $currency';
  }

  @override
  String get sessionStashSplit => 'Repartir';

  @override
  String sessionStashMoneySplit(String currency, String Currency) {
    return '$Currency repartido.';
  }

  @override
  String get sessionStashPlayersCanTake => 'Los jugadores ya pueden tomar objetos del botín.';

  @override
  String sessionStashDmOnly(String gm) {
    return 'Solo el $gm reparte el botín.';
  }

  @override
  String get sessionStashTakeTitle => 'Tomar del botín';

  @override
  String sessionStashTakeMessage(String name) {
    return '¿Pasar \"$name\" a tu inventario?';
  }

  @override
  String get sessionStashTake => 'Tomar';

  @override
  String get sessionStashTaken => 'Añadido a tu inventario.';

  @override
  String get sessionStashGiveTitle => 'Dar a…';

  @override
  String get sessionStashPick => 'Elegir';

  @override
  String sessionStashGiveMessage(String name) {
    return '¿Cuántas unidades de \"$name\"?';
  }

  @override
  String get sessionStashGive => 'Dar';

  @override
  String sessionStashGiven(String name) {
    return 'Entregado a $name.';
  }

  @override
  String get sessionStashUpdated => 'Botín actualizado.';

  @override
  String get sessionStashRemoveTitle => 'Quitar del botín';

  @override
  String sessionStashRemoveMessage(String name) {
    return '¿Quitar \"$name\" del botín del grupo?';
  }

  @override
  String get sessionStashRemove => 'Quitar';

  @override
  String get sessionStashRemoved => 'Quitado del botín.';

  @override
  String get sessionStashTitle => 'Botín del grupo';

  @override
  String sessionStashMoneyAdd(String currency, String Currency) {
    return 'Añadir $currency';
  }

  @override
  String get sessionStashPlayersTake => 'Los jugadores pueden tomar objetos';

  @override
  String get sessionStashEmpty => 'El botín está vacío.';

  @override
  String sessionStashCharges(int current, int max) {
    return 'Cargas $current/$max';
  }

  @override
  String get sessionStashEdit => 'Editar';

  @override
  String sessionStashMoneyTitle(String currency, String Currency) {
    return '$Currency del grupo';
  }

  @override
  String sessionStashGoldInvalid(String unit) {
    return 'Indica una cantidad en $unit';
  }

  @override
  String sessionStashGoldAmount(String unit) {
    return 'Cantidad ($unit)';
  }

  @override
  String get sessionStashGoldNegative => 'Negativa para retirar';

  @override
  String get sessionStashQuantityInvalid => 'Introduce un número de 1 en adelante.';

  @override
  String get sessionStashNotes => 'Notas';

  @override
  String get sessionDmRollsHistory => 'Historial de tiradas';

  @override
  String get sessionDmRolls => 'Tiradas';

  @override
  String get sessionDmRollsAll => 'Ver todas';

  @override
  String get sessionDmSent => 'Enviado a la mesa';

  @override
  String get sessionDmSentEmpty => 'Aquí verás lo que envíes a la mesa.';

  @override
  String sessionDmSentLine(String title, String character) {
    return '$title → $character';
  }

  @override
  String sessionDmSentAt(String time) {
    return 'Enviado $time';
  }

  @override
  String sessionDmSeenAt(String time) {
    return 'Visto $time';
  }

  @override
  String sessionDmReadAt(String time) {
    return 'Leído $time';
  }

  @override
  String sessionDmCompletedAt(String time) {
    return 'Completado $time';
  }

  @override
  String sessionDmShopOpened(String name) {
    return '$name está abierta.';
  }

  @override
  String sessionDmShopClosed(String name) {
    return '$name está cerrada.';
  }

  @override
  String get sessionDmShops => 'Tiendas';

  @override
  String get sessionDmNoShops => 'Aún no hay tiendas en esta campaña.';

  @override
  String get sessionDmShopOpen => 'Abierta';

  @override
  String get sessionDmShopClosedState => 'Cerrada';

  @override
  String get sessionDmShopOpenTooltip => 'Abrir tienda';

  @override
  String sessionDmRestApproved(String name) {
    return 'Descanso aprobado para $name.';
  }

  @override
  String sessionDmRestRejected(String name) {
    return 'Descanso rechazado para $name.';
  }

  @override
  String get sessionDmReject => 'Rechazar';

  @override
  String get sessionDmApprove => 'Aprobar';

  @override
  String get sessionDmRequestApproved => 'Solicitud aprobada.';

  @override
  String get sessionDmPending => 'Por aprobar';

  @override
  String sessionDmChangeRequests(int count) {
    return 'Ver solicitudes de cambio ($count)';
  }

  @override
  String get sessionDmSeeLess => 'Ver menos';

  @override
  String sessionDmSeeAll(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String get sessionDmReview => 'Revisar';

  @override
  String get sessionPlayerCombat => 'Combate';

  @override
  String get sessionPlayerDetail => 'Detalle';

  @override
  String get sessionPlayerCharacter => 'Personaje';

  @override
  String get sessionPlayerNoCharacter => 'No tienes personaje en esta campaña';

  @override
  String sessionPlayerCreateHint(String gm) {
    return 'Crea uno y envíalo al $gm para que lo active.';
  }

  @override
  String sessionPlayerDraftsHint(String gm) {
    return 'Tus borradores aparecerán aquí cuando el $gm los active.';
  }

  @override
  String get sessionPlayerCreate => 'Crear personaje';

  @override
  String get sessionPlayerDrafts => 'Borradores';

  @override
  String get sessionPlayerOpenShops => 'Tiendas abiertas';

  @override
  String get sessionPlayerNoShops => 'No hay tiendas abiertas.';

  @override
  String elementUsesTitle(String title) {
    return 'Usos de $title';
  }

  @override
  String get availableNowFilter => 'Disponibles ahora';

  @override
  String get conditionedEntryUnavailable => 'No disponible ahora';

  @override
  String get expandableEntryEmpty => 'Sin descripción.';

  @override
  String get campaignRoleOwner => 'Dueño';

  @override
  String campaignRoleDm(String gm) {
    return '$gm';
  }

  @override
  String get campaignRolePlayer => 'Jugador';

  @override
  String get campaignConfirmCancel => 'Cancelar';

  @override
  String get campaignCharactersPlaceholder => 'Elige un personaje para ver su hoja.';

  @override
  String get addMemberTitle => 'Añadir miembro';

  @override
  String get addMemberSearchHint => 'Buscar por correo o nombre';

  @override
  String get addMemberMinChars => 'Escribe al menos 2 caracteres para buscar.';

  @override
  String get addMemberNoResults => 'No se encontraron usuarios.';

  @override
  String addMemberAsRole(String role) {
    return 'Se añadirá como $role.';
  }

  @override
  String get addMemberCancel => 'Cancelar';

  @override
  String get archiveErrorForbidden =>
      'Solo el propietario de la campaña o un administrador pueden exportarla.';

  @override
  String get archiveErrorTooLarge => 'El archivo es demasiado grande para este servidor.';

  @override
  String get archiveProgressPreparing => 'Preparando…';

  @override
  String get archiveExportTitle => 'Exportando la campaña';

  @override
  String archiveExported(String size) {
    return 'Campaña exportada ($size).';
  }

  @override
  String get archiveReadingTitle => 'Leyendo el archivo';

  @override
  String get archiveImportingTitle => 'Importando la campaña';

  @override
  String archiveImported(String name) {
    return 'Campaña «$name» importada.';
  }

  @override
  String archivePreviewTitle(String name) {
    return 'Importar «$name»';
  }

  @override
  String get archivePreviewIntro =>
      'Se crea una campaña nueva y tú quedas como propietario. Los usuarios no viajan: después asignas cada personaje a un miembro.';

  @override
  String get archivePreviewContent => 'Contenido';

  @override
  String archivePreviewUnassigned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personajes quedarán sin asignar.',
      one: '1 personaje quedará sin asignar.',
    );
    return '$_temp0';
  }

  @override
  String get archivePreviewPacks => 'Paquetes de contenido';

  @override
  String get archivePreviewMissingPacks =>
      'Este servidor no tiene todos los paquetes de contenido de la campaña. Puedes importarla igualmente: lo que dependa de ellos aparecerá para sustituirlo.';

  @override
  String get archivePreviewCancel => 'Cancelar';

  @override
  String get archivePreviewImportWithoutPacks => 'Importar sin esos paquetes';

  @override
  String get archivePreviewImport => 'Importar';

  @override
  String get archivePackInstalled => 'Instalado';

  @override
  String get archivePackMissing => 'Falta en este servidor';

  @override
  String archivePackVersion(String version) {
    return 'Aquí tienes la versión $version';
  }

  @override
  String get archiveCountCharacters => 'Personajes';

  @override
  String get archiveCountCharacterItems => 'Objetos de personajes';

  @override
  String get archiveCountItemTemplates => 'Objetos propios';

  @override
  String get archiveCountShops => 'Tiendas';

  @override
  String get archiveCountStashItems => 'Objetos del alijo';

  @override
  String get archiveCountTransactions => 'Transacciones';

  @override
  String get archiveCountLore => 'Entradas de lore';

  @override
  String get archiveCountMaps => 'Mapas';

  @override
  String get archiveCountMapPins => 'Puntos de mapa';

  @override
  String get archiveCountSessions => 'Sesiones';

  @override
  String get archiveCountMessages => 'Mensajes secretos';

  @override
  String get archiveCountCampaignDocuments => 'Documentos recomendados';

  @override
  String get archiveCountFiles => 'Ficheros';

  @override
  String get assignCharactersTitle => 'Asignar personajes';

  @override
  String assignCharactersNpc(String name) {
    return '$name queda como PNJ.';
  }

  @override
  String assignCharactersAssigned(String name) {
    return '$name asignado.';
  }

  @override
  String get assignCharactersOnlyPlayers => 'Solo se puede asignar a un jugador de la campaña.';

  @override
  String get assignCharactersIntro =>
      'Elige qué jugador lleva cada personaje. Quien lo llevaba en el otro servidor aparece solo como pista.';

  @override
  String get assignCharactersNoPlayers =>
      'Aún no hay jugadores en la campaña: invítalos desde Miembros y vuelve aquí.';

  @override
  String get assignCharactersInvite => 'Invitar jugadores';

  @override
  String get assignCharactersAllAssigned => 'Todos los personajes tienen jugador.';

  @override
  String assignCharactersPrevious(String name) {
    return 'Antes lo llevaba $name';
  }

  @override
  String get assignCharactersPlayerLabel => 'Jugador';

  @override
  String get assignCharactersLeaveNpc => 'Dejar como PNJ';

  @override
  String get assignCharactersFinish => 'Ir a la campaña';

  @override
  String unassignedBannerText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personajes sin asignar',
      one: '1 personaje sin asignar',
    );
    return '$_temp0';
  }

  @override
  String get unassignedBannerAction => 'Asignar';

  @override
  String get transferOwnershipTitle => 'Transferir propiedad';

  @override
  String get transferOwnershipNoMembers =>
      'Añade antes a otro miembro de la campaña para poder transferirle la propiedad.';

  @override
  String get transferOwnershipClose => 'Cerrar';

  @override
  String get transferOwnershipBadTarget => 'El destino debe ser otro miembro de la campaña.';

  @override
  String get transferOwnershipNewOwner => 'Nuevo dueño';

  @override
  String get transferOwnershipMyRole => 'Tu rol después de transferir';

  @override
  String get transferOwnershipCancel => 'Cancelar';

  @override
  String get transferOwnershipSubmit => 'Transferir';

  @override
  String membersInvitationSent(String name, String role) {
    return 'Invitación enviada a $name como $role.';
  }

  @override
  String get membersAlreadyMember =>
      'Esa persona ya es miembro o ya tiene una invitación pendiente.';

  @override
  String membersInvitationCancelled(String name) {
    return 'Invitación a $name cancelada.';
  }

  @override
  String get membersRoleUpdated => 'Rol actualizado.';

  @override
  String membersRemoved(String name) {
    return '$name ya no es miembro de la campaña.';
  }

  @override
  String get membersCannotRemoveOwner => 'No se puede quitar al dueño de la campaña.';

  @override
  String get membersInvite => 'Invitar';

  @override
  String get membersPendingInvitations => 'Invitaciones pendientes';

  @override
  String membersInvitedBy(String role, String name) {
    return '$role · invitó $name';
  }

  @override
  String get membersCancelInvitation => 'Cancelar invitación';

  @override
  String membersYou(String name) {
    return '$name (tú)';
  }

  @override
  String get membersChangeRole => 'Cambiar rol';

  @override
  String get membersRemove => 'Quitar';

  @override
  String membersRoleOf(String name) {
    return 'Rol de $name';
  }

  @override
  String campaignFormSystem(String name) {
    return 'Sistema de juego: $name';
  }

  @override
  String get campaignFormSystemLabel => 'Sistema de juego';

  @override
  String get campaignFormName => 'Nombre';

  @override
  String get campaignFormNameRequired => 'Introduce un nombre';

  @override
  String get campaignFormDescription => 'Descripción';

  @override
  String get campaignFormCancel => 'Cancelar';

  @override
  String get campaignInvalidData => 'Datos no válidos. Revisa el nombre y la descripción.';

  @override
  String get campaignsNew => 'Nueva campaña';

  @override
  String get campaignsCreate => 'Crear';

  @override
  String get campaignsCreated => 'Campaña creada.';

  @override
  String get campaignsRetry => 'Reintentar';

  @override
  String get campaignsEmptyTitle => 'Aún no tienes campañas';

  @override
  String campaignsEmptyMessage(String gm) {
    return 'Crea una para dirigirla o importa una que ya tengas. Si tu $gm te invita, la verás aquí.';
  }

  @override
  String get campaignsImport => 'Importar campaña';

  @override
  String get campaignsYours => 'Tus campañas';

  @override
  String campaignCardToApprove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count por aprobar',
      one: '1 por aprobar',
    );
    return '$_temp0';
  }

  @override
  String campaignCardToDo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count para hacer',
      one: '1 para hacer',
    );
    return '$_temp0';
  }

  @override
  String get campaignCardDm => 'Diriges';

  @override
  String campaignCardDmPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadores',
      one: '1 jugador',
    );
    return 'Diriges · $_temp0';
  }

  @override
  String get campaignCardPlayer => 'Jugador';

  @override
  String get campaignCardPlayerNoCharacter => 'Jugador · sin personaje';

  @override
  String campaignInvitationJoined(String name) {
    return 'Te has unido a $name.';
  }

  @override
  String get campaignInvitationGone => 'La invitación ya no existe.';

  @override
  String get campaignInvitationAlreadyMember => 'Ya eres miembro de esta campaña.';

  @override
  String get campaignInvitationDeclined => 'Invitación rechazada.';

  @override
  String campaignInvitationTitle(String name) {
    return 'Invitación a $name';
  }

  @override
  String campaignInvitationBody(String name, String role) {
    return '$name te invita como $role.';
  }

  @override
  String get campaignInvitationDecline => 'Rechazar';

  @override
  String get campaignInvitationAccept => 'Aceptar';

  @override
  String campaignGeneralMeta(String owner, String role) {
    return 'Dueño: $owner · Tu rol: $role';
  }

  @override
  String campaignGeneralSystem(String name) {
    return 'Sistema de juego: $name';
  }

  @override
  String get campaignGeneralSections => 'Secciones';

  @override
  String get campaignSectionCharacters => 'Personajes';

  @override
  String get campaignSectionLore => 'Lore';

  @override
  String get campaignSectionMaps => 'Mapas';

  @override
  String get campaignSectionSessions => 'Sesiones';

  @override
  String get campaignSectionJournal => 'Diario';

  @override
  String get campaignSectionMembers => 'Miembros';

  @override
  String get campaignSectionShops => 'Tiendas';

  @override
  String get campaignSectionLibrary => 'Biblioteca';

  @override
  String get campaignSectionItems => 'Objetos';

  @override
  String get campaignSectionSettings => 'Ajustes';

  @override
  String get campaignSectionLorePlaceholder => 'Elige una entrada para leerla.';

  @override
  String get campaignSectionMapsPlaceholder => 'Elige un mapa para verlo.';

  @override
  String get campaignSectionRetry => 'Reintentar';

  @override
  String get campaignSettingsEditTitle => 'Editar campaña';

  @override
  String get campaignSettingsSave => 'Guardar';

  @override
  String get campaignSettingsUpdated => 'Campaña actualizada.';

  @override
  String get campaignSettingsCalendarSaved => 'Ajustes del calendario guardados.';

  @override
  String get campaignSettingsCalendarInvalid => 'Zona horaria o recordatorios no válidos.';

  @override
  String campaignSettingsOwnershipTransferred(String name) {
    return 'Propiedad transferida a $name.';
  }

  @override
  String get campaignSettingsLeaveTitle => 'Salir de la campaña';

  @override
  String campaignSettingsLeaveMessage(String name) {
    return '¿Seguro que quieres salir de \"$name\"? Perderás el acceso a ella.';
  }

  @override
  String get campaignSettingsLeaveConfirm => 'Salir';

  @override
  String get campaignSettingsLeft => 'Has salido de la campaña.';

  @override
  String get campaignSettingsOwnerMustTransfer =>
      'El dueño debe transferir la propiedad antes de salir.';

  @override
  String get campaignSettingsDeleteTitle => 'Eliminar campaña';

  @override
  String campaignSettingsDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? Se borrarán todos sus datos y no se puede deshacer.';
  }

  @override
  String get campaignSettingsDeleteConfirm => 'Eliminar';

  @override
  String get campaignSettingsDeleted => 'Campaña eliminada.';

  @override
  String campaignSettingsMeta(String owner, String role) {
    return 'Dueño: $owner · Tu rol: $role';
  }

  @override
  String get campaignSettingsNoDescription => 'Esta campaña no tiene descripción.';

  @override
  String campaignSettingsTimeZone(String zone) {
    return 'Zona horaria: $zone';
  }

  @override
  String get campaignSettingsNoReminders => 'Sin recordatorios por correo.';

  @override
  String campaignSettingsReminders(String list) {
    return 'Recordatorios: $list.';
  }

  @override
  String get campaignSettingsCalendarTooltip => 'Ajustes del calendario';

  @override
  String get campaignSettingsDocuments => 'Documentos recomendados';

  @override
  String get campaignSettingsEdit => 'Editar';

  @override
  String get campaignSettingsExport => 'Exportar campaña';

  @override
  String get campaignSettingsTransfer => 'Transferir propiedad';

  @override
  String get campaignSettingsDelete => 'Eliminar campaña';

  @override
  String get campaignSettingsLeave => 'Salir de la campaña';

  @override
  String campaignShellRemoved(String campaign) {
    return 'Ya no eres parte de $campaign';
  }

  @override
  String get campaignShellView => 'Ver';

  @override
  String campaignShellDmMessage(String gm) {
    return 'Mensaje del $gm';
  }

  @override
  String campaignShellActivateAccepted(String character, String suffix, String gm) {
    return 'El $gm aceptó tu personaje $character$suffix';
  }

  @override
  String campaignShellActivateRejected(String character, String suffix, String gm) {
    return 'El $gm rechazó tu personaje $character$suffix';
  }

  @override
  String campaignShellRequestAccepted(String type, String character, String suffix, String gm) {
    return 'El $gm aceptó tu solicitud ($type) de $character$suffix';
  }

  @override
  String campaignShellRequestRejected(String type, String character, String suffix, String gm) {
    return 'El $gm rechazó tu solicitud ($type) de $character$suffix';
  }

  @override
  String get campaignShellMenuChangeRequests => 'Solicitudes de cambio';

  @override
  String get campaignShellMenuTransactions => 'Transacciones';

  @override
  String get campaignShellMenuSettings => 'Ajustes de la campaña';

  @override
  String get campaignShellMenuDocuments => 'Documentos recomendados';

  @override
  String get campaignShellDefaultName => 'Campaña';

  @override
  String get campaignShellHomeTooltip => 'Campañas';

  @override
  String get campaignShellMoreOptions => 'Más opciones';

  @override
  String get campaignShellRetry => 'Reintentar';

  @override
  String campaignShellRoleDm(String gm) {
    return 'Mesa del $gm';
  }

  @override
  String get campaignShellRolePlayer => 'Jugador';

  @override
  String get campaignShellMessages => 'Mensajes';

  @override
  String get campaignShellToApprove => 'Por aprobar';

  @override
  String campaignShellNavDm(String gm) {
    return 'Mesa del $gm';
  }

  @override
  String get campaignShellNavPlayer => 'Mi sesión';

  @override
  String get campaignShellNavCharacters => 'Personajes';

  @override
  String get campaignShellNavGeneral => 'Campaña';

  @override
  String get sheetEditorTitle => 'Editar hoja';

  @override
  String get sheetEditorRetry => 'Reintentar';

  @override
  String get notesTabNotes => 'Notas';

  @override
  String get notesTabNoNotes => 'Sin notas.';

  @override
  String get notesTabBackstory => 'Historia del personaje';

  @override
  String get notesTabNoBackstory => 'Sin historia.';

  @override
  String get changeOwnerCurrent => 'Actual';

  @override
  String changeOwnerTitle(String name) {
    return 'Jugador de $name';
  }

  @override
  String get changeOwnerNoPlayers => 'No hay jugadores en la campaña.';

  @override
  String get changeOwnerNpc => 'Convertir en PNJ';

  @override
  String get changeOwnerCancel => 'Cancelar';

  @override
  String measuresError(String label, int min, int max, String unit) {
    return '$label debe ser un número entero entre $min y $max $unit';
  }

  @override
  String get measuresHeightLabel => 'La altura';

  @override
  String get measuresWeightLabel => 'El peso';

  @override
  String get heightWeightTitle => 'Altura y peso';

  @override
  String get newCharacterTitle => 'Nuevo personaje';

  @override
  String get newCharacterName => 'Nombre';

  @override
  String get newCharacterNameRequired => 'Introduce un nombre';

  @override
  String get newCharacterFor => 'Para';

  @override
  String get newCharacterNpc => 'PNJ (sin jugador)';

  @override
  String get newCharacterCancel => 'Cancelar';

  @override
  String get newCharacterCreate => 'Crear';

  @override
  String get characterAvatarPick => 'Elegir de la galería';

  @override
  String get characterAvatarRemove => 'Quitar retrato';

  @override
  String get characterAvatarUpdated => 'Retrato actualizado.';

  @override
  String get characterAvatarRemoved => 'Retrato eliminado.';

  @override
  String get characterAvatarChange => 'Cambiar retrato';

  @override
  String get characterDetailInventory => 'Inventario';

  @override
  String get characterDetailNotes => 'Notas';

  @override
  String get characterDetailSession => 'Sesión';

  @override
  String get charactersTabNew => 'Nuevo personaje';

  @override
  String get charactersTabRetry => 'Reintentar';

  @override
  String get charactersTabCreated => 'Personaje creado.';

  @override
  String get charactersTabEmptyTitle => 'Aún no hay personajes en esta campaña';

  @override
  String get charactersTabEmptyMessage =>
      'Crea el tuyo con \"Nuevo personaje\": el asistente te guía paso a paso.';

  @override
  String get charactersTabMore => 'Más opciones';

  @override
  String get charactersTabQuick => 'Crear rápido (PNJ)';

  @override
  String get charactersTabMine => 'Tus personajes';

  @override
  String get charactersTabParty => 'El grupo';

  @override
  String get charactersTabNpcs => 'PNJ';

  @override
  String get characterCardNpc => 'PNJ';

  @override
  String get characterCardNoPlayer => 'Sin jugador';

  @override
  String characterCardPlayer(String name) {
    return 'Jugador: $name';
  }

  @override
  String get characterCardUnknown => 'Desconocido';

  @override
  String get characterPageTitle => 'Personaje';

  @override
  String get characterPageRetry => 'Reintentar';

  @override
  String get characterPageDeleteTitle => 'Eliminar personaje';

  @override
  String characterPageDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar a \"$name\"? No se puede deshacer.';
  }

  @override
  String get characterPageDeleteConfirm => 'Eliminar';

  @override
  String get characterPageDeleted => 'Personaje eliminado.';

  @override
  String characterPageOwnerNpc(String name) {
    return '$name es ahora un PNJ.';
  }

  @override
  String characterPageOwnerChanged(String name, String owner) {
    return '$name es ahora de $owner.';
  }

  @override
  String characterPageSubmitted(String gm) {
    return 'Enviado al $gm para aprobación';
  }

  @override
  String get characterPageActivated => 'Personaje activado.';

  @override
  String get characterPageTabCombat => 'Combate';

  @override
  String get characterPageTabDetail => 'Detalle';

  @override
  String get characterPageMenuOwner => 'Cambiar jugador';

  @override
  String get characterPageMenuDelete => 'Eliminar';

  @override
  String get characterHeaderNpc => 'PNJ';

  @override
  String get characterHeaderPlayer => 'Jugador';

  @override
  String characterHeaderPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solicitudes pendientes',
      one: '1 solicitud pendiente',
    );
    return '$_temp0';
  }

  @override
  String get characterHeaderEdit => 'Editar hoja';

  @override
  String characterHeaderSubmit(String gm) {
    return 'Enviar al $gm';
  }

  @override
  String get characterHeaderActivate => 'Activar';

  @override
  String get characterDiceTooltip => 'Dados';

  @override
  String get desktopLocationApp => 'OpenTRPG';

  @override
  String get desktopLocationCampaigns => 'Campañas';

  @override
  String get desktopLocationCompendium => 'Compendio';

  @override
  String get desktopLocationDice => 'Dados';

  @override
  String get desktopLocationDocument => 'Documento';

  @override
  String get desktopLocationLibrary => 'Biblioteca';

  @override
  String get desktopLocationProfile => 'Perfil';

  @override
  String get desktopLocationCustomization => 'Personalización';

  @override
  String get desktopLocationAttributions => 'Atribuciones';

  @override
  String get desktopLocationPacks => 'Paquetes';

  @override
  String get desktopLocationUsers => 'Usuarios';

  @override
  String get desktopLocationCharacter => 'Personaje';

  @override
  String get desktopLocationCampaign => 'Campaña';

  @override
  String get desktopLocationCombatAndMap => 'Combate y mapa';

  @override
  String desktopLocationDmTable(String gm) {
    return 'Mesa del $gm';
  }

  @override
  String get desktopLocationMySession => 'Mi sesión';

  @override
  String get desktopLocationCombat => 'Combate';

  @override
  String get desktopLocationToApprove => 'Por aprobar';

  @override
  String get desktopLocationChangeRequests => 'Solicitudes de cambio';

  @override
  String get desktopLocationNewCharacter => 'Nuevo personaje';

  @override
  String get desktopLocationCharacters => 'Personajes';

  @override
  String get desktopLocationMap => 'Mapa';

  @override
  String get desktopLocationNewEntry => 'Nueva entrada';

  @override
  String get desktopLocationEntry => 'Entrada';

  @override
  String get desktopLocationNewSession => 'Nueva sesión';

  @override
  String get desktopLocationJournal => 'Diario';

  @override
  String get desktopLocationSession => 'Sesión';

  @override
  String get desktopLocationShop => 'Tienda';

  @override
  String get desktopLocationTransactions => 'Transacciones';

  @override
  String get desktopLocationAssignCharacters => 'Asignar personajes';

  @override
  String get desktopTabNew => 'Pestaña nueva (Ctrl+T)';

  @override
  String get desktopTabDuplicate => 'Duplicar';

  @override
  String get desktopTabCloseOthers => 'Cerrar las demás';

  @override
  String get desktopTabClose => 'Cerrar';

  @override
  String get desktopTabCloseTooltip => 'Cerrar (Ctrl+W)';

  @override
  String get desktopSidebarCampaigns => 'Campañas';

  @override
  String desktopSidebarDmTable(String gm) {
    return 'Mesa del $gm';
  }

  @override
  String get desktopSidebarMySession => 'Mi sesión';

  @override
  String get desktopSidebarGroupGame => 'Partida';

  @override
  String get desktopSidebarGroupWorld => 'Mundo';

  @override
  String get desktopSidebarGroupTrade => 'Comercio';

  @override
  String get desktopSidebarGroupReference => 'Consulta';

  @override
  String get desktopSidebarGroupCampaign => 'Campaña';

  @override
  String get desktopSidebarCombatAndMap => 'Combate y mapa';

  @override
  String get desktopSidebarCompendium => 'Compendio';

  @override
  String get desktopSidebarDice => 'Dados';

  @override
  String get desktopSidebarLibrary => 'Biblioteca';

  @override
  String get desktopSidebarProfile => 'Perfil';

  @override
  String get desktopSidebarFold => 'Plegar la barra';

  @override
  String get desktopSidebarFoldTooltip => 'Plegar la barra (Ctrl+B)';

  @override
  String get desktopSidebarUnfoldTooltip => 'Desplegar la barra (Ctrl+B)';

  @override
  String get desktopPickerChoose => 'Elige una campaña';

  @override
  String get desktopPickerAll => 'Todas las campañas';

  @override
  String get desktopPickerChange => 'Cambiar de campaña';

  @override
  String get desktopItemOpenHere => 'Abrir aquí';

  @override
  String get desktopItemOpenNewTab => 'Abrir en una pestaña nueva';

  @override
  String get diceErrorEmpty => 'Escribe una expresión de dados, por ejemplo 2d6+3.';

  @override
  String get diceErrorIncomplete =>
      'La expresión está incompleta: falta un valor junto a un signo.';

  @override
  String get diceErrorTooManyParts => 'La expresión tiene demasiadas partes (máximo 20).';

  @override
  String diceErrorNumberTooBig(String term) {
    return 'El número \"$term\" es demasiado grande.';
  }

  @override
  String diceErrorInvalidPart(String term) {
    return '\"$term\" no es una parte válida. Usa NdM, números, kh, kl, r, adv o dis.';
  }

  @override
  String get diceErrorCount => 'Puedes tirar entre 1 y 100 dados por parte.';

  @override
  String get diceErrorSides => 'Los dados deben tener entre 2 y 1000 caras.';

  @override
  String diceErrorUnknownModifier(String term, String rest) {
    return '\"$term\" tiene un modificador desconocido: \"$rest\".';
  }

  @override
  String diceErrorNoNumber(String name) {
    return '\"$name\" no admite un número.';
  }

  @override
  String get diceErrorAdvantageRepeated => 'No puedes combinar ventaja y desventaja varias veces.';

  @override
  String diceErrorNeedsNumber(String name) {
    return 'El modificador \"$name\" necesita un número, por ejemplo ${name}2.';
  }

  @override
  String get diceErrorKeepHighestTwice => '\"kh\" aparece dos veces.';

  @override
  String get diceErrorKeepLowestTwice => '\"kl\" aparece dos veces.';

  @override
  String get diceErrorRerollTwice => '\"r\" aparece dos veces.';

  @override
  String get diceErrorKeepBoth => 'No puedes combinar \"kh\" y \"kl\" en la misma parte.';

  @override
  String diceErrorKeepRange(int count, String term) {
    return 'Solo puedes quedarte con entre 1 y $count dados en \"$term\".';
  }

  @override
  String diceErrorRerollRange(int reroll, int max, String term) {
    return '\"r$reroll\" debe estar entre 1 y $max en \"$term\".';
  }

  @override
  String get diceTitle => 'Dados';

  @override
  String rollInputTooltip(String expression) {
    return 'Tirar $expression';
  }

  @override
  String diceSettingsPackLoaded(String name) {
    return 'Dados \"$name\" cargados.';
  }

  @override
  String get diceSettingsPackReadFailed => 'No se pudo leer el paquete de dados.';

  @override
  String get diceSettings3dTitle => 'Dados en 3D';

  @override
  String get diceSettings3dSubtitle => 'Al tirar, los dados caen y muestran el resultado';

  @override
  String get diceSettingsPackLoad => 'Cargar paquete de dados';

  @override
  String diceSettingsPackActive(String name) {
    return 'Dados: $name';
  }

  @override
  String get diceSettingsPackHint => 'Un archivo .json con modelos y textura';

  @override
  String get diceSettingsPackChange => 'Tocá para cambiarlo';

  @override
  String get diceSettingsPackRemove => 'Volver a los dados de la app';

  @override
  String get dicePackNotJson => 'El archivo no es un paquete de dados (JSON).';

  @override
  String get dicePackMissingParts => 'Al paquete le faltan los dados o la textura.';

  @override
  String get dicePackNoDice => 'El paquete no trae ningún dado.';

  @override
  String get dicePackBadTexture => 'No se pudo leer la textura del paquete.';

  @override
  String get dicePackDefaultName => 'Paquete de dados';

  @override
  String dicePackDieIncomplete(int sides) {
    return 'El d$sides del paquete está incompleto.';
  }

  @override
  String dicePackDieBadTriangles(int sides) {
    return 'El d$sides del paquete tiene triángulos fuera de rango.';
  }

  @override
  String dicePackDieMissingFace(int sides, int value) {
    return 'Al d$sides del paquete le falta la cara $value.';
  }

  @override
  String get diceExpressionLabel => 'Expresión';

  @override
  String get diceClear => 'Borrar';

  @override
  String get diceModeNormal => 'Normal';

  @override
  String get diceModeAdvantage => 'Ventaja';

  @override
  String get diceModeDisadvantage => 'Desventaja';

  @override
  String get diceRoll => 'Tirar';

  @override
  String get diceFavoriteSave => 'Guardar como favorita';

  @override
  String get diceFavoriteInvalid => 'Escribe una expresión válida para guardarla.';

  @override
  String get diceFavorites => 'Favoritas';

  @override
  String get diceFavoriteRemove => 'Quitar de favoritas';

  @override
  String get diceHistory => 'Historial';

  @override
  String get diceHistoryClear => 'Vaciar';

  @override
  String get diceHistoryEmpty => 'Aún no has tirado ningún dado.';

  @override
  String get itemsCancel => 'Cancelar';

  @override
  String get itemsSave => 'Guardar';

  @override
  String get itemsRetry => 'Reintentar';

  @override
  String get itemsEdit => 'Editar';

  @override
  String get itemsDelete => 'Borrar';

  @override
  String get itemsRemove => 'Quitar';

  @override
  String get itemsQuantity => 'Cantidad';

  @override
  String get itemsUpdated => 'Objeto actualizado.';

  @override
  String itemsSentToDm(String gm) {
    return 'Enviado al $gm para aprobación';
  }

  @override
  String get itemsPriceInvalid => 'Precio no válido';

  @override
  String itemsPriceLabel(String unit) {
    return 'Precio ($unit)';
  }

  @override
  String get itemsStock => 'Stock';

  @override
  String get itemsStockHelper => 'Vacío = ilimitado';

  @override
  String get itemsStockInvalid => 'Stock no válido';

  @override
  String get quantityDialogLess => 'Menos';

  @override
  String get quantityDialogMore => 'Más';

  @override
  String get itemSourceAll => 'Todos';

  @override
  String get itemSourceHomebrew => 'Campaña';

  @override
  String get transactionTypePurchase => 'Compra';

  @override
  String get transactionTypeSale => 'Venta';

  @override
  String get transactionTypeStashAdd => 'Botín añadido';

  @override
  String get transactionTypeStashRemove => 'Botín retirado';

  @override
  String get transactionTypeStashTake => 'Tomado del botín';

  @override
  String get transactionTypeStashReturn => 'Devuelto al botín';

  @override
  String transactionTypeStashMoneyAdd(String currency, String Currency) {
    return '$Currency del grupo';
  }

  @override
  String transactionTypeStashMoneySplit(String currency, String Currency) {
    return 'Reparto de $currency';
  }

  @override
  String get transactionsTitle => 'Transacciones';

  @override
  String get transactionsEmpty => 'Aún no hay transacciones';

  @override
  String transactionBy(String name) {
    return 'por $name';
  }

  @override
  String get shopsNew => 'Nueva tienda';

  @override
  String get shopsCreated => 'Tienda creada.';

  @override
  String shopsOpenNotice(String name) {
    return '$name está abierta.';
  }

  @override
  String shopsClosedNotice(String name) {
    return '$name está cerrada.';
  }

  @override
  String get shopsEmptyDm => 'Aún no hay tiendas en esta campaña';

  @override
  String get shopsEmptyPlayer => 'No hay tiendas abiertas';

  @override
  String shopsBuyback(int percent) {
    return 'Recompra $percent %';
  }

  @override
  String get shopsOpen => 'Abierta';

  @override
  String get shopsClosed => 'Cerrada';

  @override
  String get addItemTitle => 'Añadir objeto';

  @override
  String get addItemTabQuick => 'Rápido';

  @override
  String get addItemTabAdvanced => 'Avanzado';

  @override
  String get addItemDone => 'Objeto añadido al inventario.';

  @override
  String get addItemChoose => 'Elige un objeto';

  @override
  String addItemAddNamed(String name) {
    return 'Añadir $name';
  }

  @override
  String get addItemSubmit => 'Añadir';

  @override
  String get effectiveItemOverrideTooltip => 'Modificado respecto a la plantilla';

  @override
  String get effectiveItemCharges => 'Cargas';

  @override
  String get effectiveItemNotes => 'Notas';

  @override
  String get effectiveItemCustomNote => 'Objeto personalizado, sin plantilla.';

  @override
  String get effectiveItemOverriddenNote =>
      'Los campos marcados con el icono se han modificado respecto a la plantilla.';

  @override
  String get effectiveItemEffects => 'Efectos';

  @override
  String get effectiveItemDescription => 'Descripción';

  @override
  String get homebrewDeleteTitle => 'Borrar objeto';

  @override
  String homebrewDeleteMessage(String name) {
    return '¿Seguro que quieres borrar \"$name\"? No se puede deshacer.';
  }

  @override
  String get homebrewDeleted => 'Objeto borrado.';

  @override
  String get homebrewInUse => 'Está en uso: algún objeto de un personaje o una tienda lo usa.';

  @override
  String get homebrewNew => 'Nuevo objeto';

  @override
  String get homebrewPacks => 'Paquetes de contenido';

  @override
  String get homebrewCreated => 'Objeto creado.';

  @override
  String get homebrewMissing => 'El objeto ya no existe o no es de esta campaña.';

  @override
  String get homebrewEditTitle => 'Editar objeto';

  @override
  String get composerFromScratch => 'Desde cero';

  @override
  String get composerFillHint => 'Rellena todos los campos o elige una plantilla.';

  @override
  String get composerOverridesHint => 'Los campos que cambies se guardan como modificaciones.';

  @override
  String get composerClearTemplate => 'Quitar plantilla';

  @override
  String get composerTemplate => 'Plantilla';

  @override
  String get composerQuantityInvalid => 'Indica una cantidad válida';

  @override
  String get composerFooter =>
      'Los datos de arriba parten de la plantilla elegida; si no eliges ninguna, se crea un objeto personalizado.';

  @override
  String get itemSearchHint => 'Buscar objeto';

  @override
  String get itemSearchNoResults => 'No hay objetos que coincidan.';

  @override
  String get itemFilterCategory => 'Categoría';

  @override
  String get itemFilterType => 'Tipo';

  @override
  String get itemFilterSort => 'Ordenar';

  @override
  String get itemFilterName => 'Nombre';

  @override
  String get itemFilterPrice => 'Precio';

  @override
  String itemFilterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetos',
      one: '1 objeto',
    );
    return '$_temp0';
  }

  @override
  String get itemFilterClear => 'Limpiar filtros';

  @override
  String get itemPickerTitle => 'Elegir plantilla';

  @override
  String get inventoryAdd => 'Añadir objeto';

  @override
  String get inventoryMoneyEdit => 'Editar dinero';

  @override
  String get inventoryMoneyUpdated => 'Dinero actualizado.';

  @override
  String inventoryWeight(String weight, String capacity) {
    return 'Peso $weight / $capacity';
  }

  @override
  String inventoryWeightOnly(String weight) {
    return 'Peso $weight';
  }

  @override
  String get inventoryEmptyTitle => 'La mochila está vacía';

  @override
  String inventoryEmptyMessage(String gm) {
    return 'Lo que compres en las tiendas de la campaña o te dé el $gm aparece aquí. También puedes añadir un objeto tú.';
  }

  @override
  String get inventoryGroupEquipped => 'Equipado';

  @override
  String get inventoryGroupBackpack => 'Mochila';

  @override
  String get inventoryGroupConsumables => 'Consumibles';

  @override
  String get inventoryUnequipped => 'Objeto desequipado.';

  @override
  String get inventoryEquippedDone => 'Objeto equipado.';

  @override
  String get inventoryCannotEquip => 'Este objeto no se puede equipar.';

  @override
  String inventoryUsed(String name) {
    return 'Has usado $name.';
  }

  @override
  String get inventoryCannotUse => 'No se puede usar este objeto.';

  @override
  String get inventoryNotesSaved => 'Notas guardadas.';

  @override
  String get inventoryGiveBackTitle => 'Devolver al grupo';

  @override
  String inventoryGiveBackMessage(String name) {
    return '¿Devolver \"$name\" al botín del grupo?';
  }

  @override
  String get inventoryGiveBackConfirm => 'Devolver';

  @override
  String get inventoryGivenBack => 'Devuelto al botín del grupo.';

  @override
  String get inventoryRemoved => 'Objeto quitado del inventario.';

  @override
  String get inventoryChipEquipped => 'Equipado';

  @override
  String inventoryChipCharges(int current, int max) {
    return 'Cargas $current/$max';
  }

  @override
  String get inventoryBadgeOverridden => 'Con modificaciones respecto a la plantilla';

  @override
  String get inventoryBadgeCustom => 'Objeto personalizado';

  @override
  String get inventoryMenuUnequip => 'Desequipar';

  @override
  String get inventoryMenuEquip => 'Equipar';

  @override
  String get inventoryMenuUse => 'Usar';

  @override
  String get inventoryMenuNotes => 'Notas';

  @override
  String get inventoryMenuDetail => 'Ver detalle';

  @override
  String get inventoryMenuSell => 'Vender';

  @override
  String inventoryMoneyCurrent(String amount) {
    return 'Dinero actual: $amount';
  }

  @override
  String inventoryMoneyAmountInvalid(String unit) {
    return 'Indica una cantidad en $unit';
  }

  @override
  String inventoryMoneyAmountLabel(String unit) {
    return 'Cantidad ($unit)';
  }

  @override
  String get inventoryMoneyAmountHelper => 'Negativa para restar';

  @override
  String get inventoryMoneyReason => 'Motivo';

  @override
  String get inventoryMoneyReasonRequired => 'Escribe el motivo';

  @override
  String get inventoryNotesTitle => 'Notas del objeto';

  @override
  String get inventoryRemoveTitle => 'Quitar objeto';

  @override
  String inventoryRemoveMessage(String name) {
    return '¿Quitar \"$name\" del inventario?';
  }

  @override
  String get sellCannotSell => 'No se puede vender este objeto.';

  @override
  String get sellDone => 'Venta realizada.';

  @override
  String sellDoneWithTotal(String price) {
    return 'Venta realizada: recibes $price.';
  }

  @override
  String get sellNoShops => 'No hay tiendas abiertas en esta campaña.';

  @override
  String sellTitle(String name) {
    return 'Vender $name';
  }

  @override
  String get sellConfirm => 'Vender';

  @override
  String get sellShop => 'Tienda';

  @override
  String get sellNoPayout => 'No se puede calcular el importe: lo fijará la tienda.';

  @override
  String sellPayout(String payout, int percent, String total) {
    return 'Recibirás $payout ($percent % de $total)';
  }

  @override
  String get shopFormNameRequired => 'Escribe un nombre';

  @override
  String get shopFormName => 'Nombre';

  @override
  String get shopFormDescription => 'Descripción (opcional)';

  @override
  String get shopFormBuyback => 'Recompra (%)';

  @override
  String get shopFormBuybackHelper => 'Porcentaje que paga al comprar objetos a los jugadores';

  @override
  String get shopFormBuybackRange => 'Entre 0 y 100';

  @override
  String shopItemEditTitle(String name) {
    return 'Editar $name';
  }

  @override
  String buyTitle(String name) {
    return 'Comprar $name';
  }

  @override
  String buyBy(String name) {
    return 'Compra $name';
  }

  @override
  String buyTotal(String price) {
    return 'Total: $price';
  }

  @override
  String buyMoney(String amount) {
    return 'Dinero disponible: $amount';
  }

  @override
  String buyLeftAfter(String amount) {
    return 'Te quedarán: $amount';
  }

  @override
  String get buyInsufficient => 'No tienes suficiente dinero.';

  @override
  String get buyConfirm => 'Comprar';

  @override
  String get shopMissing => 'La tienda no está disponible.';

  @override
  String get shopClosedNotice => 'La tienda está cerrada';

  @override
  String get shopNoCharacters => 'No tienes personajes en esta campaña para comprar.';

  @override
  String get buyErrorFunds => 'No tienes suficiente dinero o no hay stock suficiente.';

  @override
  String get buyErrorNotYours => 'Ese personaje no es tuyo.';

  @override
  String buyDone(String item, int quantity, String price) {
    return 'Compra realizada: $item ×$quantity por $price.';
  }

  @override
  String get shopOpened => 'Tienda abierta.';

  @override
  String get shopClosedDone => 'Tienda cerrada.';

  @override
  String get shopEditTitle => 'Editar tienda';

  @override
  String get shopUpdated => 'Tienda actualizada.';

  @override
  String get shopDeleteTitle => 'Eliminar tienda';

  @override
  String shopDeleteMessage(String name) {
    return '¿Seguro que quieres eliminar \"$name\"? No se puede deshacer.';
  }

  @override
  String get shopDeleteConfirm => 'Eliminar';

  @override
  String get shopDeleted => 'Tienda eliminada.';

  @override
  String get shopItemRemoveTitle => 'Quitar objeto';

  @override
  String shopItemRemoveMessage(String name) {
    return '¿Quitar \"$name\" de la tienda?';
  }

  @override
  String get shopItemRemoved => 'Objeto quitado de la tienda.';

  @override
  String get shopDefaultTitle => 'Tienda';

  @override
  String get shopAddFromCatalog => 'Añadir del catálogo';

  @override
  String get shopAddItem => 'Añadir objeto';

  @override
  String get shopOpenSwitch => 'Tienda abierta';

  @override
  String get shopEmptyTitle => 'Esta tienda no tiene objetos';

  @override
  String get shopEmptyDm => 'Añade objetos del catálogo o crea uno con \"Añadir objeto\".';

  @override
  String shopEmptyPlayer(String gm) {
    return 'Cuando el $gm ponga objetos a la venta, los verás aquí.';
  }

  @override
  String get shopMoneyYouHave => 'Tienes';

  @override
  String get shopBuyerWith => 'Compras con';

  @override
  String get shopItemMissing => 'Te faltan';

  @override
  String get shopSoldOut => 'Agotado';

  @override
  String shopStockCount(int count) {
    return 'Stock $count';
  }

  @override
  String get shopStockUnlimited => 'Stock ∞';

  @override
  String get shopYourCharacter => 'Tu personaje';

  @override
  String shopBuyWhy(String who, String have, String price, String short) {
    return '$who tiene $have y esto cuesta $price: le faltan $short.';
  }

  @override
  String get shopAddTitle => 'Añadir a la tienda';

  @override
  String get shopItemAdded => 'Objeto añadido a la tienda.';

  @override
  String get shopCatalogFilterAll => 'Todo';

  @override
  String shopCatalogPresetSelected(String preset, int count) {
    return '$preset: $count objetos seleccionados.';
  }

  @override
  String shopCatalogAddedMany(int count) {
    return '$count objetos añadidos a la tienda.';
  }

  @override
  String get shopCatalogPresets => 'Tiendas predefinidas';

  @override
  String get shopCatalogClearSelection => 'Quitar la selección';

  @override
  String get shopCatalogSubmitNone => 'Elige objetos';

  @override
  String get shopCatalogSubmitOne => 'Añadir 1 objeto';

  @override
  String shopCatalogSubmitMany(int count) {
    return 'Añadir $count objetos';
  }

  @override
  String shopCatalogNoPrice(String unit) {
    return 'Sin precio de lista (0 $unit)';
  }

  @override
  String projectorWindowTitle(String app) {
    return '$app · Mesa';
  }

  @override
  String get projectorHint =>
      'Lleva esta ventana a la TV y pulsa F11 para verla a pantalla completa.';

  @override
  String optionalRuleParameter(String parameter) {
    return '$parameter';
  }

  @override
  String get optionalRuleDecrease => 'Reducir';

  @override
  String get optionalRuleIncrease => 'Aumentar';

  @override
  String get rechargeShortRest => 'Descanso corto';

  @override
  String get rechargeLongRest => 'Descanso largo';

  @override
  String get rechargeDawn => 'Amanecer';

  @override
  String get rechargeDay => 'Cada día';

  @override
  String get rechargeScene => 'Cada escena';

  @override
  String get rechargeSession => 'Cada sesión';

  @override
  String get rechargeTurnStart => 'Inicio del turno';

  @override
  String get rechargeRoundStart => 'Inicio de la ronda';

  @override
  String get rechargeInitiative => 'Al tirar iniciativa';

  @override
  String get rechargeNever => 'Manual';

  @override
  String get rechargeCustom => 'Especial';

  @override
  String get sessionsStart => 'Empezar sesión';

  @override
  String get sessionsStarted => 'Sesión empezada.';

  @override
  String get originalTextShow => 'Ver original';

  @override
  String get originalTextHide => 'Ocultar original';

  @override
  String get alertsSecretBody => 'Mensaje secreto del DM';

  @override
  String get alertsOpenAction => 'Abrir';

  @override
  String get alertsChannelAlerts => 'Avisos de sesión';

  @override
  String get alertsChannelStill => 'Avisos de sesión sin vibración';

  @override
  String get alertsChannelQuiet => 'Avisos de sesión silenciosos';

  @override
  String get backgroundConnectionChannel => 'Conexión de sesión';

  @override
  String backgroundConnectionText(String campaign) {
    return 'Conectado a $campaign';
  }

  @override
  String get backgroundConnectionDisconnect => 'Desconectar';

  @override
  String get todoTitle => 'Para hacer';

  @override
  String get todoFold => 'Plegar';

  @override
  String todoUnfold(int count) {
    return 'Ver $count';
  }

  @override
  String get todoOpen => 'Abrir';

  @override
  String todoStep(int step, int steps) {
    return 'paso $step de $steps';
  }

  @override
  String get todoMessage => 'Mensaje secreto';

  @override
  String get todoMessageUnread => 'sin abrir';

  @override
  String get listFilterAll => 'Todo';

  @override
  String listFilterChip(String label, int count) {
    return '$label $count';
  }

  @override
  String listSearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
    );
    return 'Buscar en $_temp0';
  }

  @override
  String inventorySearchHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetos',
      one: '1 objeto',
    );
    return 'Buscar en $_temp0';
  }

  @override
  String get inventoryNoMatch => 'Ningún objeto coincide con la búsqueda.';

  @override
  String get sessionInboxUnread => 'Sin leer';

  @override
  String sessionInboxUnreadHeader(int count) {
    return 'Sin leer · $count';
  }

  @override
  String get sessionInboxReadHeader => 'Leídos';

  @override
  String get sessionInboxSearch => 'Buscar en los mensajes';

  @override
  String get sessionInboxNoMatch => 'Ningún mensaje coincide con la búsqueda.';

  @override
  String get sessionStashSearch => 'Buscar en el botín del grupo';

  @override
  String get sessionStashNoMatch => 'Nada del botín coincide con la búsqueda.';

  @override
  String get sessionsJournalJump => 'Ir a la sesión';

  @override
  String get sessionsJournalJumpNumber => 'Número de sesión';

  @override
  String get sessionsJournalJumpCancel => 'Cancelar';

  @override
  String get sessionsJournalJumpGo => 'Ir';

  @override
  String sessionsJournalJumpMissing(int number) {
    return 'La sesión $number no está en el diario.';
  }

  @override
  String get shopFilterAffordable => 'Te alcanza';

  @override
  String get campaignShellSessionStarted => 'La sesión ha empezado';

  @override
  String campaignShellShopOpened(String shop) {
    return '$shop está abierta';
  }

  @override
  String campaignShellRestApproved(String character, String gm) {
    return 'El $gm aprobó el descanso de $character';
  }

  @override
  String campaignShellRestRejected(String character, String gm) {
    return 'El $gm rechazó el descanso de $character';
  }

  @override
  String campaignShellNewRequest(String character) {
    return '$character espera tu aprobación';
  }

  @override
  String get alertSettingsTitle => 'Avisos y sonidos';

  @override
  String get alertSettingsSubtitle => 'Qué te avisa la mesa y cómo suena';

  @override
  String get alertSettingsSectionNotifications => 'Notificaciones';

  @override
  String get alertSettingsPermissionOn => 'Las notificaciones del sistema están permitidas';

  @override
  String get alertSettingsPermissionOff => 'Las notificaciones del sistema están desactivadas';

  @override
  String get alertSettingsTurnOn => 'Activar';

  @override
  String get alertSettingsEnabled => 'Avisos de la mesa';

  @override
  String get alertSettingsSectionSound => 'Sonido';

  @override
  String get alertSettingsSound => 'Sonidos';

  @override
  String get alertSettingsVolume => 'Volumen de la app';

  @override
  String get alertSettingsVibration => 'Vibración';

  @override
  String get alertSettingsSectionAlerts => 'Avisos';

  @override
  String get alertSettingsAlertSounds => 'Sonidos de avisos';

  @override
  String get alertSettingsSectionDm => 'En la mesa, como DM';

  @override
  String get alertSettingsSectionGame => 'Juego';

  @override
  String get alertSettingsGameSounds => 'Sonidos de juego';

  @override
  String get alertSettingsGameVolume => 'Volumen de juego';

  @override
  String get alertSettingsSectionPack => 'Sonidos de paquetes';

  @override
  String get alertSettingsPackSounds => 'Sonidos de los paquetes de la campaña';

  @override
  String get alertKindLevelGranted => 'Nivel concedido';

  @override
  String get alertKindSecretMessage => 'Mensaje secreto';

  @override
  String get alertKindRequestApproved => 'Solicitud aprobada';

  @override
  String get alertKindRequestRejected => 'Solicitud rechazada';

  @override
  String get alertKindRest => 'Descanso del grupo';

  @override
  String get alertKindNewDay => 'Nuevo día';

  @override
  String get alertKindShopOpened => 'Tienda abierta';

  @override
  String get alertKindYourTurn => 'Tu turno';

  @override
  String get alertKindSessionStarted => 'Sesión iniciada';

  @override
  String get alertKindRemoved => 'Expulsión de una campaña';

  @override
  String get alertKindDmRequest => 'Solicitud de un jugador';

  @override
  String get alertCueSpend => 'Gastar un recurso o espacio';

  @override
  String get alertCueRecover => 'Recursos recuperados';

  @override
  String get alertCueDamage => 'Daño';

  @override
  String get alertCueHeal => 'Curación';

  @override
  String get alertCueDown => 'Personaje caído';

  @override
  String get alertCueConcentration => 'Concentración rota';

  @override
  String get alertCueDice => 'Dados virtuales';

  @override
  String get alertCueActivation => 'Activación';

  @override
  String get alertPermissionTitle => 'Avisos de la mesa';

  @override
  String get alertPermissionBody =>
      'Te avisamos cuando el DM te sube de nivel, te escribe o aprueba lo que pediste.';

  @override
  String get alertPermissionTurnOn => 'Activar avisos';

  @override
  String get alertPermissionNotNow => 'Ahora no';
}
