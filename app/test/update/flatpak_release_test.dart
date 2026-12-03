import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/github_releases_repository.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  String? suffix({required bool flatpak}) {
    final container = ProviderContainer(
      overrides: [flatpakSandboxProvider.overrideWithValue(flatpak)],
    );
    addTearDown(container.dispose);
    return container.read(releaseAssetSuffixProvider);
  }

  test('Linux outside Flatpak downloads the AppImage', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(suffix(flatpak: false), '.AppImage');
  });

  test('Linux inside Flatpak only points to the release page', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(suffix(flatpak: true), isNull);
  });
}
