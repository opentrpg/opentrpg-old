import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/app/open_trpg_app.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'projector/multi_window_projector.dart';
import 'projector/projector_app.dart';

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
  final window = await _windowArguments();
  if (window['window'] == ProjectorApp.windowKind) {
    runApp(ProjectorApp(palette: window['palette'] as String?));
    return;
  }
  runApp(
    ProviderScope(
      overrides: [
        ...await hostOverrides(systems: hostGameSystems),
        projectorOutputProvider.overrideWith((ref) => MultiWindowProjectorOutput(ref)),
      ],
      child: const OpenTrpgApp(),
    ),
  );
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
