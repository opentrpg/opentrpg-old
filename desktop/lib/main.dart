import 'dart:convert';
import 'dart:io';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/app/open_trpg_app.dart';
import 'package:opentrpg_core/core/auth/token_storage.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'projector/multi_window_projector.dart';
import 'projector/projector_app.dart';
import 'secret_service_probe.dart';

/// The game systems this build brings; the core never imports them.
const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

/// The desktop host: the same app as Android (the same overrides, from the
/// core's [hostOverrides]) plus the table, a second window for the TV or the
/// projector ([MultiWindowProjectorOutput]). Each window has its own engine:
/// the one created for the table runs [ProjectorApp] instead. The main window
/// (title "OpenTRPG", 1400×900, at least 1100×700) is set by the runner in
/// `linux/runner/my_application.cc`.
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
  // Without a usable keyring (no Secret Service, or a locked one with no
  // prompter) libsecret aborts the process, so a child process tries it first
  // and the session then lives in memory only (sign in again on each start).
  final keystore = await hasUsableKeyring();
  if (!keystore) {
    debugPrint('OpenTRPG: no usable keyring; the session is kept in memory only.');
  }
  runApp(
    ProviderScope(
      overrides: [
        ...await hostOverrides(systems: hostGameSystems),
        if (!keystore) tokenStorageProvider.overrideWithValue(TokenStorage(MemorySecretStore())),
        projectorOutputProvider.overrideWith((ref) => MultiWindowProjectorOutput(ref)),
        // The interface of a computer: sidebar and tabs (Android keeps the phone's).
        desktopUiProvider.overrideWithValue(true),
      ],
      child: const OpenTrpgApp(),
    ),
  );
}

/// One write, read and delete in the secure storage ([keyringProbeArgument]).
/// No frame is ever drawn, so the runner never shows the window.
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

/// The arguments the window was created with (empty for the main window).
Future<Map<String, Object?>> _windowArguments() async {
  try {
    final arguments = (await WindowController.fromCurrentEngine()).arguments;
    if (arguments.isEmpty) return const {};
    return (jsonDecode(arguments) as Map).cast<String, Object?>();
  } catch (_) {
    return const {};
  }
}
