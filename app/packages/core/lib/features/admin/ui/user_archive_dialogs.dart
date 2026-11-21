import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../core/theme/tokens.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../domain/user_import_report.dart';

/// What the admin chose to export: every user, or the members of one campaign.
class UserExportChoice {
  const UserExportChoice(this.campaignId);

  /// Null exports every user of the instance.
  final String? campaignId;
}

/// "Exportar usuarios": every user or the members of one of the admin's
/// campaigns. Pops a [UserExportChoice], or null when cancelled.
class ExportUsersDialog extends ConsumerStatefulWidget {
  const ExportUsersDialog({super.key});

  @override
  ConsumerState<ExportUsersDialog> createState() => _ExportUsersDialogState();
}

class _ExportUsersDialogState extends ConsumerState<ExportUsersDialog> {
  String? _campaignId;

  @override
  Widget build(BuildContext context) {
    final campaigns = ref.watch(campaignsControllerProvider).value ?? const [];
    return AlertDialog(
      title: const Text('Exportar usuarios'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'El archivo lleva correo, nombre, rol y estado de cada usuario. Nunca lleva '
              'contraseñas: en el otro servidor cada uno recibe el correo de alta.',
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('export-users-campaign'),
              initialValue: _campaignId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Usuarios'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos los usuarios')),
                for (final campaign in campaigns)
                  DropdownMenuItem(
                    value: campaign.id,
                    child: Text('Miembros de ${campaign.name}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _campaignId = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(
          key: const Key('export-users-submit'),
          onPressed: () => Navigator.of(context).pop(UserExportChoice(_campaignId)),
          child: const Text('Exportar'),
        ),
      ],
    );
  }
}

/// Preview of a users import (the dry run): who is created, who is skipped
/// and which entries are rejected, each with its reason, and whether the setup
/// emails are sent. Pops the chosen `sendEmails`, or null when cancelled.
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
    final count = report.create.length;
    return AlertDialog(
      title: const Text('Importar usuarios'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            _Section(
              key: const Key('import-users-create'),
              title: 'Se crearán (${report.create.length})',
              color: tokens.moss,
              empty: 'Ningún usuario nuevo.',
              lines: [
                for (final user in report.create)
                  (user.displayName, user.isActive ? user.email : '${user.email} · inactivo'),
              ],
            ),
            _Section(
              key: const Key('import-users-skip'),
              title: 'Se omiten (${report.skip.length})',
              color: tokens.boneMuted,
              empty: 'Ninguno.',
              lines: [for (final issue in report.skip) (issue.label, issue.reason)],
            ),
            _Section(
              key: const Key('import-users-invalid'),
              title: 'No válidos (${report.invalid.length})',
              color: tokens.blood,
              empty: 'Ninguno.',
              lines: [for (final issue in report.invalid) (issue.label, issue.reason)],
            ),
            CheckboxListTile(
              key: const Key('import-users-send-emails'),
              contentPadding: EdgeInsets.zero,
              value: _sendEmails,
              onChanged: count == 0 ? null : (value) => setState(() => _sendEmails = value ?? true),
              title: const Text('Enviar los correos de alta'),
              subtitle: const Text('Si no, reenvíalos más tarde desde la lista.'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(
          key: const Key('import-users-confirm'),
          onPressed: count == 0 ? null : () => Navigator.of(context).pop(_sendEmails),
          child: Text(count == 1 ? 'Importar 1 usuario' : 'Importar $count usuarios'),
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
