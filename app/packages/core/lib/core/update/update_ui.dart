import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/app_message.dart';
import 'app_release.dart';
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

/// Offers a newer version: its notes and "Descargar".
class UpdateDialog extends ConsumerWidget {
  const UpdateDialog({super.key, required this.release});

  final AppRelease release;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = release.notes.trim();
    return AlertDialog(
      key: const Key('update-dialog'),
      title: const Text('Nueva versión disponible'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _versionLine(release),
              key: const Key('update-version'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (notes.isNotEmpty) ...[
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
          child: const Text('Más tarde'),
        ),
        FilledButton.icon(
          key: const Key('update-download'),
          onPressed: () async {
            await _download(context, ref, release);
            if (context.mounted) Navigator.of(context).pop();
          },
          icon: const Icon(Icons.download),
          label: Text(release.downloadUrl == null ? 'Ver en GitHub' : 'Descargar'),
        ),
      ],
    );
  }
}

Future<void> showUpdateDialog(BuildContext context, AppRelease release) => showDialog<void>(
  context: context,
  builder: (_) => UpdateDialog(release: release),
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
