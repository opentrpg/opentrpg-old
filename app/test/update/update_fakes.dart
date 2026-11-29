import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/update/app_release.dart';
import 'package:opentrpg_core/core/update/github_releases_repository.dart';
import 'package:opentrpg_core/core/update/update_controller.dart';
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

List<Override> updateOverrides(
  FakeReleasesRepository repository, {
  String? installed = '0.3.0',
  SharedPreferences? prefs,
  DateTime Function()? clock,
  List<Uri>? opened,
}) => [
  fakeServerConfigOverride(),
  githubReleasesRepositoryProvider.overrideWithValue(repository),
  installedVersionProvider.overrideWithValue(installed),
  if (prefs != null) localPreferencesProvider.overrideWithValue(prefs),
  if (clock != null) updateClockProvider.overrideWithValue(clock),
  if (opened != null)
    urlOpenerProvider.overrideWithValue((url) async {
      opened.add(url);
      return true;
    }),
];
