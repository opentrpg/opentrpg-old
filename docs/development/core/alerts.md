# Session alerts (`core/alerts`)

What the table tells the user and how: a sound, a system notification and, for what is left to
do, the "To do" tray ([session](session.md)). Nothing opens a screen by itself.

## Pieces
- `NotificationSink`: `show(id, title, body, {secret, quiet, vibrate})`, `requestPermission()`,
  `isPermitted`, `openSettings()`. Default `NoopNotificationSink`; the hosts inject
  `LocalNotificationSink` (`flutter_local_notifications`, Android and Linux). If the plugin cannot
  start, `create` falls back to the no-op sink.
- `SoundPlayer`: `play(cue, {volume})`. Default `SilentSoundPlayer`; the hosts inject
  `AssetSoundPlayer` (`audioplayers`), which plays `assets/sounds/<cue id>.opus` only when the
  asset manifest lists it, so a cue without a file stays silent. It plays with `respectSilence`,
  so the system silent mode mutes it. Cue ids are fixed (`AlertCue.id`): `level-up`, `rest`,
  `message`, `request`, `approved`, `rejected`, `turn`, `shop`, `activation`, `dice`, `spend`,
  `recover`, `damage`, `heal`, `down`, `concentration`. Each cue has a group (`alerts` or `game`)
  and a burst rank (level-up 0, message 1, approved/rejected 2, rest 3, shop 4, the rest 5).
- `AlertKind` is one row of the event matrix: its cue, where it notifies (`AlertNotify.always`
  or `background`) and whether it is quiet. `SessionAlert` carries the kind, a dedupe `key`, an
  optional title (default: the campaign name, `alertTitleProvider`), the body, `secret`, the
  related `screen` and `once`.
- `SessionAlerts.deliver(alert, {inApp})`: runs `inApp`, then drops duplicates and rows that are
  off, plays the cue and shows the notification (below). `playCue(cue, {campaignId, burst})` plays
  a game cue (no notification). `catchUp()` opens the reconnection window.
- `AlertScreenMarker(screen:)` registers an open related screen in `openAlertScreensProvider`
  (`AlertScreens.approvals`, `messages`, `shops`, per campaign).

## Event matrix (as implemented)
| Row | Trigger | Cue | Notification | To do / badge |
|---|---|---|---|---|
| Level granted | `levelUp.granted` for an own character with `pendingLevelUpTo` (5e notice) | `level-up` | always | level-up item, My session badge |
| Secret message | `message.received` (players) | `message` | always, body "Secret message from the DM", lock-screen secret | message item, envelope badge |
| Request approved / rejected | `changeRequest.resolved` (requester) or `restRequest.updated` whose request (`GET /rest-requests/{id}`) is Approved/Rejected | `approved` / `rejected` | background only | rest rolls or prepare spells items when the sheet asks for them |
| Party rest | `party.rest` (5e notice) | `rest` | always | rest rolls item when `restRollsPending` |
| New day | `party.newDay` (5e notice) | `rest`, half volume, quiet channel | always | prepare spells item when `spellPreparationPending` |
| Shop opened | `shop.updated` whose shop was not open in the last list (players) | `shop` | always | dot on Shops (existing) |
| Your turn | `encounter.updated` whose active combatant is an own character; key `round:combatant`, once | `turn` | background only, no in-app notice | none |
| Session started | `session.updated` whose session has `startedAt` within 10 s of the event (players) | `activation` | always | none |
| Removed | `membership.removed` | none | always | back home with "You are no longer part of <campaign>" |
| Player request (DM) | `changeRequest.updated` / `restRequest.updated` whose request is pending and created within 10 s of the event | `request` | background only (desktop: unfocused or minimized) | approvals badge (existing) |

"Player completed level" makes no sound or notification; the DM sees it, with "seen" and a read
secret message, in "Sent to the table" ([session](session.md)).
The DM device never alerts what it caused: the DM gets only the request row.

## Game cues
- `spend`: own spell slot or class resource spent (5e `spendSpellSlot`, `spendResource`, a cast
  with a slot). `recover`: own restore of a slot or resource, or a realtime delta that lowers
  `used` on an own resource. `damage` / `heal` / `down`: a realtime delta that changes the HP
  (plus temporary HP) of an own character (`GameSystemSounds.changeCue`, 5e `dnd5eChangeCue`).
  Deltas this device caused are skipped: the delta version is already held, or the character had
  a write from this device in the last 5 s (`LocalWrites`, marked by `LocalWriteInterceptor` on
  every non-GET request to `/characters/{id}`). Only the open sheet (`characterControllerProvider`)
  is compared.
- `concentration`: concentration lost after a failed save or ended by the server
  (`resolveDamageOutcome`). `activation`: casting a concentration spell or one whose duration is
  not instantaneous; also the session start row.
- `dice`: every roll recorded by `DiceController.record` (virtual dice only; typed physical
  results are not recorded there).
- Not wired yet: activation of features (not spells) with a duration; `recover` after a rest that
  arrives as a full refresh instead of a delta.

## Rules
- Foreground = `AppLifecycleState.resumed` (or unknown); on Linux an unfocused or minimized
  window is not resumed. In tests `appInForegroundProvider` is overridden.
- Related screen: in the foreground, an alert whose `screen` is open makes no sound and no
  notification (approvals open and a request arrives, the inbox open and a message arrives, a
  shops screen open and a shop opens).
