import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/files/external_file_opener.dart';
import '../../../core/files/image_upload.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/library_controllers.dart';
import '../data/library_storage.dart';
import '../data/models.dart';
import 'library_form_dialog.dart';

mixin LibraryPageActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Future<void> upload() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    final path = picked?.path;
    if (picked == null || path == null || !mounted) return;
    final data = await showDialog<LibraryFormData>(
      context: context,
      builder: (_) => LibraryFormDialog(
        initialTitle: picked.name.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), ''),
      ),
    );
    if (data == null || !mounted) return;
    final stored = await uploadWithProgress(
      context,
      ref,
      filePath: path,
      fileName: picked.name,
      kind: FileKind.libraryDocument,
      contentType: 'application/pdf',
    );
    if (stored == null || !mounted) return;
    await runAction(
      context,
      () => ref
          .read(libraryControllerProvider.notifier)
          .create(
            title: data.title,
            description: data.description,
            category: data.category,
            fileId: stored.id,
          ),
      success: context.l10n.libraryAdded,
      describe: describeContentError,
    );
  }

  Future<void> deleteDocument(LibraryDocument document) async {
    final strings = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: strings.libraryDeleteTitle,
      message: strings.libraryDeleteMessage(document.title),
      confirmLabel: strings.libraryDelete,
    );
    if (!confirmed || !mounted) return;
    await runAction(
      context,
      () => ref.read(libraryControllerProvider.notifier).delete(document.id),
      success: strings.libraryDeleted,
      describe: describeContentError,
      errors: {400: strings.libraryErrorSystemDocument},
    );
  }

  Future<void> downloadDocument(LibraryDocument document) => runAction(
    context,
    () => ref.read(libraryDownloadsProvider.notifier).download(document),
    success: context.l10n.libraryDownloaded(document.title),
    describe: describeContentError,
  );

  Future<void> openDocument(LibraryDocument document) async {
    final strings = context.l10n;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final viewer = AppRoutes.libraryDocument(document.id);
    final status = ref.read(libraryDownloadsProvider)[document.id]?.status;
    if (status == DownloadStatus.downloading) return;
    if (status != DownloadStatus.available) {
      try {
        await ref.read(libraryDownloadsProvider.notifier).download(document);
      } catch (error) {
        showAppMessageWith(messenger, describeContentError(error));
        return;
      }
      if (ref.read(libraryDownloadsProvider)[document.id]?.status != DownloadStatus.available) {
        return;
      }
    }
    final file = await ref.read(libraryStorageProvider).fileFor(document.id);
    final result = await ref
        .read(externalFileOpenerProvider)
        .open(file.path, mimeType: 'application/pdf');
    if (result == ExternalOpenResult.opened) return;
    showAppMessageWith(
      messenger,
      result == ExternalOpenResult.noApp ? strings.libraryOpenNoApp : strings.libraryOpenFailed,
      action: SnackBarAction(label: strings.libraryViewInApp, onPressed: () => router.push(viewer)),
      key: const Key('library-open-failed'),
    );
  }

  Future<void> removeDownload(LibraryDocument document) => runAction(
    context,
    () => ref.read(libraryDownloadsProvider.notifier).remove(document.id),
    success: context.l10n.libraryDownloadRemoved,
    describe: describeContentError,
  );

  Future<void> toggleRecommended(String campaignId, LibraryDocument document, bool recommended) =>
      runAction(
        context,
        () => ref
            .read(campaignLibraryControllerProvider(campaignId).notifier)
            .setRecommended(document.id, recommended),
        success: recommended ? context.l10n.libraryRecommended : context.l10n.libraryUnrecommended,
        describe: describeContentError,
      );
}
