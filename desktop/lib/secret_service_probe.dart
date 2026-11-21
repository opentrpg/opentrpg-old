import 'dart:io';

/// Whether the session bus offers a Secret Service (`org.freedesktop.secrets`),
/// running or activatable. Without one, the secure storage plugin aborts the
/// whole process on Linux, so the desktop host checks first and keeps the
/// session in memory instead (it never writes tokens to a plain file).
///
/// Uses `gdbus` (GLib, present wherever the GTK runner runs) and treats any
/// failure as "no Secret Service". Other platforms always have a keystore.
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
    } catch (_) {
      // No gdbus, no bus or a timeout: try the next method, then give up.
    }
  }
  return false;
}

/// Argument that runs this executable as a keyring probe: no window, one
/// write, read and delete in the secure storage, then exit 0.
const keyringProbeArgument = '--probe-keyring';

/// Whether the secure storage works here. A Secret Service can exist and still
/// be unusable (a locked keyring with no prompter), and then libsecret aborts
/// the process from native code, which Dart cannot catch. So the store is
/// tried in a child process of this same executable ([keyringProbeArgument]);
/// if the child dies, the session is kept in memory. A locked keyring on a
/// real desktop shows its unlock prompt from the child, hence the long wait.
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
