import 'dart:io';

Future<bool> hasSecretService({
  Future<ProcessResult> Function(String, List<String>) run = Process.run,
  bool? isLinux,
  Map<String, String>? environment,
}) async {
  if (!(isLinux ?? Platform.isLinux)) return true;
  if ((environment ?? Platform.environment)['DBUS_SESSION_BUS_ADDRESS']?.isEmpty ?? true) {
    return false;
  }
  for (final method in ['ListNames', 'ListActivatableNames']) {
    try {
      final result = await run('gdbus', [
        'call',
        '--session',
        '--dest',
        'org.freedesktop.DBus',
        '--object-path',
        '/org/freedesktop/DBus',
        '--method',
        'org.freedesktop.DBus.$method',
      ]).timeout(const Duration(seconds: 2));
      if (result.exitCode == 0 && '${result.stdout}'.contains("'org.freedesktop.secrets'")) {
        return true;
      }
      // ignore: empty_catches
    } catch (_) {}
  }
  return false;
}

const keyringProbeArgument = '--probe-keyring';

Future<bool> hasUsableKeyring({
  Future<bool> Function() secretService = hasSecretService,
  Future<ProcessResult> Function(String, List<String>) run = Process.run,
  String? executable,
  Duration timeout = const Duration(minutes: 2),
}) async {
  if (!Platform.isLinux && executable == null) return true;
  if (!await secretService()) return false;
  try {
    final result = await run(executable ?? Platform.resolvedExecutable, [
      keyringProbeArgument,
    ]).timeout(timeout);
    return result.exitCode == 0;
  } catch (_) {
    return false;
  }
}
