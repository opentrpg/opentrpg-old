import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_url.dart';

void main() {
  group('normalizeServerUrl', () {
    test('añade http:// cuando falta el esquema', () {
      expect(normalizeServerUrl('192.168.1.50:8080'), 'http://192.168.1.50:8080');
      expect(normalizeServerUrl('dnd.example.com'), 'http://dnd.example.com');
      expect(normalizeServerUrl('localhost'), 'http://localhost');
    });

    test('quita espacios y barras finales', () {
      expect(normalizeServerUrl('  http://10.8.0.1:8080/  '), 'http://10.8.0.1:8080');
      expect(normalizeServerUrl('https://dnd.example.com///'), 'https://dnd.example.com');
    });

    test('conserva https, el puerto y un prefijo de ruta; pasa a minúsculas el host', () {
      expect(
        normalizeServerUrl('HTTPS://DND.Example.com:8443/api/'),
        'https://dnd.example.com:8443/api',
      );
      expect(normalizeServerUrl('http://[::1]:8080'), 'http://[::1]:8080');
    });

    test('descarta consulta y fragmento', () {
      expect(normalizeServerUrl('http://dnd.example.com/?a=1#x'), 'http://dnd.example.com');
    });

    test('rechaza texto inválido con mensajes en español', () {
      expect(
        () => normalizeServerUrl(''),
        throwsA(
          isA<ServerUrlException>().having((e) => e.message, 'message', contains('Introduce')),
        ),
      );
      expect(() => normalizeServerUrl('   '), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('hola mundo'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('ftp://dnd.example.com'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('http://'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('http://exa_mple!.com'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('http://.example.com'), throwsA(isA<ServerUrlException>()));
      expect(
        () => normalizeServerUrl('http://dnd.example.com:99999'),
        throwsA(isA<ServerUrlException>()),
      );
      expect(
        () => normalizeServerUrl('http://user:pw@dnd.example.com'),
        throwsA(isA<ServerUrlException>()),
      );
    });

    test('validateServerUrl devuelve el mensaje o null', () {
      expect(validateServerUrl('dnd.example.com'), isNull);
      expect(validateServerUrl(''), isNotNull);
    });
  });

  group('ServerConfig', () {
    test('las recientes no repiten, ponen la más reciente primero y conservan 5', () {
      var config = ServerConfig();
      for (final url in ['http://a', 'http://b', 'http://c', 'http://d', 'http://e', 'http://f']) {
        config = config.withRecent(url);
      }
      expect(config.recentUrls, ['http://f', 'http://e', 'http://d', 'http://c', 'http://b']);

      config = config.withRecent('http://c');
      expect(config.recentUrls, ['http://c', 'http://f', 'http://e', 'http://d', 'http://b']);
      expect(config.recentUrls.length, ServerConfig.maxRecentUrls);
    });

    test('el constructor también limpia repetidos y excede 5', () {
      final config = ServerConfig(
        recentUrls: [
          'http://a',
          'http://a',
          'http://b',
          'http://c',
          'http://d',
          'http://e',
          'http://f',
        ],
      );
      expect(config.recentUrls, ['http://a', 'http://b', 'http://c', 'http://d', 'http://e']);
    });
  });
}
