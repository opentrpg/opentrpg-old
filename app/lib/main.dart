import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'app.dart';

/// The game systems this build brings; the core never imports them.
const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: await hostOverrides(systems: hostGameSystems),
      child: const OpenTrpgApp(),
    ),
  );
}
