import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'app_release.dart';

enum UpdateInstallOutcome {
  /// The new version replaced this one: it starts on the next launch
  /// ([UpdateInstaller.restart] launches it now).
  readyToRestart,

  /// The system installer is open (Android asks the user to confirm).
  installerOpened,

  /// Nothing installed: the download or the installer failed.
  failed,
}

/// Downloads the file of a release and installs it, where the app can do so
/// by itself: the AppImage replaces itself on Linux and Android opens its
/// installer with the APK. Elsewhere [canInstall] is false and the release is
/// opened in the browser instead.
abstract class UpdateInstaller {
  bool get canInstall;

  /// Downloads [release] (reporting 0..1 to [onProgress]) and installs it.
  /// Never throws: errors give [UpdateInstallOutcome.failed].
  Future<UpdateInstallOutcome> install(AppRelease release, {ValueChanged<double>? onProgress});

  /// Closes this app and opens the installed version.
  Future<void> restart();
}

/// Nothing to install by itself (a desktop build that is not an AppImage,
/// other platforms, tests).
class NoUpdateInstaller implements UpdateInstaller {
  const NoUpdateInstaller();

  @override
  bool get canInstall => false;

  @override
  Future<UpdateInstallOutcome> install(AppRelease release, {ValueChanged<double>? onProgress}) async =>
      UpdateInstallOutcome.failed;

  @override
  Future<void> restart() async {}
}

/// Downloads [url] to [path], checking the size GitHub announced.
Future<void> _download(Dio dio, String url, String path, int size, ValueChanged<double>? onProgress) async {
  await dio.download(
    url,
    path,
    onReceiveProgress: (received, total) {
      final expected = total > 0 ? total : size;
      if (expected > 0) onProgress?.call((received / expected).clamp(0, 1).toDouble());
    },
  );
  final length = await File(path).length();
  if (size > 0 && length != size) {
    throw StateError('Descarga incompleta: $length de $size bytes.');
  }
}

/// The running AppImage ([appImagePath], from `$APPIMAGE`) replaces itself:
/// the new one is downloaded beside it and renamed over it, so a failed
/// download never leaves the app broken.
class AppImageUpdateInstaller implements UpdateInstaller {
  AppImageUpdateInstaller(this.appImagePath, {Dio? dio}) : _dio = dio ?? Dio();

  final String appImagePath;
  final Dio _dio;

  @override
  bool get canInstall => true;

  @override
  Future<UpdateInstallOutcome> install(AppRelease release, {ValueChanged<double>? onProgress}) async {
    final url = release.downloadUrl;
    if (url == null) return UpdateInstallOutcome.failed;
    final partial = '$appImagePath.update';
    try {
      await _download(_dio, url, partial, release.sizeBytes, onProgress);
      final chmod = await Process.run('chmod', ['755', partial]);
      if (chmod.exitCode != 0) throw StateError('chmod: ${chmod.stderr}');
      await File(partial).rename(appImagePath);
      return UpdateInstallOutcome.readyToRestart;
    } catch (_) {
      try {
        await File(partial).delete();
      } catch (_) {}
      return UpdateInstallOutcome.failed;
    }
  }

  @override
  Future<void> restart() async {
    await Process.start(appImagePath, const [], mode: ProcessStartMode.detached);
    exit(0);
  }
}

/// Downloads the APK to the app's cache and opens the Android installer,
/// which asks the user to confirm (and, the first time, to allow OpenTRPG to
/// install apps).
class ApkUpdateInstaller implements UpdateInstaller {
  ApkUpdateInstaller({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  bool get canInstall => true;

  @override
  Future<UpdateInstallOutcome> install(AppRelease release, {ValueChanged<double>? onProgress}) async {
    final url = release.downloadUrl;
    if (url == null) return UpdateInstallOutcome.failed;
    try {
      final path = '${(await getTemporaryDirectory()).path}/opentrpg-update.apk';
      await _download(_dio, url, path, release.sizeBytes, onProgress);
      final result = await OpenFilex.open(path, type: 'application/vnd.android.package-archive');
      return result.type == ResultType.done ? UpdateInstallOutcome.installerOpened : UpdateInstallOutcome.failed;
    } catch (_) {
      return UpdateInstallOutcome.failed;
    }
  }

  @override
  Future<void> restart() async {}
}

/// The installer for this platform; tests replace it.
final updateInstallerProvider = Provider<UpdateInstaller>((ref) {
  if (kIsWeb) return const NoUpdateInstaller();
  if (defaultTargetPlatform == TargetPlatform.android) return ApkUpdateInstaller();
  final appImage = Platform.environment['APPIMAGE'];
  if (defaultTargetPlatform == TargetPlatform.linux && appImage != null && appImage.isNotEmpty) {
    return AppImageUpdateInstaller(appImage);
  }
  return const NoUpdateInstaller();
});
