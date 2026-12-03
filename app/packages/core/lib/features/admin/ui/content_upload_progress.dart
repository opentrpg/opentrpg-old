import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

typedef UploadOutcome<T> = ({T? value, Object? failure});

Future<UploadOutcome<T>> runContentUpload<T>(
  BuildContext context,
  Future<T> Function(void Function(int sent, int total) onProgress) task,
) async {
  final progress = ValueNotifier<double?>(null);
  final navigator = Navigator.of(context, rootNavigator: true);
  var dialogOpen = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        key: const Key('content-import-progress'),
        title: Text(context.l10n.adminContentImporting),
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (_, value, _) => LinearProgressIndicator(value: value),
        ),
      ),
    ),
  ).whenComplete(() => dialogOpen = false);

  try {
    final value = await task((sent, total) => progress.value = total > 0 ? sent / total : null);
    return (value: value, failure: null);
  } catch (error) {
    return (value: null, failure: error);
  } finally {
    if (dialogOpen) navigator.pop();
    progress.dispose();
  }
}
