import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const String appName = 'OpenTRPG';

  static const String _definedServerUrl = String.fromEnvironment('API_BASE_URL');

  static String get defaultServerUrl {
    if (_definedServerUrl.isNotEmpty) return _definedServerUrl;
    return kDebugMode ? 'http://10.0.2.2:8080' : '';
  }
}
