# Session alerts (`core/alerts`)

Infrastructure only (B4.4): today's in-app notices are unchanged; when the app is in the
background they can also raise a system notification and a sound. Which events alert, the
wording and any settings screen belong to block 5.

## Pieces
- `NotificationSink`: `show(id, title, body, {secret, quiet, vibrate})`, `requestPermission()`,
  `isPermitted`, `openSettings()`. Default `NoopNotificationSink`; the hosts inject
  `LocalNotificationSink` (`flutter_local_notifications`, Android and Linux). If the plugin cannot
  start, `create` falls back to the no-op sink.
- `SoundPlayer`: `play(cue, {volume})`. Default `SilentSoundPlayer`; the hosts inject
  `AssetSoundPlayer` (`audioplayers`), which plays `assets/sounds/<cue id>.opus` only when the
  asset manifest lists it, so a cue without a file stays silent. Cue ids are fixed (`AlertCue.id`):
  `level-up`, `rest`, `message`, `request`, `approved`, `rejected`, `turn`, `shop`, `activation`,
  `dice`.
- The `.opus` files and the `assets/sounds/` declaration in both pubspecs come with the built-in
  sounds delivery (B4.5); the player only reads the asset manifest, so a missing file is silent.
- `AlertSettings` (`alerts.*` preferences): enabled, sound, vibration, volume 0.7 and one flag
  per `AlertKind`; the defaults are the single `alertDefaults` map. No screen edits them yet.
- `SessionAlerts.deliver(alert, {inApp})` always runs `inApp` first (the existing notice), then,
  only in the background, with the alert enabled and not a duplicate: the cue (if sound is on)
  and the system notification.

## Rules
- Foreground = `AppLifecycleState.resumed` (or unknown); in tests `appInForegroundProvider` is
  overridden.
- Dedupe: the same alert key within `dedupeWindow` (10 s) raises nothing more (the server sends
  `levelUp.granted` twice to the owner; several desktop tabs share one `SessionAlerts`). Event
  `seq` (B4.1) replaces the window later.
- Secret messages: the notification body is always the generic `alertsSecretBody` and Android
  visibility is `secret` (nothing on the lock screen).
- Android channels: `session_alerts`, `session_alerts_still` (no vibration) and
  `session_alerts_quiet` (low importance). They play no sound of their own: the cue is the only
  sound, so the sound setting governs it.
- Permission: nothing asks on its own. `SessionAlerts.requestPermission()` (Android 13+ dialog)
  and `notificationsPermitted` are there for the flow that will ask; when denied, the in-app
  notices keep working.
- Wiring today (`campaign_shell_realtime.dart`, via `raiseCampaignAlert`): the player's secret
  message, the system notices (5e: level granted, rest; `CampaignEventNotice.alert`/`cue`), a
  resolved change request and the membership removal. The notification title is the campaign
  name.
- `levelUp.completed` is parsed into the 5e `LevelUpCompleted` class; nothing shows it yet.

## Android build
- `flutter_local_notifications` 23 needs `compileSdk = 37` and core library desugaring
  (`desugar_jdk_libs` 2.1.4). `minSdk` stays Flutter's default (24); the plugins need 24
  (notifications) and 19 (audio). The plugin merges `POST_NOTIFICATIONS` and `VIBRATE`.

## Manual checks (CI cannot)
- Real D-Bus delivery on a Linux desktop and inside the Flatpak; real Opus playback once the
  files exist; the Android 13+ permission dialog; lock-screen rendering of a secret message;
  that a notification appears only when the window loses focus or the app is in the background.
