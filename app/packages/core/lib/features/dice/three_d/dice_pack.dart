import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/local_preferences.dart';
import 'geometry.dart';

/// One die of a [DicePack]: a textured mesh and, for each value, the
/// direction that faces the viewer when it comes up.
class PackDie {
  PackDie({required this.positions, required this.uvs, required this.triangles, required this.reads});

  /// x, y, z per vertex, scaled so the farthest one is at 1.
  final List<Vec3> positions;

  /// u, v (0..1) per vertex, on the pack's texture.
  final Float32List uvs;

  /// Three vertex indices per triangle, counter-clockwise seen from outside.
  final Uint16List triangles;

  /// Value → the direction (unit) that points at the viewer when it is rolled.
  final Map<int, Vec3> reads;
}

/// Dice made by someone else, loaded from a file the user picks (never
/// shipped with the app: their license is the author's). The file is JSON:
///
/// ```json
/// {
///   "name": "Espaciales", "credit": "Autor (enlace)",
///   "texture": "<PNG or JPEG in base64>",
///   "dice": {
///     "20": {
///       "positions": [x, y, z, ...], "uvs": [u, v, ...], "triangles": [i, j, k, ...],
///       "reads": [{"value": 20, "direction": [x, y, z]}, ...]
///     }
///   }
/// }
/// ```
///
/// A d100 is drawn as two dice: the tens die ("100", read as 0, 10 … 90)
/// and a d10 for the units ("10", where 10 reads as 0); the built-in ones
/// stand in for whatever the pack lacks.
class DicePack {
  DicePack({required this.name, required this.credit, required this.texture, required this.dice});

  final String name;
  final String credit;
  final ui.Image texture;
  final Map<int, PackDie> dice;

  /// Reads a pack; a [FormatException] says (in Spanish) what is wrong.
  static Future<DicePack> parse(String source) async {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      throw const FormatException('El archivo no es un paquete de dados (JSON).');
    }
    if (json is! Map || json['dice'] is! Map || json['texture'] is! String) {
      throw const FormatException('Al paquete le faltan los dados o la textura.');
    }
    final dice = <int, PackDie>{};
    for (final MapEntry(:key, :value) in (json['dice'] as Map).entries) {
      final sides = int.tryParse('$key');
      if (sides == null || value is! Map) continue;
      dice[sides] = _die(sides, value);
    }
    if (dice.isEmpty) throw const FormatException('El paquete no trae ningún dado.');
    final ui.Image texture;
    try {
      final codec = await ui.instantiateImageCodec(base64Decode(json['texture'] as String));
      texture = (await codec.getNextFrame()).image;
    } catch (_) {
      throw const FormatException('No se pudo leer la textura del paquete.');
    }
    return DicePack(
      name: json['name'] as String? ?? 'Paquete de dados',
      credit: json['credit'] as String? ?? '',
      texture: texture,
      dice: dice,
    );
  }

  static PackDie _die(int sides, Map<dynamic, dynamic> json) {
    List<double> numbers(String key) =>
        [for (final n in (json[key] as List? ?? const [])) (n as num).toDouble()];
    final flat = numbers('positions');
    final uvs = numbers('uvs');
    final triangles = [for (final n in (json['triangles'] as List? ?? const [])) (n as num).toInt()];
    final count = flat.length ~/ 3;
    if (count == 0 || uvs.length != count * 2 || triangles.isEmpty || triangles.length % 3 != 0) {
      throw FormatException('El d$sides del paquete está incompleto.');
    }
    if (triangles.any((i) => i < 0 || i >= count)) {
      throw FormatException('El d$sides del paquete tiene triángulos fuera de rango.');
    }
    var points = [for (var i = 0; i < count; i++) Vec3(flat[3 * i], flat[3 * i + 1], flat[3 * i + 2])];
    final center = points.reduce((a, b) => a + b) * (1 / count);
    final far = points.map((p) => (p - center).length).reduce((a, b) => a > b ? a : b);
    points = [for (final p in points) (p - center) * (1 / far)];
    final reads = <int, Vec3>{};
    for (final read in (json['reads'] as List? ?? const [])) {
      if (read is! Map || read['direction'] is! List) continue;
      final d = [for (final n in read['direction'] as List) (n as num).toDouble()];
      if (d.length == 3) reads[(read['value'] as num).toInt()] = Vec3(d[0], d[1], d[2]).normalized;
    }
    // The tens die of a d100 reads 0, 10 … 90.
    final needed = sides == 100 ? [for (var t = 0; t < 10; t++) t * 10] : [for (var v = 1; v <= sides; v++) v];
    for (final v in needed) {
      if (!reads.containsKey(v)) throw FormatException('Al d$sides del paquete le falta la cara $v.');
    }
    return PackDie(
      positions: points,
      uvs: Float32List.fromList(uvs),
      triangles: Uint16List.fromList(triangles),
      reads: reads,
    );
  }
}

/// Where the chosen pack is kept (a copy in the app's files) and whether the
/// dice are shown in 3D at all.
class DiceLookSettings {
  static const threeDKey = 'dice.threeD';
  static const packKey = 'dice.packPath';
}

/// Whether rolls show the dice tumbling in 3D. On by default.
class DiceThreeD extends Notifier<bool> {
  @override
  bool build() => ref.watch(localPreferencesProvider)?.getBool(DiceLookSettings.threeDKey) ?? true;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(localPreferencesProvider)?.setBool(DiceLookSettings.threeDKey, enabled);
  }
}

final diceThreeDProvider = NotifierProvider<DiceThreeD, bool>(DiceThreeD.new);

/// The pack in use, or null for the built-in dice.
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

  /// Checks the pack at [source], keeps a copy and uses it. Throws a
  /// [FormatException] when it is not a valid pack (nothing changes then).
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

  /// Back to the built-in dice.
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

final dicePackProvider = AsyncNotifierProvider<DicePackController, DicePack?>(DicePackController.new);
