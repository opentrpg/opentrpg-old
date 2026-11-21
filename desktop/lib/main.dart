import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/app/open_trpg_app.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

/// The game systems this build brings; the core never imports them.
const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

/// The desktop host: the same app as Android, with the same overrides (the
/// core's [hostOverrides]). The window (title "OpenTRPG", 1400×900, at least
/// 1100×700) is set by the runner in `linux/runner/my_application.cc`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: await hostOverrides(systems: hostGameSystems),
      child: const OpenTrpgApp(),
    ),
  );
}
