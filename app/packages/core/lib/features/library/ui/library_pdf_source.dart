import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/token_storage.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/server/server_config_controller.dart';
import '../data/library_controllers.dart';
import '../data/library_storage.dart';

class LibraryPdfSource {
  LibraryPdfSource.local(String this.path) : uri = null, headers = null;

  LibraryPdfSource.remote(Uri this.uri, Map<String, String> this.headers) : path = null;

  final String? path;
  final Uri? uri;
  final Map<String, String>? headers;
}

Future<LibraryPdfSource> resolveLibraryPdfSource(WidgetRef ref, String documentId) async {
  final storage = ref.read(libraryStorageProvider);
  if (await storage.exists(documentId)) {
    return LibraryPdfSource.local((await storage.fileFor(documentId)).path);
  }
  final document = (await ref.read(libraryControllerProvider.future)).documents
      .where((d) => d.id == documentId)
      .firstOrNull;
  if (document == null) throw StateError('Document not found');
  final token = await ref.read(tokenStorageProvider).readAccessToken();
  final baseUrl = ref.read(serverConfigProvider).baseUrl;
  return LibraryPdfSource.remote(Uri.parse(resolveFileUrl(baseUrl, document.url)), {
    if (token != null) 'Authorization': 'Bearer $token',
  });
}
