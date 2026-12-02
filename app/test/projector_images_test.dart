import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/file_transfer.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/encounter/ui/projector_images_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Projector implements ProjectorOutput {
  final shown = <TableScene>[];

  @override
  Stream<void> get closed => const Stream.empty();
  @override
  Future<void> open() async {}
  @override
  Future<void> show(TableScene scene) async => shown.add(scene);
  @override
  Future<void> refresh(TableScene scene) async {}
  @override
  Future<void> reframe(Rect view) async {}
  @override
  Future<void> pause(bool paused) async {}
  @override
  Future<void> close() async {}
}

/// A 2×1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAABCAYAAAD0In+KAAAAEUlEQVR4nGP4z8DwnwEIGBgYAB3+A/1nBX+lAAAAAElFTkSuQmCC',
);

void main() {
  testWidgets('el DM suma una imagen de la compu y la muestra entera en el proyector', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final projector = _Projector();
    Widget app() => ProviderScope(
      overrides: [
        localPreferencesProvider.overrideWithValue(prefs),
        projectorOutputProvider.overrideWithValue(projector),
        localFilePickerProvider.overrideWithValue(
          ({List<String>? extensions}) async => (path: '/fotos/dragon_rojo.png', name: 'dragon_rojo.png'),
        ),
        localFileReaderProvider.overrideWithValue((path) async => Uint8List.fromList(_png)),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: ProjectorImagesWindow(campaignId: 'c1')),
      ),
    );
    await tester.pumpWidget(app());

    await tester.tap(find.byKey(const Key('projector-images-add')));
    await tester.pumpAndSettle();
    expect(find.text('dragon rojo'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('projector-image-0')));
      for (var i = 0; i < 20 && projector.shown.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    final scene = projector.shown.single;
    expect(scene.mapName, 'dragon rojo');
    expect(scene.aspectRatio, 2);
    expect(scene.fog, isNull);
    expect(scene.view, const Rect.fromLTWH(0, 0, 1, 1));

    // Remembered on this device for the campaign.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    expect(find.text('dragon rojo'), findsOneWidget);
  });
}
