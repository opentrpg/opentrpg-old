import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import 'app_release.dart';

enum UpdateInstallOutcome { readyToRestart, installerOpened, failed }

abstract class UpdateInstaller {
  bool get canInstall;

  Future<UpdateInstallOutcome> install(AppRelease release, {ValueChanged<double>? onProgress});

  Future<void> restart();
}

class NoUpdateInstaller implements UpdateInstaller {
  const NoUpdateInstaller();

  @override
  bool get canInstall => false;

  @override
  Future<UpdateInstallOutcome> install(
    AppRelease release, {
    ValueChanged<double>? onProgress,
  }) async => UpdateInstallOutcome.failed;

  @override
  Future<void> restart() async {}
}

@visibleForTesting
Future<void> downloadUpdate(
  Dio dio,
  String url,
  String path,
  int size,
  ValueChanged<double>? onProgress,
) async {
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
    throw StateError(
      lookupCoreLocalizations(deviceLocale()).updateDownloadIncomplete(length, size),
    );
  }
}

class AppImageUpdateInstaller implements UpdateInstaller {
  AppImageUpdateInstaller(this.appImagePath, {Dio? dio}) : _dio = dio ?? Dio();

  final String appImagePath;
  final Dio _dio;

  @override
  bool get canInstall => true;

  @override
  Future<UpdateInstallOutcome> install(
    AppRelease release, {
    ValueChanged<double>? onProgress,
  }) async {
    final url = release.downloadUrl;
    if (url == null) return UpdateInstallOutcome.failed;
    final partial = '$appImagePath.update';
    try {
      await downloadUpdate(_dio, url, partial, release.sizeBytes, onProgress);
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

class ApkUpdateInstaller implements UpdateInstaller {
  ApkUpdateInstaller({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  @override
  bool get canInstall => true;

  @override
  Future<UpdateInstallOutcome> install(
    AppRelease release, {
    ValueChanged<double>? onProgress,
  }) async {
    final url = release.downloadUrl;
    if (url == null) return UpdateInstallOutcome.failed;
    try {
      final path = '${(await getTemporaryDirectory()).path}/opentrpg-update.apk';
      await downloadUpdate(_dio, url, path, release.sizeBytes, onProgress);
      final result = await OpenFilex.open(path, type: 'application/vnd.android.package-archive');
      return result.type == ResultType.done
          ? UpdateInstallOutcome.installerOpened
          : UpdateInstallOutcome.failed;
    } catch (_) {
      return UpdateInstallOutcome.failed;
    }
  }

  @override
  Future<void> restart() async {}
}

final updateInstallerProvider = Provider<UpdateInstaller>((ref) {
  if (kIsWeb) return const NoUpdateInstaller();
  if (defaultTargetPlatform == TargetPlatform.android) return ApkUpdateInstaller();
  final appImage = Platform.environment['APPIMAGE'];
  if (defaultTargetPlatform == TargetPlatform.linux && appImage != null && appImage.isNotEmpty) {
    return AppImageUpdateInstaller(appImage);
  }
  return const NoUpdateInstaller();
});
