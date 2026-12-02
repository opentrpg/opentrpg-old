import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auto_update_check.dart';
import 'update_ui.dart';

/// The "Aplicación" rows about updates: the switch for the check on opening,
/// the one that installs new versions by itself, and the check by hand. Both ask the public releases on GitHub.
class UpdateSettingsTiles extends ConsumerWidget {
  const UpdateSettingsTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SwitchListTile(
        key: const Key('home-auto-updates'),
        secondary: const Icon(Icons.update),
        title: const Text('Avisar de versiones nuevas'),
        subtitle: const Text('Consulta GitHub al abrir la app, una vez al día'),
        value: ref.watch(autoUpdateCheckProvider),
        onChanged: (value) => ref.read(autoUpdateCheckProvider.notifier).set(value),
      ),
      SwitchListTile(
        key: const Key('home-auto-install-updates'),
        secondary: const Icon(Icons.download_for_offline_outlined),
        title: const Text('Instalar actualizaciones solas'),
        subtitle: const Text('Descarga la versión nueva e instálala sin preguntar'),
        value: ref.watch(autoUpdateInstallProvider),
        onChanged: (value) => ref.read(autoUpdateInstallProvider.notifier).set(value),
      ),
      ListTile(
        key: const Key('home-check-updates'),
        leading: const Icon(Icons.system_update_alt_outlined),
        title: const Text('Buscar actualizaciones'),
        subtitle: const Text('Consulta GitHub ahora'),
        onTap: () => checkForUpdatesFromMenu(context, ref),
      ),
    ],
  );
}
