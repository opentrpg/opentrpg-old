import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_transfer.dart';
import '../../../core/network/api_error.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../data/admin_users_controller.dart';
import '../data/admin_users_repository.dart';
import 'create_user_dialog.dart';
import 'user_archive_dialogs.dart';

mixin AdminUsersActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  AdminUsersController get usersController => ref.read(adminUsersControllerProvider.notifier);

  void showMessage(String message) {
    showAppMessage(context, message);
  }

  Future<void> run(
    Future<void> Function() action, {
    String? success,
    Map<int, String> errors = const {},
  }) async {
    try {
      await action();
      if (mounted && success != null) showMessage(success);
    } catch (error) {
      if (mounted) showMessage(describeApiError(error, byStatus: errors));
    }
  }

  Future<void> createUser() async {
    final data = await showDialog<NewUserData>(
      context: context,
      builder: (_) => const CreateUserDialog(),
    );
    if (data == null || !mounted) return;
    final strings = context.l10n;
    await run(
      () =>
          usersController.create(email: data.email, displayName: data.displayName, role: data.role),
      success: strings.adminUsersCreated,
      errors: {409: strings.adminUsersErrorDuplicate, 400: strings.adminUsersErrorInvalid},
    );
  }

  Future<void> exportUsers() async {
    final choice = await showDialog<UserExportChoice>(
      context: context,
      builder: (_) => const ExportUsersDialog(),
    );
    if (choice == null || !mounted) return;
    final strings = context.l10n;
    final saver = ref.read(fileSaverProvider);
    await run(() async {
      final bytes = await ref
          .read(adminUsersRepositoryProvider)
          .exportUsers(campaignId: choice.campaignId);
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final saved = await saver(
        fileName: 'opentrpg-users-$stamp.json',
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (saved && mounted) showMessage(strings.adminUsersExported);
    }, errors: {404: strings.adminUsersErrorCampaignGone});
  }

  Future<void> importUsers() async {
    final picked = await ref.read(localFilePickerProvider)(extensions: const ['json']);
    if (picked == null || !mounted) return;
    final strings = context.l10n;
    final repository = ref.read(adminUsersRepositoryProvider);
    final errors = {400: strings.adminUsersErrorBadFile, 413: strings.adminUsersErrorFileTooLarge};
    try {
      final bytes = await ref.read(localFileReaderProvider)(picked.path);
      final preview = await repository.importUsers(bytes, dryRun: true);
      if (!mounted) return;
      final sendEmails = await showDialog<bool>(
        context: context,
        builder: (_) => UserImportPreviewDialog(report: preview),
      );
      if (sendEmails == null) return;
      final result = await repository.importUsers(bytes, dryRun: false, sendEmails: sendEmails);
      await usersController.reload();
      if (!mounted) return;
      final parts = [
        strings.adminUsersImportCreated(result.create.length),
        if (sendEmails) strings.adminUsersImportEmailsSent(result.emailsSent),
        if (result.emailsFailed > 0) strings.adminUsersImportEmailsFailed(result.emailsFailed),
      ];
      showMessage('${parts.join(' · ')}.');
    } catch (error) {
      if (mounted) showMessage(describeApiError(error, byStatus: errors));
    }
  }
}
