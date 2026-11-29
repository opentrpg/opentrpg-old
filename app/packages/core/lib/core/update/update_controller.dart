import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../storage/local_preferences.dart';
import 'app_release.dart';
import 'github_releases_repository.dart';
import 'version_compare.dart';

/// Version of the installed app (`package_info_plus`), set by the hosts at
/// startup. Null disables the update checks (tests, unknown version).
final installedVersionProvider = Provider<String?>((ref) => null);

/// Current time for the once-a-day check; tests replace it.
final updateClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Opens a URL outside the app (the browser downloads the file). Tests replace it.
final urlOpenerProvider = Provider<Future<bool> Function(Uri url)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

enum UpdateCheckOutcome {
  /// A newer version is published (now in the controller's state).
  available,

  /// The installed version is the latest one (or nothing is published).
  upToDate,

  /// Not checked: checked less than a day ago or unknown installed version.
  skipped,

  /// GitHub could not be asked.
  failed,
}

/// The release on GitHub that is newer than the installed app, or null.
class UpdateController extends Notifier<AppRelease?> {
  static const lastCheckKey = 'update.lastCheck';
  static const checkInterval = Duration(days: 1);

  @override
  AppRelease? build() => null;

  /// Asks GitHub for the latest release, at most once a day unless [force].
  /// Never throws: errors give [UpdateCheckOutcome.failed].
  Future<UpdateCheckOutcome> check({bool force = false}) async {
    final installed = ref.read(installedVersionProvider);
    if (installed == null) return UpdateCheckOutcome.skipped;

    final prefs = ref.read(localPreferencesProvider);
    final now = ref.read(updateClockProvider)();
    final last = prefs?.getInt(lastCheckKey);
    if (!force &&
        last != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(last)) < checkInterval) {
      return UpdateCheckOutcome.skipped;
    }

    final AppRelease? latest;
    try {
      latest = await ref.read(githubReleasesRepositoryProvider).latest();
    } catch (_) {
      return UpdateCheckOutcome.failed;
    }
    if (!ref.mounted) return UpdateCheckOutcome.skipped;

    await prefs?.setInt(lastCheckKey, now.millisecondsSinceEpoch);
    final newer = latest != null && compareVersions(latest.version, installed) > 0;
    state = newer ? latest : null;
    return newer ? UpdateCheckOutcome.available : UpdateCheckOutcome.upToDate;
  }
}

final updateControllerProvider = NotifierProvider<UpdateController, AppRelease?>(
  UpdateController.new,
);
