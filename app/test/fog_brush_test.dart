import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/data/maps_repository.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/fog_brush.dart';

import 'helpers/content_fakes.dart';

/// Phase 42: the fog brush paints the mask of ADR 0011 in memory and saves it
/// with `If-Match` on the revision it started from.
void main() {
  group('FogMask', () {
    test('una máscara nueva tiene la proporción del mapa', () {
      final wide = FogMask.filled(1024, 2, FogMask.covered);
      expect((wide.width, wide.height), (1024, 512));
      final tall = FogMask.filled(1024, 0.5, FogMask.revealed);
      expect((tall.width, tall.height), (512, 1024));
      expect(tall.at(10, 10), FogMask.revealed);
    });

    test('pinta un círculo y se codifica como PNG gris de 8 bits que se vuelve a leer', () {
      final mask = FogMask.filled(64, 2, FogMask.covered)..paintCircle(16, 16, 6, FogMask.revealed);
      expect(mask.at(16, 16), FogMask.revealed);
      expect(mask.at(30, 16), FogMask.covered);

      final decoded = FogMask.tryDecode(mask.encodePng())!;
      expect((decoded.width, decoded.height), (64, 32));
      expect(decoded.at(16, 16), FogMask.revealed);
      expect(decoded.at(30, 16), FogMask.covered);
      // Same threshold as the server: a revealed point is visible.
      expect(decoded.hides(16 / 64, 16 / 32), isFalse);
      expect(decoded.hides(30 / 64, 16 / 32), isTrue);
    });

    test('el borde del pincel es una rampa, no un escalón', () {
      for (final (background, value) in [
        (FogMask.covered, FogMask.revealed),
        (FogMask.revealed, FogMask.covered),
      ]) {
        final mask = FogMask.filled(64, 1, background)..paintCircle(32, 32, 10, value);
        // The centre is fully painted, far away untouched.
        expect(mask.at(32, 32), value);
        expect(mask.at(28, 30), value);
        expect(mask.at(2, 2), background);
        // Along a row through the centre, some pixels lie in between.
        final row = [for (var x = 0; x < 64; x++) mask.at(x, 32)];
        final between = row.where((v) => v != FogMask.revealed && v != FogMask.covered);
        expect(between, isNotEmpty, reason: 'pintando $value');
        expect(between.length, lessThanOrEqualTo(6), reason: 'el borde mide 2–3 px a cada lado');
        // The ramp only moves one way, from the painted centre outwards.
        for (var x = 33; x < 63; x++) {
          final step = row[x + 1] - row[x];
          expect(value == FogMask.revealed ? step >= 0 : step <= 0, isTrue, reason: 'x=$x');
        }
      }
    });

    test('repetir el mismo trazo deja la misma máscara', () {
      for (final (background, value) in [
        (FogMask.covered, FogMask.revealed),
        (FogMask.revealed, FogMask.covered),
      ]) {
        void stroke(FogMask mask) {
          for (var x = 10.0; x <= 50; x += 3) {
            mask.paintCircle(x, 30 + x / 10, 7.3, value);
          }
        }

        final once = FogMask.filled(64, 1, background);
        stroke(once);
        final twice = once.copy();
        stroke(twice);
        expect(twice.pixels, once.pixels);
      }
    });

    test('el umbral de 140 sigue el radio del pincel', () {
      // Centred on the pixel (32, 32): along its row, d = x - 32.
      final revealed = FogMask.filled(64, 1, FogMask.covered)
        ..paintCircle(32.5, 32.5, 10, FogMask.revealed);
      final covered = FogMask.filled(64, 1, FogMask.revealed)
        ..paintCircle(32.5, 32.5, 10, FogMask.covered);
      for (var x = 32; x < 64; x++) {
        final inside = x - 32 <= 10;
        expect(revealed.at(x, 32) < FogMask.hiddenThreshold, inside, reason: 'revelar x=$x');
        expect(covered.at(x, 32) >= FogMask.hiddenThreshold, inside, reason: 'cubrir x=$x');
      }
    });

    test('snapshot y restore deshacen un trazo', () {
      final mask = FogMask.filled(16, 1, FogMask.covered);
      final before = mask.snapshot();
      mask.paintCircle(8, 8, 4, FogMask.revealed);
      mask.restore(before);
      expect(mask.at(8, 8), FogMask.covered);
    });
  });

  group('FogBrush', () {
    FakeMapsRepository maps({int? fogVersion}) =>
        FakeMapsRepository(isDm: true, maps: [makeMap(fogVersion: fogVersion)]);

    test('guarda con If-Match de la revisión de la que partió', () async {
      final repository = maps(fogVersion: 3);
      final brush = FogBrush(mapId: 'm1', aspectRatio: 2, repository: repository);
      addTearDown(brush.dispose);
      brush.load(MapFogImage(FogMask.filled(64, 2, FogMask.covered).encodePng()), 3);

      brush
        ..beginStroke(MapTool.reveal)
        ..paint(const Offset(0.5, 0.5), 0.1, MapTool.reveal)
        ..endStroke();
      expect(brush.status, FogSaveStatus.pending);
      await brush.save();

      final put = repository.fogPuts.single;
      expect(put.ifMatch, MapsRepository.fogETag(3));
      final sent = FogMask.tryDecode(put.png)!;
      expect(sent.at(32, 16), FogMask.revealed);
      expect(brush.version, 4);
      expect(brush.status, FogSaveStatus.saved);
    });

    test('un mapa sin niebla empieza cubierto al revelar y se guarda sin If-Match', () async {
      final repository = maps();
      final brush = FogBrush(mapId: 'm1', aspectRatio: 2, repository: repository);
      addTearDown(brush.dispose);
      brush.load(null, null);
      brush
        ..beginStroke(MapTool.reveal)
        ..paint(const Offset(0.1, 0.1), 0.01, MapTool.reveal);
      await brush.save();
      final put = repository.fogPuts.single;
      expect(put.ifMatch, isNull);
      final sent = FogMask.tryDecode(put.png)!;
      expect((sent.width, sent.height), (FogBrush.newMaskSide, FogBrush.newMaskSide ~/ 2));
      expect(sent.at(900, 400), FogMask.covered);
    });

    test('Deshacer devuelve la máscara anterior y la vuelve a guardar', () async {
      final repository = maps(fogVersion: 1);
      final brush = FogBrush(mapId: 'm1', aspectRatio: 2, repository: repository);
      addTearDown(brush.dispose);
      brush.load(MapFogImage(FogMask.filled(64, 2, FogMask.covered).encodePng()), 1);
      brush
        ..beginStroke(MapTool.reveal)
        ..paint(const Offset(0.5, 0.5), 0.1, MapTool.reveal);
      expect(brush.canUndo, isTrue);
      brush.undo();
      expect(brush.mask!.at(32, 16), FogMask.covered);
      await brush.save();
      expect(FogMask.tryDecode(repository.fogPuts.single.png)!.at(32, 16), FogMask.covered);
    });

    test('un 412 descarta lo local y avisa', () async {
      final repository = maps(fogVersion: 2)..conflictNextFog = true;
      var conflicts = 0;
      final brush = FogBrush(
        mapId: 'm1',
        aspectRatio: 2,
        repository: repository,
        onConflict: () => conflicts++,
      );
      addTearDown(brush.dispose);
      brush.load(MapFogImage(FogMask.filled(64, 2, FogMask.covered).encodePng()), 2);
      brush
        ..beginStroke(MapTool.cover)
        ..paint(const Offset(0.5, 0.5), 0.1, MapTool.cover);
      await brush.save();
      expect(conflicts, 1);
      expect(brush.mask, isNull);
      expect(brush.status, FogSaveStatus.idle);
    });

    test('el tamaño del pincel sube y baja con [ y ] dentro de sus límites', () {
      final brush = FogBrush(mapId: 'm1', aspectRatio: 1, repository: maps());
      addTearDown(brush.dispose);
      final start = brush.size;
      brush.grow();
      expect(brush.size, greaterThan(start));
      for (var i = 0; i < 20; i++) {
        brush.shrink();
      }
      expect(brush.size, FogBrush.sizes.first);
    });
  });
}
