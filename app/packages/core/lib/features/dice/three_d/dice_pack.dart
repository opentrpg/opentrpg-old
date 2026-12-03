import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import 'geometry.dart';

class PackDie {
  PackDie({
    required this.positions,
    required this.uvs,
    required this.triangles,
    required this.reads,
  });

  final List<Vec3> positions;

  final Float32List uvs;

  final Uint16List triangles;

  final Map<int, Vec3> reads;
}

class DicePack {
  DicePack({required this.name, required this.credit, required this.texture, required this.dice});

  final String name;
  final String credit;
  final ui.Image texture;
  final Map<int, PackDie> dice;

  static Future<DicePack> parse(String source) async {
    final l = lookupCoreLocalizations(deviceLocale());
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      throw FormatException(l.dicePackNotJson);
    }
    if (json is! Map || json['dice'] is! Map || json['texture'] is! String) {
      throw FormatException(l.dicePackMissingParts);
    }
    final dice = <int, PackDie>{};
    for (final MapEntry(:key, :value) in (json['dice'] as Map).entries) {
      final sides = int.tryParse('$key');
      if (sides == null || value is! Map) continue;
      dice[sides] = _die(l, sides, value);
    }
    if (dice.isEmpty) throw FormatException(l.dicePackNoDice);
    final ui.Image texture;
    try {
      final codec = await ui.instantiateImageCodec(base64Decode(json['texture'] as String));
      texture = (await codec.getNextFrame()).image;
    } catch (_) {
      throw FormatException(l.dicePackBadTexture);
    }
    return DicePack(
      name: json['name'] as String? ?? l.dicePackDefaultName,
      credit: json['credit'] as String? ?? '',
      texture: texture,
      dice: dice,
    );
  }

  static PackDie _die(CoreLocalizations l, int sides, Map<dynamic, dynamic> json) {
    List<double> numbers(String key) => [
      for (final n in (json[key] as List? ?? const [])) (n as num).toDouble(),
    ];
    final flat = numbers('positions');
    final uvs = numbers('uvs');
    final triangles = [
      for (final n in (json['triangles'] as List? ?? const [])) (n as num).toInt(),
    ];
    final count = flat.length ~/ 3;
    if (count == 0 || uvs.length != count * 2 || triangles.isEmpty || triangles.length % 3 != 0) {
      throw FormatException(l.dicePackDieIncomplete(sides));
    }
    if (triangles.any((i) => i < 0 || i >= count)) {
      throw FormatException(l.dicePackDieBadTriangles(sides));
    }
    var points = [
      for (var i = 0; i < count; i++) Vec3(flat[3 * i], flat[3 * i + 1], flat[3 * i + 2]),
    ];
    final center = points.reduce((a, b) => a + b) * (1 / count);
    final far = points.map((p) => (p - center).length).reduce((a, b) => a > b ? a : b);
    points = [for (final p in points) (p - center) * (1 / far)];
    final reads = <int, Vec3>{};
    for (final read in (json['reads'] as List? ?? const [])) {
      if (read is! Map || read['direction'] is! List) continue;
      final d = [for (final n in read['direction'] as List) (n as num).toDouble()];
      if (d.length == 3) reads[(read['value'] as num).toInt()] = Vec3(d[0], d[1], d[2]).normalized;
    }
    final needed = sides == 100
        ? [for (var t = 0; t < 10; t++) t * 10]
        : [for (var v = 1; v <= sides; v++) v];
    for (final v in needed) {
      if (!reads.containsKey(v)) throw FormatException(l.dicePackDieMissingFace(sides, v));
    }
    return PackDie(
      positions: points,
      uvs: Float32List.fromList(uvs),
      triangles: Uint16List.fromList(triangles),
      reads: reads,
    );
  }
}

class DiceLookSettings {
  static const threeDKey = 'dice.threeD';
  static const packKey = 'dice.packPath';
}

class DiceThreeD extends Notifier<bool> {
  @override
  bool build() => ref.watch(localPreferencesProvider)?.getBool(DiceLookSettings.threeDKey) ?? true;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(localPreferencesProvider)?.setBool(DiceLookSettings.threeDKey, enabled);
  }
}

final diceThreeDProvider = NotifierProvider<DiceThreeD, bool>(DiceThreeD.new);

class DicePackController extends AsyncNotifier<DicePack?> {
  @override
  Future<DicePack?> build() async {
    final path = ref.watch(localPreferencesProvider)?.getString(DiceLookSettings.packKey);
    if (path == null) return null;
    try {
      return await DicePack.parse(await File(path).readAsString());
    } catch (_) {
      return null;
    }
  }

  Future<DicePack> install(String source) async {
    final text = await File(source).readAsString();
    final pack = await DicePack.parse(text);
    final dir = await getApplicationSupportDirectory();
    final copy = File('${dir.path}/dice-pack.json');
    await copy.writeAsString(text);
    await ref.read(localPreferencesProvider)?.setString(DiceLookSettings.packKey, copy.path);
    state = AsyncData(pack);
    return pack;
  }

  Future<void> remove() async {
    final prefs = ref.read(localPreferencesProvider);
    final path = prefs?.getString(DiceLookSettings.packKey);
    await prefs?.remove(DiceLookSettings.packKey);
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
    state = const AsyncData(null);
  }
}

final dicePackProvider = AsyncNotifierProvider<DicePackController, DicePack?>(
  DicePackController.new,
);
