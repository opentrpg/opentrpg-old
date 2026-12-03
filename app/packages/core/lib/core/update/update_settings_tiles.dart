import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_l10n.dart';
import 'auto_update_check.dart';
import 'update_ui.dart';

class UpdateSettingsTiles extends ConsumerWidget {
  const UpdateSettingsTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          key: const Key('home-auto-updates'),
          secondary: const Icon(Icons.update),
          title: Text(l.updateTilesNotifyTitle),
          subtitle: Text(l.updateTilesNotifySubtitle),
          value: ref.watch(autoUpdateCheckProvider),
          onChanged: (value) => ref.read(autoUpdateCheckProvider.notifier).set(value),
        ),
        SwitchListTile(
          key: const Key('home-auto-install-updates'),
          secondary: const Icon(Icons.download_for_offline_outlined),
          title: Text(l.updateTilesInstallTitle),
          subtitle: Text(l.updateTilesInstallSubtitle),
          value: ref.watch(autoUpdateInstallProvider),
          onChanged: (value) => ref.read(autoUpdateInstallProvider.notifier).set(value),
        ),
        ListTile(
          key: const Key('home-check-updates'),
          leading: const Icon(Icons.system_update_alt_outlined),
          title: Text(l.updateTilesCheckTitle),
          subtitle: Text(l.updateTilesCheckSubtitle),
          onTap: () => checkForUpdatesFromMenu(context, ref),
        ),
      ],
    );
  }
}
