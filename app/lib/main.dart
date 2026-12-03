import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/asset_sound_player.dart';
import 'package:opentrpg_core/core/alerts/local_notification_sink.dart';
import 'package:opentrpg_core/core/alerts/session_alerts.dart';
import 'package:opentrpg_core/core/app/host_bootstrap.dart';
import 'package:opentrpg_core/core/realtime/background_connection.dart';
import 'package:opentrpg_core/core/realtime/foreground_service_connection.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_localizations.dart';

import 'app.dart';

const List<GameSystemUi> hostGameSystems = [Dnd5eUi()];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        ...await hostOverrides(systems: hostGameSystems),
        notificationSinkProvider.overrideWithValue(await LocalNotificationSink.create()),
        soundPlayerProvider.overrideWithValue(AssetSoundPlayer()),
        backgroundConnectionProvider.overrideWithValue(ForegroundServiceConnection.create()),
      ],
      child: const OpenTrpgApp(localizationsDelegates: [Dnd5eLocalizations.delegate]),
    ),
  );
}
