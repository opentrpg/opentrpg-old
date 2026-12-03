import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/core_l10n.dart';
import 'alert_permission_tile.dart';
import 'alert_settings_labels.dart';

class AlertSettingsPage extends ConsumerWidget {
  const AlertSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(alertSettingsProvider);
    final controller = ref.read(alertSettingsProvider.notifier);
    final on = settings.enabled;
    final sound = on && settings.sound;
    Widget toggle(String key, String title, bool value, ValueChanged<bool>? onChanged) =>
        SwitchListTile(
          key: Key('alert-settings-$key'),
          title: Text(title),
          value: value,
          onChanged: onChanged,
        );
    Widget slider(String key, String title, double value, ValueChanged<double>? onChanged) =>
        ListTile(
          title: Text(title),
          subtitle: Slider(
            key: Key('alert-settings-$key'),
            value: value,
            label: '${(value * 100).round()}%',
            divisions: 10,
            onChanged: onChanged,
          ),
        );
    return Scaffold(
      key: const Key('settings-alerts'),
      appBar: AppBar(title: Text(l.alertSettingsTitle)),
      body: StyleBackground(
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            key: const Key('alert-settings-options'),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              SectionHeader(l.alertSettingsSectionNotifications),
              const AlertPermissionTile(),
              toggle('enabled', l.alertSettingsEnabled, on, controller.setEnabled),
              SectionHeader(l.alertSettingsSectionSound),
              toggle(
                'sound',
                l.alertSettingsSound,
                settings.sound,
                on ? controller.setSound : null,
              ),
              slider(
                'volume',
                l.alertSettingsVolume,
                settings.volume,
                sound ? controller.setVolume : null,
              ),
              toggle(
                'vibration',
                l.alertSettingsVibration,
                settings.vibration,
                on ? controller.setVibration : null,
              ),
              SectionHeader(l.alertSettingsSectionAlerts),
              toggle(
                'alert-sounds',
                l.alertSettingsAlertSounds,
                settings.alertSounds,
                sound ? controller.setAlertSounds : null,
              ),
              for (final kind in AlertKind.values)
                if (!kind.forDm)
                  toggle(
                    'event-${kind.name}',
                    alertKindLabel(l, kind),
                    settings.isOn(kind),
                    on ? (value) => controller.setEvent(kind, value) : null,
                  ),
              SectionHeader(l.alertSettingsSectionDm),
              for (final kind in AlertKind.values)
                if (kind.forDm)
                  toggle(
                    'event-${kind.name}',
                    alertKindLabel(l, kind),
                    settings.isOn(kind),
                    on ? (value) => controller.setEvent(kind, value) : null,
                  ),
              SectionHeader(l.alertSettingsSectionGame),
              toggle(
                'game-sounds',
                l.alertSettingsGameSounds,
                settings.gameSounds,
                sound ? controller.setGameSounds : null,
              ),
              slider(
                'game-volume',
                l.alertSettingsGameVolume,
                settings.gameVolume,
                sound && settings.gameSounds ? controller.setGameVolume : null,
              ),
              for (final cue in gameCues)
                toggle(
                  'cue-${cue.id}',
                  alertCueLabel(l, cue),
                  settings.cueOn(cue),
                  sound && settings.gameSounds ? (value) => controller.setCue(cue, value) : null,
                ),
              SectionHeader(l.alertSettingsSectionPack),
              toggle(
                'pack-sounds',
                l.alertSettingsPackSounds,
                settings.packSounds,
                sound ? controller.setPackSounds : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
