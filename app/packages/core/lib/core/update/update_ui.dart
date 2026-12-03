import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_l10n.dart';
import '../ui/app_message.dart';
import 'app_release.dart';
import 'update_installer.dart';
import 'update_controller.dart';

Future<void> _download(BuildContext context, WidgetRef ref, AppRelease release) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final failed = context.l10n.updateOpenFailed;
  final url = Uri.parse(release.downloadUrl ?? release.pageUrl);
  final opened = await ref.read(urlOpenerProvider)(url).catchError((_) => false);
  if (!opened && messenger != null) {
    showAppMessageWith(messenger, failed);
  }
}

String _versionLine(CoreLocalizations l, AppRelease release) {
  final size = formatReleaseSize(release.sizeBytes);
  return size.isEmpty
      ? l.updateVersion(release.version)
      : l.updateVersionSize(release.version, size);
}

class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({super.key, required this.release, this.autoInstall = false});

  final AppRelease release;
  final bool autoInstall;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  double? _progress;
  bool _ready = false;
  bool _failed = false;

  AppRelease get _release => widget.release;

  bool get _canInstall =>
      _release.downloadUrl != null && ref.read(updateInstallerProvider).canInstall;

  @override
  void initState() {
    super.initState();
    if (widget.autoInstall) WidgetsBinding.instance.addPostFrameCallback((_) => _install());
  }

  Future<void> _install() async {
    if (!mounted || _progress != null || !_canInstall) return;
    setState(() {
      _progress = 0;
      _failed = false;
    });
    final outcome = await ref
        .read(updateInstallerProvider)
        .install(_release, onProgress: (p) => mounted ? setState(() => _progress = p) : null);
    if (!mounted) return;
    switch (outcome) {
      case UpdateInstallOutcome.readyToRestart:
        setState(() {
          _progress = null;
          _ready = true;
        });
      case UpdateInstallOutcome.installerOpened:
        Navigator.of(context).pop();
      case UpdateInstallOutcome.failed:
        setState(() {
          _progress = null;
          _failed = true;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final notes = _release.notes.trim();
    final downloading = _progress != null;
    return AlertDialog(
      key: const Key('update-dialog'),
      title: Text(_ready ? l.updateTitleInstalled : l.updateTitleAvailable),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _versionLine(l, _release),
              key: const Key('update-version'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (_ready) ...[
              const SizedBox(height: 12),
              Text(l.updateReady, key: const Key('update-ready')),
            ] else if (downloading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(key: const Key('update-progress'), value: _progress),
              const SizedBox(height: 6),
              Text(l.updateDownloading(((_progress ?? 0) * 100).round())),
            ] else if (_failed) ...[
              const SizedBox(height: 12),
              Text(
                l.updateFailed,
                key: const Key('update-failed'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (notes.isNotEmpty && !_ready) ...[
              const SizedBox(height: 12),
              Text(notes, key: const Key('update-notes')),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('update-later'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(downloading ? l.updateKeepInBackground : l.updateLater),
        ),
        if (_ready)
          FilledButton.icon(
            key: const Key('update-restart'),
            onPressed: () => ref.read(updateInstallerProvider).restart(),
            icon: const Icon(Icons.restart_alt),
            label: Text(l.updateRestartNow),
          )
        else if (_canInstall && !_failed)
          FilledButton.icon(
            key: const Key('update-install'),
            onPressed: downloading ? null : _install,
            icon: const Icon(Icons.download),
            label: Text(l.updateInstall),
          )
        else
          FilledButton.icon(
            key: const Key('update-download'),
            onPressed: () async {
              await _download(context, ref, _release);
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.download),
            label: Text(_release.downloadUrl == null ? l.updateViewOnGithub : l.updateDownload),
          ),
      ],
    );
  }
}

Future<void> showUpdateDialog(
  BuildContext context,
  AppRelease release, {
  bool autoInstall = false,
}) => showDialog<void>(
  context: context,
  builder: (_) => UpdateDialog(release: release, autoInstall: autoInstall),
);

Future<void> checkForUpdatesFromMenu(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  void say(String text) => showAppMessageWith(messenger, text);

  final outcome = await ref.read(updateControllerProvider.notifier).check(force: true);
  if (!context.mounted) return;
  final release = ref.read(updateControllerProvider);
  switch (outcome) {
    case UpdateCheckOutcome.available when release != null:
      await showUpdateDialog(context, release);
    case UpdateCheckOutcome.available || UpdateCheckOutcome.upToDate:
      say(l.updateUpToDate);
    case UpdateCheckOutcome.skipped:
      say(l.updateCannotCheck);
    case UpdateCheckOutcome.failed:
      say(l.updateCheckFailed);
  }
}
