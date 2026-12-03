import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';

enum ExternalOpenResult { opened, noApp, failed }

class ExternalFileOpener {
  const ExternalFileOpener();

  Future<ExternalOpenResult> open(String path, {String? mimeType}) async {
    try {
      final result = await OpenFilex.open(path, type: mimeType);
      return switch (result.type) {
        ResultType.done => ExternalOpenResult.opened,
        ResultType.noAppToOpen => ExternalOpenResult.noApp,
        _ => ExternalOpenResult.failed,
      };
    } catch (_) {
      return ExternalOpenResult.failed;
    }
  }
}

final externalFileOpenerProvider = Provider<ExternalFileOpener>(
  (ref) => const ExternalFileOpener(),
);
