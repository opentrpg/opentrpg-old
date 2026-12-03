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
  `dice`, `spend`, `recover`, `damage`, `heal`, `down`, `concentration`.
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

## Pack sounds (B4.9)
Technical only: the same cues at the same moments, with a pack's sound in place of the built-in
file when the campaign has one. No new trigger, screen or setting.
- Contract: `GameSystemSounds` (mixed into `GameSystemUi`, defaults do nothing) has
  `campaignSounds(campaignId)` (a listenable that loads the campaign's sound lists) and
  `resolveSound(ref, campaignId:, cue:, elementSound:)`, which returns a local file path or null
  (null = built-in cue). Core knows only cue ids; the 5e module implements both.
- `soundResolverProvider` (`core/alerts/sound_resolver.dart`) asks the campaign's system; tests
  override it (`AlertProbe.packSound`).
- `SoundPlayer.playFile(path, {volume})` returns whether playback started. `AssetSoundPlayer`
  plays it with `DeviceFileSource` (`audio/ogg`) and returns false on a missing file or any
  player error.
- `SessionAlert.campaignId` (set by `raiseCampaignAlert`). `deliver` resolves only where it
  already played the cue (background, alert on, sound on); a null path or a file that does not
  play falls back to `play(cue)`. Resolver errors are swallowed.
- `SessionAlerts.playElementSound(campaignId, index, {cue})`: element sound, then the cue's pack
  sound, then the built-in cue; needs alerts and sound on. Unused until block 5.
- `campaignSoundsProvider(campaignId)` (`features/campaigns/data/campaign_sounds.dart`) is
  listened by `CampaignShell.build` while the campaign is open; it loads only while alerts and
  sound are on.
- `FileDiskCache.cacheDirectory(name)`, `pathOf(key)` and `retain(keys)` serve the sound cache.

## Background connection (Android)
Keeps the campaign hub open while the Android app is in the background, so the alerts above
still fire. Technical only: no screen, setting or permission prompt of its own.
- `BackgroundConnection` (`core/realtime/background_connection.dart`): `start(campaignName)`,
  `stop()`, `isRunning`, `disconnectRequests`. Default `NoopBackgroundConnection` (desktop,
  tests); `app/lib/main.dart` injects `ForegroundServiceConnection.create()`, which is the no-op
  outside Android or if the plugin cannot start.
- `ForegroundServiceConnection` uses `flutter_foreground_task` 11.0.3: service type `specialUse`,
  channel `session_connection` (low importance, no sound or vibration, private on the lock
  screen), title = campaign name, text `backgroundConnectionText`, one `Disconnect` button. Its
  task handler only forwards the button to the main isolate and stops the service; the hub keeps
  running in the main isolate. No auto-restart, no start on boot (the plugin's boot receiver and
  `RECEIVE_BOOT_COMPLETED` are removed in the manifest), stops when the task is removed.
- `campaignBackgroundProvider(campaignId)` is listened by the campaign shell next to
  `campaignRealtimeProvider`. It starts the service while signed in, with alerts enabled and the
  campaign name loaded; leaving the campaign, signing out, turning alerts off or Disconnect stop it.
- Disconnect sets `realtimeSuspendedProvider`: `CampaignRealtime` reports offline and drops the hub
  (no retries). The next resume clears it; the shell rejoins with the last `seq`, so the server
  replays what was missed or sends `sync.gap` (full refresh), see [realtime](realtime.md).
- Nothing stops the hub on pause. The resume after more than 30 s hidden still restarts it
  (`AppResumeWatcher` -> `networkGeneration`).
- While not in the foreground, `map.updated` and `map.fog.updated` only mark the maps stale; they
  are refetched on resume. Every other event refreshes as before.
- The service cannot be started from the background (Android 12+); it is started on entering the
  campaign, while the app is visible. Android 13+ without `POST_NOTIFICATIONS`: the service still
  runs, but its notification only appears in the Task Manager, not in the drawer.
- Manifest: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, the plugin's
  `ForegroundService` with `foregroundServiceType="specialUse"` and the
  `PROPERTY_SPECIAL_USE_FGS_SUBTYPE` justification. The plugin also merges `WAKE_LOCK` (partial
  wake lock while running) and `POST_NOTIFICATIONS`. `minSdk` unchanged (plugin: 21).

## Manual checks (CI cannot)
- Pack sounds: real decoding and playback of a pack's Ogg Opus file from the cache on Android
  and Linux (GStreamer), and the fallback to the built-in cue when the file is corrupt.
- Real D-Bus delivery on a Linux desktop and inside the Flatpak; real Opus playback once the
  files exist; the Android 13+ permission dialog; lock-screen rendering of a secret message;
  that a notification appears only when the window loses focus or the app is in the background.
- Background connection, on a real phone: the service survives screen off and Doze for a long
  session; the ongoing notification shows the campaign name and Disconnect; Disconnect drops the
  hub and the app reconnects on resume; alerts arrive with the app in the background; Android 14
  and 15 (`specialUse`, Task Manager stop), Android 10 to 13 start with the manifest type;
  battery use during a long session; behaviour with notifications denied.