- Notification: rows marked always show it in the foreground too; background rows only when not
  resumed. A row that sounds without a notification vibrates (`alertHapticsProvider`) when
  vibration is on.
- Dedupe: the same key within 10 s raises nothing more; `once` keys never repeat in the run
  (turn, level, message, requests, removal).
- Burst: within 3 s of a played cue, another cue plays only if it ranks higher (so a lower one is
  dropped and a level-up still sounds after a shop). `playCue(..., burst: true)` (realtime game
  cues) joins it; own actions do not.
- Catch-up: when the hub connects again after having been connected (`CampaignRealtime`), for 3 s
  only the first cue plays; the replayed events still notify and their items are in "To do".
- Never a sound for navigation, forms, typed physical rolls, network or system errors.

## Settings (`AlertSettings`, `alerts.*` preferences, screen `/settings/alerts`)
- Profile > "Alerts and sounds": notification permission status with "Turn on" (asks the system,
  else opens the system settings), Table alerts (master), Sounds (master), App volume (0.7,
  independent of the system volume), Vibration.
- Alerts group (on): its switch and one switch per matrix row; the DM row apart.
- Game group (on, game volume 0.4 of the app volume): its switch, its volume and one switch per
  game cue.
- Pack sounds (off): pack sounds replace the cues only when on; `campaignSoundsProvider` loads
  only then.

## Permission screen (Android)
- `AlertPermissionGate` in `AppShell` claims `AlertPermissionPrompt` after the first frame of the
  signed-in shell and pushes `/alerts/permission`: bell, "Table alerts", the explanation, "Turn on
  alerts" (`requestPermission()`, the system dialog) and "Not now".
- Only where `alertPromptPlatformProvider` is true (Android); Linux has no permission concept.
  Not when already permitted. Once per app run. "Not now" or back count one postponement
  (`alerts.prompt.postponed`); after two it never comes back; "Turn on" ends it
  (`alerts.prompt.answered`). The settings screen keeps the switch and "Turn on".

## Android build
- `flutter_local_notifications` 23 needs `compileSdk = 37` and core library desugaring
  (`desugar_jdk_libs` 2.1.4). `minSdk` stays Flutter's default (24); the plugins need 24
  (notifications) and 19 (audio). The plugin merges `POST_NOTIFICATIONS` and `VIBRATE`.

## Pack sounds
The same cues at the same moments, with a pack's sound in place of the built-in file when the
campaign has one and the Pack sounds setting is on (off by default).
- Contract: `GameSystemSounds` (mixed into `GameSystemUi`, defaults do nothing) has
  `campaignSounds(campaignId)` (a listenable that loads the campaign's sound lists) and
  `resolveSound(ref, campaignId:, cue:, elementSound:)`, which returns a local file path or null
  (null = built-in cue). Core knows only cue ids; the 5e module implements both.
- `soundResolverProvider` (`core/alerts/sound_resolver.dart`) asks the campaign's system; tests
  override it (`AlertProbe.packSound`).
- `SoundPlayer.playFile(path, {volume})` returns whether playback started. `AssetSoundPlayer`
  plays it with `DeviceFileSource` (`audio/ogg`) and returns false on a missing file or any
  player error.
- `SessionAlert.campaignId`. Resolution happens only where a cue plays and pack sounds are on; a
  null path or a file that does not play falls back to `play(cue)`. Resolver errors are swallowed.
- `SessionAlerts.playElementSound(campaignId, index, {cue})`: element sound, then the cue's pack
  sound, then the built-in cue; needs alerts, sound and pack sounds on. Nothing calls it yet.
- `campaignSoundsProvider(campaignId)` (`features/campaigns/data/campaign_sounds.dart`) is
  listened by `CampaignShell.build` while the campaign is open; it loads only while alerts, sound
  and pack sounds are on.
- `FileDiskCache.cacheDirectory(name)`, `pathOf(key)` and `retain(keys)` serve the sound cache.

## Background connection (Android)
Keeps the campaign hub open while the Android app is in the background, so the alerts above
still fire. No screen or setting of its own: it follows the Table alerts switch.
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
  `campaignRealtimeProvider`. It starts the service when the campaign opens, while signed in, with
  alerts enabled and the campaign name loaded; leaving the campaign, signing out, an ended sign-in
  (`sessionEndedProvider`), turning alerts off or Disconnect stop it.
- `campaignTableOpenProvider(campaignId)`: a `session.updated` whose game session is Done starts a
  30 min timer (`backgroundLingerProvider`) that stops the service; a started session cancels it
  and starts the service again if the app is visible.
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
- Real D-Bus delivery on a Linux desktop and inside the Flatpak; real playback of the built-in
  Opus cues; the Android 13+ permission dialog after the permission screen; lock-screen rendering
  of a secret message; that the DM's request notification appears only when the window loses
  focus or is minimized; silent mode muting the cues while vibration still works; the haptic
  vibration of foreground alerts; the 30 min stop after the DM closes the session.
- Background connection, on a real phone: the service survives screen off and Doze for a long
  session; the ongoing notification shows the campaign name and Disconnect; Disconnect drops the
  hub and the app reconnects on resume; alerts arrive with the app in the background; Android 14
  and 15 (`specialUse`, Task Manager stop), Android 10 to 13 start with the manifest type;
  battery use during a long session; behaviour with notifications denied.
