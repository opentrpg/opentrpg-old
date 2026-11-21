import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_desktop/main.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

/// The `flutter:` section of a pubspec from `assets:` on (assets and fonts).
String _assetsAndFonts(String pubspec) => pubspec.substring(pubspec.indexOf('  assets:'));

/// The desktop host (`opentrpg_desktop`, phase 42): the same systems, assets
/// and fonts as the Android app, taken from the same files.
void main() {
  test('el anfitrión de escritorio registra D&D 5e', () {
    final container = ProviderContainer(
      overrides: [gameSystemsProvider.overrideWithValue(hostGameSystems)],
    );
    addTearDown(container.dispose);
    expect(container.read(gameSystemsProvider).map((s) => s.id), [const Dnd5eUi().id]);
  });

  test('declara los mismos assets y fuentes que la app, desde app/assets', () {
    final desktop = File('pubspec.yaml').readAsStringSync();
    final app = File('../app/pubspec.yaml').readAsStringSync();
    expect(_assetsAndFonts(desktop), _assetsAndFonts(app));
    // desktop/assets is a link to app/assets: same keys, no copies.
    expect(Link('assets').targetSync(), '../app/assets');
    expect(File('assets/brand/opentrpg-mark.svg').existsSync(), isTrue);
  });

  test('pertenece al workspace de la raíz, con un solo pubspec.lock', () {
    final root = File('../pubspec.yaml').readAsStringSync();
    expect(root, contains('  - desktop'));
    expect(root, contains('  - app\n'));
    expect(File('pubspec.yaml').readAsStringSync(), contains('resolution: workspace'));
    expect(File('pubspec.lock').existsSync(), isFalse);
    expect(File('../app/pubspec.lock').existsSync(), isFalse);
    expect(File('../pubspec.lock').existsSync(), isTrue);
  });
}
