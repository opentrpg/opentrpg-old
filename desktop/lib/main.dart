import 'dart:convert';
import 'dart:io';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/asset_sound_player.dart';
import 'package:opentrpg_core/core/alerts/local_notification_sink.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/app/open_trpg_app.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_localizations.dart';

import 'projector/multi_window_projector.dart';
import 'projector/projector_app.dart';
import 'secret_service_probe.dart';

const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (args.contains(keyringProbeArgument)) {
    exit(await _probeKeyring());
  }
  final window = await _windowArguments();
  if (window['window'] == ProjectorApp.windowKind) {
    runApp(ProjectorApp(palette: window['palette'] as String?));
    return;
  }
  final keystore = await hasUsableKeyring();
  if (!keystore) {
    debugPrint('OpenTRPG: no usable keyring; the session is kept in memory only.');
  }
  runApp(
    ProviderScope(
      overrides: [
        ...await hostOverrides(systems: hostGameSystems),
        notificationSinkProvider.overrideWithValue(await LocalNotificationSink.create()),
        soundPlayerProvider.overrideWithValue(AssetSoundPlayer()),
        if (!keystore) tokenStorageProvider.overrideWithValue(TokenStorage(MemorySecretStore())),
        projectorOutputProvider.overrideWith((ref) => MultiWindowProjectorOutput(ref)),
        desktopUiProvider.overrideWithValue(true),
      ],
      child: const OpenTrpgApp(localizationsDelegates: [Dnd5eLocalizations.delegate]),
    ),
  );
}

Future<int> _probeKeyring() async {
  const storage = PlatformSecretStore();
  const key = 'opentrpg.keyring_probe';
  try {
    await storage.write(key: key, value: 'ok');
    final read = await storage.read(key: key);
    await storage.delete(key: key);
    return read == 'ok' ? 0 : 3;
  } catch (_) {
    return 3;
  }
}

Future<Map<String, Object?>> _windowArguments() async {
  try {
    final arguments = (await WindowController.fromCurrentEngine()).arguments;
    if (arguments.isEmpty) return const {};
    return (jsonDecode(arguments) as Map).cast<String, Object?>();
  } catch (_) {
    return const {};
  }
}
