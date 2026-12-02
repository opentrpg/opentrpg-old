import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/app_message.dart';
import 'app_release.dart';
import 'update_installer.dart';
import 'update_controller.dart';

/// Opens the file of [release] (or its page when it has none) in the browser.
Future<void> _download(BuildContext context, WidgetRef ref, AppRelease release) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final url = Uri.parse(release.downloadUrl ?? release.pageUrl);
  final opened = await ref.read(urlOpenerProvider)(url).catchError((_) => false);
  if (!opened && messenger != null) showAppMessageWith(messenger, 'No se pudo abrir la descarga.');
}

String _versionLine(AppRelease release) {
  final size = formatReleaseSize(release.sizeBytes);
  return 'Versión ${release.version}${size.isEmpty ? '' : ' · $size'}';
}

/// Offers a newer version: its notes and "Instalar" where the app installs it
/// by itself ([updateInstallerProvider]), "Descargar" (the browser) elsewhere.
/// With [autoInstall] the download starts as soon as it opens. Once the
/// AppImage is replaced it offers to restart.
class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({super.key, required this.release, this.autoInstall = false});

  final AppRelease release;
  final bool autoInstall;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  /// 0..1 while downloading, null otherwise.
  double? _progress;
  bool _ready = false;
  bool _failed = false;

  AppRelease get _release => widget.release;

  bool get _canInstall => _release.downloadUrl != null && ref.read(updateInstallerProvider).canInstall;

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
    final notes = _release.notes.trim();
    final downloading = _progress != null;
    return AlertDialog(
      key: const Key('update-dialog'),
      title: Text(_ready ? 'Actualización instalada' : 'Nueva versión disponible'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _versionLine(_release),
              key: const Key('update-version'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (_ready) ...[
              const SizedBox(height: 12),
              const Text(
                'La versión nueva ya reemplazó a esta. Reiniciá para usarla.',
                key: Key('update-ready'),
              ),
            ] else if (downloading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(key: const Key('update-progress'), value: _progress),
              const SizedBox(height: 6),
              Text('Descargando… ${((_progress ?? 0) * 100).round()} %'),
            ] else if (_failed) ...[
              const SizedBox(height: 12),
              Text(
                'No se pudo instalar. Probá de nuevo o descargala desde GitHub.',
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
          child: Text(downloading ? 'Seguir en segundo plano' : 'Más tarde'),
        ),
        if (_ready)
          FilledButton.icon(
            key: const Key('update-restart'),
            onPressed: () => ref.read(updateInstallerProvider).restart(),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reiniciar ahora'),
          )
        else if (_canInstall && !_failed)
          FilledButton.icon(
            key: const Key('update-install'),
            onPressed: downloading ? null : _install,
            icon: const Icon(Icons.download),
            label: const Text('Instalar'),
          )
        else
          FilledButton.icon(
            key: const Key('update-download'),
            onPressed: () async {
              await _download(context, ref, _release);
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.download),
            label: Text(_release.downloadUrl == null ? 'Ver en GitHub' : 'Descargar'),
          ),
      ],
    );
  }
}

Future<void> showUpdateDialog(BuildContext context, AppRelease release, {bool autoInstall = false}) =>
    showDialog<void>(
      context: context,
      builder: (_) => UpdateDialog(release: release, autoInstall: autoInstall),
    );

/// Forced check from "Buscar actualizaciones", with feedback.
Future<void> checkForUpdatesFromMenu(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => showAppMessageWith(messenger, text);

  final outcome = await ref.read(updateControllerProvider.notifier).check(force: true);
  if (!context.mounted) return;
  final release = ref.read(updateControllerProvider);
  switch (outcome) {
    case UpdateCheckOutcome.available when release != null:
      await showUpdateDialog(context, release);
    case UpdateCheckOutcome.available || UpdateCheckOutcome.upToDate:
      say('Tienes la última versión.');
    case UpdateCheckOutcome.skipped:
      say('No se puede comprobar la versión instalada.');
    case UpdateCheckOutcome.failed:
      say('No se pudo consultar GitHub.');
  }
}
