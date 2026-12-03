import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';

class AlertPermissionTile extends ConsumerStatefulWidget {
  const AlertPermissionTile({super.key});

  @override
  ConsumerState<AlertPermissionTile> createState() => _AlertPermissionTileState();
}

class _AlertPermissionTileState extends ConsumerState<AlertPermissionTile> {
  late Future<bool> _permitted = ref.read(sessionAlertsProvider).notificationsPermitted;

  Future<void> _turnOn() async {
    final alerts = ref.read(sessionAlertsProvider);
    if (!await alerts.requestPermission()) {
      await ref.read(notificationSinkProvider).openSettings();
    }
    if (!mounted) return;
    setState(() {
      _permitted = alerts.notificationsPermitted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<bool>(
      future: _permitted,
      builder: (context, snapshot) {
        final permitted = snapshot.data ?? true;
        return ListTile(
          key: const Key('alert-settings-permission'),
          leading: const AppIcon(AppIcons.bell),
          title: Text(permitted ? l.alertSettingsPermissionOn : l.alertSettingsPermissionOff),
          trailing: permitted
              ? null
              : TextButton(
                  key: const Key('alert-settings-turn-on'),
                  onPressed: _turnOn,
                  child: Text(l.alertSettingsTurnOn),
                ),
        );
      },
    );
  }
}
