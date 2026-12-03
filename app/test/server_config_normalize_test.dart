import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_url.dart';

void main() {
  group('normalizeServerUrl', () {
    test('adds http:// when the scheme is missing', () {
      expect(normalizeServerUrl('192.168.1.50:8080'), 'http://192.168.1.50:8080');
      expect(normalizeServerUrl('trpg.example.com'), 'http://trpg.example.com');
      expect(normalizeServerUrl('localhost'), 'http://localhost');
    });

    test('strips spaces and trailing slashes', () {
      expect(normalizeServerUrl('  http://10.8.0.1:8080/  '), 'http://10.8.0.1:8080');
      expect(normalizeServerUrl('https://trpg.example.com///'), 'https://trpg.example.com');
    });

    test('keeps https, the port and a path prefix; lowercases the host', () {
      expect(
        normalizeServerUrl('HTTPS://TRPG.Example.com:8443/api/'),
        'https://trpg.example.com:8443/api',
      );
      expect(normalizeServerUrl('http://[::1]:8080'), 'http://[::1]:8080');
    });

    test('drops the query and the fragment', () {
      expect(normalizeServerUrl('http://trpg.example.com/?a=1#x'), 'http://trpg.example.com');
    });

    test('rejects invalid text with typed errors', () {
      expect(
        () => normalizeServerUrl(''),
        throwsA(isA<ServerUrlException>().having((e) => e.error, 'error', ServerUrlError.empty)),
      );
      expect(() => normalizeServerUrl('   '), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('hola mundo'), throwsA(isA<ServerUrlException>()));
      expect(
        () => normalizeServerUrl('ftp://trpg.example.com'),
        throwsA(isA<ServerUrlException>()),
      );
      expect(() => normalizeServerUrl('http://'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('http://exa_mple!.com'), throwsA(isA<ServerUrlException>()));
      expect(() => normalizeServerUrl('http://.example.com'), throwsA(isA<ServerUrlException>()));
      expect(
        () => normalizeServerUrl('http://trpg.example.com:99999'),
        throwsA(isA<ServerUrlException>()),
      );
      expect(
        () => normalizeServerUrl('http://user:pw@trpg.example.com'),
        throwsA(isA<ServerUrlException>()),
      );
    });

    test('validateServerUrl returns the message or null', () {
      expect(validateServerUrl('trpg.example.com'), isNull);
      expect(validateServerUrl(''), isNotNull);
    });
  });

  group('ServerConfig', () {
    test('recent entries do not repeat, put the most recent first and keep 5', () {
      var config = ServerConfig();
      for (final url in ['http://a', 'http://b', 'http://c', 'http://d', 'http://e', 'http://f']) {
        config = config.withRecent(url);
      }
      expect(config.recentUrls, ['http://f', 'http://e', 'http://d', 'http://c', 'http://b']);

      config = config.withRecent('http://c');
      expect(config.recentUrls, ['http://c', 'http://f', 'http://e', 'http://d', 'http://b']);
      expect(config.recentUrls.length, ServerConfig.maxRecentUrls);
    });

    test('the constructor also cleans repeats and exceeds 5', () {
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
