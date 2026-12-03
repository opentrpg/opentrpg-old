import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/files/file_transfer.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/server/server_config.dart';
import 'package:opentrpg_core/core/server/server_config_repository.dart';
import 'package:opentrpg_core/core/server/server_probe.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/features/systems/data/systems_repository.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

class FakeServerConfigRepository implements ServerConfigRepository {
  FakeServerConfigRepository([ServerConfig? initial]) : stored = initial ?? ServerConfig();

  ServerConfig stored;

  @override
  ServerConfig load() => stored;

  @override
  Future<void> save(ServerConfig config) async => stored = config;
}

const testServerUrl = 'http://trpg.example.com:8080';

Override fakeServerConfigOverride({String baseUrl = testServerUrl}) =>
    serverConfigRepositoryProvider.overrideWithValue(
      FakeServerConfigRepository(ServerConfig(baseUrl: baseUrl)),
    );

class FakeServerProbe implements ServerProbe {
  FakeServerProbe({this.result, this.failure});

  ServerProbeResult? result;
  ServerProbeException? failure;
  final List<({String url, String? pinned})> calls = [];

  @override
  HttpClientAdapter Function()? get adapterFactory => null;

  @override
  Future<ServerProbeResult> check(String baseUrl, {String? pinnedFingerprint}) async {
    calls.add((url: baseUrl, pinned: pinnedFingerprint));
    if (failure != null) {
      final f = failure!;
      if (f.failure == ServerProbeFailure.certificate &&
          pinnedFingerprint != null &&
          pinnedFingerprint == f.fingerprint) {
        return result!;
      }
      throw f;
    }
    return result!;
  }
}

const dnd5eGameSystem = GameSystem(
  id: 'dnd5e',
  name: 'Dungeons & Dragons 5e (SRD 5.1)',
  version: '5.1',
  isDefault: true,
  items: dnd5eSystemItems,
);

const dnd5eSystemItems = SystemItems(
  categories: [
    SystemItemOption(key: 'Weapon', label: 'Weapon'),
    SystemItemOption(key: 'Armor', label: 'Armor'),
    SystemItemOption(key: 'Shield', label: 'Shield'),
    SystemItemOption(key: 'AdventuringGear', label: 'Adventuring gear'),
    SystemItemOption(key: 'Tool', label: 'Tool'),
    SystemItemOption(key: 'Mount', label: 'Mount or vehicle'),
    SystemItemOption(key: 'Consumable', label: 'Consumable'),
    SystemItemOption(key: 'MagicItem', label: 'Magic item'),
    SystemItemOption(key: 'Other', label: 'Other'),
  ],
  filters: [
    SystemItemFilter(
      key: 'rarity',
      label: 'Rarity',
      values: [
        SystemItemOption(key: 'Common', label: 'Common'),
        SystemItemOption(key: 'Uncommon', label: 'Uncommon'),
        SystemItemOption(key: 'Rare', label: 'Rare'),
        SystemItemOption(key: 'VeryRare', label: 'Very rare'),
        SystemItemOption(key: 'Legendary', label: 'Legendary'),
        SystemItemOption(key: 'Artifact', label: 'Artifact'),
        SystemItemOption(key: 'Varies', label: 'Varies'),
      ],
    ),
    SystemItemFilter(
      key: 'magic',
      label: 'Magic',
      values: [SystemItemOption(key: 'true', label: 'Magic items')],
    ),
  ],
);

class FakeSystemsRepository implements SystemsRepository {
  FakeSystemsRepository([List<GameSystem>? systems]) : systems = systems ?? const [dnd5eGameSystem];

  final List<GameSystem> systems;

  @override
  Future<List<GameSystem>> list() async => systems;
}

Override fakeSystemsOverride([List<GameSystem>? systems]) =>
    systemsRepositoryProvider.overrideWithValue(FakeSystemsRepository(systems));

Override dnd5eSystemsOverride() => gameSystemsProvider.overrideWithValue(const [Dnd5eUi()]);

class OfflineConnectivity extends ConnectivityController {
  @override
  ConnectivityStatus build() => const ConnectivityStatus(hasNetwork: false);
}

class FakeFileTransfer {
  FakeFileTransfer({this.picked, Uint8List? contents}) : contents = contents ?? Uint8List(0);

  PickedLocalFile? picked;
  Uint8List contents;
  final List<({String fileName, Uint8List bytes})> saved = [];
  final List<List<String>?> pickedExtensions = [];

  List<Override> get overrides => [
    localFilePickerProvider.overrideWithValue(({List<String>? extensions}) async {
      pickedExtensions.add(extensions);
      return picked;
    }),
    localFileReaderProvider.overrideWithValue((path) async => contents),
    fileSaverProvider.overrideWithValue(({
      required String fileName,
      required Uint8List bytes,
      String mimeType = 'application/octet-stream',
    }) async {
      saved.add((fileName: fileName, bytes: bytes));
      return true;
    }),
  ];
}
