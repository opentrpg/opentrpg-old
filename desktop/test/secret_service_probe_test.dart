import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_desktop/secret_service_probe.dart';

const _bus = {'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/run/user/1000/bus'};

Future<ProcessResult> Function(String, List<String>) _gdbus(String listNames, String activatable) =>
    (cmd, args) async => ProcessResult(
      0,
      0,
      args.last.endsWith('ListActivatableNames') ? activatable : listNames,
      '',
    );

void main() {
  test('otras plataformas siempre tienen llavero', () async {
    expect(await hasSecretService(isLinux: false), isTrue);
  });

  test('sin bus de sesión no hay llavero', () async {
    expect(await hasSecretService(isLinux: true, environment: const {}), isFalse);
  });

  test('detecta el Secret Service en ejecución o activable', () async {
    expect(
      await hasSecretService(
        isLinux: true,
        environment: _bus,
        run: _gdbus("(['org.freedesktop.DBus', 'org.freedesktop.secrets'],)", '([],)'),
      ),
      isTrue,
    );
    expect(
      await hasSecretService(
        isLinux: true,
        environment: _bus,
        run: _gdbus("(['org.freedesktop.DBus'],)", "(['org.freedesktop.secrets'],)"),
      ),
      isTrue,
    );
  });

  test('sin el nombre o si gdbus falla, no hay llavero', () async {
    expect(
      await hasSecretService(
        isLinux: true,
        environment: _bus,
        run: _gdbus("(['org.freedesktop.DBus'],)", '([],)'),
      ),
      isFalse,
    );
    expect(
      await hasSecretService(
        isLinux: true,
        environment: _bus,
        run: (cmd, args) async => throw const ProcessException('gdbus', []),
      ),
      isFalse,
    );
  });

  test('la sesión en memoria guarda, lee y borra sin tocar disco', () async {
    final store = MemorySecretStore();
    final storage = TokenStorage(store);
    expect(await storage.readRefreshToken(), isNull);
    await store.write(key: 'auth.refresh_token', value: 'r');
    expect(await storage.readRefreshToken(), 'r');
    await storage.clear();
    expect(await storage.readRefreshToken(), isNull);
  });

  group('llavero usable (sondeo en un proceso hijo)', () {
    test('sin Secret Service no se lanza el sondeo', () async {
      var launched = false;
      expect(
        await hasUsableKeyring(
          secretService: () async => false,
          executable: '/opt/opentrpg',
          run: (cmd, args) async {
            launched = true;
            return ProcessResult(0, 0, '', '');
          },
        ),
        isFalse,
      );
      expect(launched, isFalse);
    });

    test('el sondeo pasa: llavero usable', () async {
      expect(
        await hasUsableKeyring(
          secretService: () async => true,
          executable: '/opt/opentrpg',
          run: (cmd, args) async {
            expect(args, [keyringProbeArgument]);
            return ProcessResult(0, 0, '', '');
          },
        ),
        isTrue,
      );
    });

    test('el hijo aborta (134) o no responde: sesión en memoria', () async {
      expect(
        await hasUsableKeyring(
          secretService: () async => true,
          executable: '/opt/opentrpg',
          run: (cmd, args) async => ProcessResult(0, 134, '', 'LibsecretError'),
        ),
        isFalse,
      );
      expect(
        await hasUsableKeyring(
          secretService: () async => true,
          executable: '/opt/opentrpg',
          timeout: const Duration(milliseconds: 10),
          run: (cmd, args) =>
              Future.delayed(const Duration(seconds: 1), () => ProcessResult(0, 0, '', '')),
        ),
        isFalse,
      );
    });
  });
}
