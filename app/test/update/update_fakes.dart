import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/update/app_release.dart';
import 'package:opentrpg_core/core/update/github_releases_repository.dart';
import 'package:opentrpg_core/core/update/update_controller.dart';
import 'package:opentrpg_core/core/update/update_installer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

const releaseApk =
    'https://github.com/opentrpg/opentrpg/releases/download/v0.4.0/opentrpg-0.4.0.apk';

AppRelease fakeRelease({String version = '0.4.0', String? downloadUrl = releaseApk}) => AppRelease(
  version: version,
  notes: 'Mejoras en el mapa.',
  pageUrl: 'https://github.com/opentrpg/opentrpg/releases/tag/v$version',
  downloadUrl: downloadUrl,
  sizeBytes: 25 * 1024 * 1024,
);

class FakeReleasesRepository implements GitHubReleasesRepository {
  FakeReleasesRepository([this.release]);

  AppRelease? release;
  Object? error;
  int calls = 0;

  @override
  String? get assetSuffix => '.apk';

  @override
  Future<AppRelease?> latest() async {
    calls++;
    if (error != null) throw error!;
    return release;
  }
}

/// Installs at once with [outcome], recording what it was asked.
class FakeUpdateInstaller implements UpdateInstaller {
  FakeUpdateInstaller([this.outcome = UpdateInstallOutcome.readyToRestart]);

  UpdateInstallOutcome outcome;
  final installed = <String>[];
  int restarts = 0;

  @override
  bool get canInstall => true;

  @override
  Future<UpdateInstallOutcome> install(AppRelease release, {void Function(double)? onProgress}) async {
    onProgress?.call(0.5);
    installed.add(release.version);
    return outcome;
  }

  @override
  Future<void> restart() async => restarts++;
}

List<Override> updateOverrides(
  FakeReleasesRepository repository, {
  String? installed = '0.3.0',
  SharedPreferences? prefs,
  DateTime Function()? clock,
  List<Uri>? opened,
  UpdateInstaller? installer,
}) => [
  fakeServerConfigOverride(),
  githubReleasesRepositoryProvider.overrideWithValue(repository),
  installedVersionProvider.overrideWithValue(installed),
  if (prefs != null) localPreferencesProvider.overrideWithValue(prefs),
  if (clock != null) updateClockProvider.overrideWithValue(clock),
  // Tests run as Android: without a fake the real APK installer would download.
  updateInstallerProvider.overrideWithValue(installer ?? const NoUpdateInstaller()),
  if (opened != null)
    urlOpenerProvider.overrideWithValue((url) async {
      opened.add(url);
      return true;
    }),
];
