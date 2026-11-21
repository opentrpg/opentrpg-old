import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app.dart';

/// The game systems this build brings; the core never imports them.
const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: await hostOverrides(
        systems: hostGameSystems,
        installedBuild: await _installedBuild(),
      ),
      child: const OpenTrpgApp(),
    ),
  );
}

/// Build number of this APK (`version: x.y.z+build` in pubspec.yaml), or null
/// when it cannot be read (the update check is then skipped).
Future<int?> _installedBuild() async {
  try {
    return int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
  } catch (_) {
    return null;
  }
}
