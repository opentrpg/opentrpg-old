import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';

class UserExportChoice {
  const UserExportChoice(this.campaignId);

  final String? campaignId;
}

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
      title: Text(context.l10n.adminExportTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.adminExportIntro),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('export-users-campaign'),
              initialValue: _campaignId,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.l10n.adminExportUsersLabel),
              items: [
                DropdownMenuItem(value: null, child: Text(context.l10n.adminExportAll)),
                for (final campaign in campaigns)
                  DropdownMenuItem(
                    value: campaign.id,
                    child: Text(
                      context.l10n.adminExportMembersOf(campaign.name),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _campaignId = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.adminCancel),
        ),
        FilledButton(
          key: const Key('export-users-submit'),
          onPressed: () => Navigator.of(context).pop(UserExportChoice(_campaignId)),
          child: Text(context.l10n.adminExportSubmit),
        ),
      ],
    );
  }
}
