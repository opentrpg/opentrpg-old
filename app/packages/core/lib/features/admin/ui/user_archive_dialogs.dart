import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/user_import_report.dart';

export 'export_users_dialog.dart';

class UserImportPreviewDialog extends StatefulWidget {
  const UserImportPreviewDialog({super.key, required this.report});

  final UserImportReport report;

  @override
  State<UserImportPreviewDialog> createState() => _UserImportPreviewDialogState();
}

class _UserImportPreviewDialogState extends State<UserImportPreviewDialog> {
  bool _sendEmails = true;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final tokens = context.tokens;
    final strings = context.l10n;
    final count = report.create.length;
    return AlertDialog(
      title: Text(context.l10n.adminImportTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            _Section(
              key: const Key('import-users-create'),
              title: strings.adminImportCreateTitle(report.create.length),
              color: tokens.moss,
              empty: strings.adminImportCreateEmpty,
              lines: [
                for (final user in report.create)
                  (
                    user.displayName,
                    user.isActive ? user.email : strings.adminImportInactive(user.email),
                  ),
              ],
            ),
            _Section(
              key: const Key('import-users-skip'),
              title: strings.adminImportSkipTitle(report.skip.length),
              color: tokens.boneMuted,
              empty: strings.adminImportNone,
              lines: [for (final issue in report.skip) (issue.labelIn(strings), issue.reason)],
            ),
            _Section(
              key: const Key('import-users-invalid'),
              title: strings.adminImportInvalidTitle(report.invalid.length),
              color: tokens.blood,
              empty: strings.adminImportNone,
              lines: [for (final issue in report.invalid) (issue.labelIn(strings), issue.reason)],
            ),
            CheckboxListTile(
              key: const Key('import-users-send-emails'),
              contentPadding: EdgeInsets.zero,
              value: _sendEmails,
              onChanged: count == 0 ? null : (value) => setState(() => _sendEmails = value ?? true),
              title: Text(strings.adminImportSendEmails),
              subtitle: Text(strings.adminImportSendEmailsHint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(strings.adminCancel)),
        FilledButton(
          key: const Key('import-users-confirm'),
          onPressed: count == 0 ? null : () => Navigator.of(context).pop(_sendEmails),
          child: Text(strings.adminImportConfirm(count)),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.color,
    required this.empty,
    required this.lines,
  });

  final String title;
  final Color color;
  final String empty;
  final List<(String, String)> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 18, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: 4),
          if (lines.isEmpty)
            Text(empty, style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted))
          else
            for (final (label, detail) in lines)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodyMedium),
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
