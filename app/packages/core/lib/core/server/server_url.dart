import '../../l10n/core_localizations.dart';

enum ServerUrlError {
  empty,
  spaces,
  invalid,
  scheme,
  userInfo,
  host,
  port;

  String message(CoreLocalizations l10n) => switch (this) {
    empty => l10n.serverUrlEmpty,
    spaces => l10n.serverUrlSpaces,
    invalid => l10n.serverUrlInvalid,
    scheme => l10n.serverUrlScheme,
    userInfo => l10n.serverUrlUserInfo,
    host => l10n.serverUrlHost,
    port => l10n.serverUrlPort,
  };
}

class ServerUrlException implements Exception {
  const ServerUrlException(this.error);

  final ServerUrlError error;

  String message(CoreLocalizations l10n) => error.message(l10n);

  @override
  String toString() => 'ServerUrlException: ${error.name}';
}

final _schemePattern = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://');
final _hostLabelPattern = RegExp(r'^[a-z0-9_]([a-z0-9_\-]*[a-z0-9_])?$');

String normalizeServerUrl(String input) {
  var text = input.trim();
  if (text.isEmpty) throw const ServerUrlException(ServerUrlError.empty);
  if (text.contains(RegExp(r'\s'))) throw const ServerUrlException(ServerUrlError.spaces);

  final hasScheme = _schemePattern.hasMatch(text);
  if (!hasScheme) text = 'http://$text';

  final Uri uri;
  try {
    uri = Uri.parse(text);
  } on FormatException {
    throw const ServerUrlException(ServerUrlError.invalid);
  }

  if (uri.scheme != 'http' && uri.scheme != 'https') {
    throw const ServerUrlException(ServerUrlError.scheme);
  }
  if (uri.userInfo.isNotEmpty) throw const ServerUrlException(ServerUrlError.userInfo);
  final host = uri.host;
  if (host.isEmpty || !_isValidHost(host)) throw const ServerUrlException(ServerUrlError.host);
  if (uri.hasPort && (uri.port < 1 || uri.port > 65535)) {
    throw const ServerUrlException(ServerUrlError.port);
  }

  final path = uri.path.replaceAll(RegExp(r'/+$'), '');
  final shownHost = host.contains(':') ? '[$host]' : host;
  final port = uri.hasPort ? ':${uri.port}' : '';
  return '${uri.scheme}://$shownHost$port$path';
}

ServerUrlError? validateServerUrl(String? input) {
  try {
    normalizeServerUrl(input ?? '');
    return null;
  } on ServerUrlException catch (e) {
    return e.error;
  }
}

String? serverHost(String baseUrl) {
  final host = Uri.tryParse(baseUrl)?.host;
  return (host == null || host.isEmpty) ? null : host.toLowerCase();
}

bool _isValidHost(String host) {
  if (host.contains(':')) return true;
  final labels = host.split('.');
  if (labels.any((l) => l.isEmpty)) return false;
  return labels.every((l) => _hostLabelPattern.hasMatch(l.toLowerCase()));
}
