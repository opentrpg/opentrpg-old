import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../storage/local_preferences.dart';
import 'app_release.dart';
import 'github_releases_repository.dart';
import 'version_compare.dart';

final installedVersionProvider = Provider<String?>((ref) => null);

final updateClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final urlOpenerProvider = Provider<Future<bool> Function(Uri url)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

enum UpdateCheckOutcome { available, upToDate, skipped, failed }

class UpdateController extends Notifier<AppRelease?> {
  static const lastCheckKey = 'update.lastCheck';
  static const checkInterval = Duration(days: 1);

  @override
  AppRelease? build() => null;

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
