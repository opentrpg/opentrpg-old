import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/auth_controller.dart';
import '../../../../core/auth/auth_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../content_packs/ui/campaign_content_packs_section.dart';
import '../../../sessions/domain/sessions_format.dart';
import '../../domain/campaign_models.dart';
import '../campaign_archive_ui.dart';
import 'campaign_settings_actions.dart';

class CampaignSettingsSection extends ConsumerWidget {
  const CampaignSettingsSection({super.key, required this.campaign});

  final CampaignDetail campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final isAdmin = auth is AuthSignedIn && auth.user.isAdmin;
    final role = campaign.myRole;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(campaign.name, style: AppTypography.name(theme.textTheme.headlineSmall)),
        const SizedBox(height: 4),
        Text(
          l10n.campaignSettingsMeta(
            campaign.ownerDisplayName,
            role.labelIn(l10n, ref.watchGm(context, campaign.id)),
          ),
          key: const Key('campaign-meta'),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: campaign.description.trim().isEmpty
                  ? Text(
                      l10n.campaignSettingsNoDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                    )
                  : SelectableText(
                      campaign.description,
                      key: const Key('campaign-description-text'),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            key: const Key('campaign-calendar-info'),
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.campaignSettingsTimeZone(timeZoneLabel(campaign.timeZoneId))),
            subtitle: Text(
              campaign.reminderOffsetsMinutes.isEmpty
                  ? l10n.campaignSettingsNoReminders
                  : l10n.campaignSettingsReminders(
                      campaign.reminderOffsetsMinutes.map(formatOffsetBefore).join(', '),
                    ),
            ),
            trailing: role.isAtLeastDm
                ? IconButton(
                    key: const Key('campaign-calendar-settings'),
                    tooltip: l10n.campaignSettingsCalendarTooltip,
                    onPressed: () => editCampaignCalendar(context, ref, campaign),
                    icon: const Icon(Icons.tune),
                  )
                : null,
          ),
        ),
        if (role.isAtLeastDm) ...[
          const SizedBox(height: 16),
          CampaignContentPacksSection(campaignId: campaign.id, editable: true),
        ],
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('campaign-documents'),
            onPressed: () => context.push(AppRoutes.campaignDocuments(campaign.id)),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l10n.campaignSettingsDocuments),
          ),
        ),
        const SizedBox(height: 8),
        if (role.isAtLeastDm)
          Align(
            alignment: Alignment.centerLeft,
            child: OfflineAware(
              builder: (context, canWrite) => OutlinedButton.icon(
                key: const Key('campaign-edit'),
                onPressed: !canWrite ? null : () => editCampaign(context, ref, campaign),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.campaignSettingsEdit),
              ),
            ),
          ),
        if (role.isOwner || isAdmin) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OfflineAware(
              builder: (context, canWrite) => FilledButton.tonalIcon(
                key: const Key('campaign-export'),
                style: tonalButtonStyle(context),
                onPressed: !canWrite ? null : () => exportCampaignArchive(context, ref, campaign),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(l10n.campaignSettingsExport),
              ),
            ),
          ),
        ],
        if (role.isOwner) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('campaign-transfer'),
              onPressed: () => transferCampaign(context, ref, campaign, myUserId),
              icon: const Icon(Icons.swap_horiz),
              label: Text(l10n.campaignSettingsTransfer),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('campaign-delete'),
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
              onPressed: () => deleteCampaign(context, ref, campaign),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.campaignSettingsDelete),
            ),
          ),
        ] else ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('campaign-leave'),
              onPressed: () => leaveCampaign(context, ref, campaign),
              icon: const Icon(Icons.logout),
              label: Text(l10n.campaignSettingsLeave),
            ),
          ),
        ],
      ],
    );
  }
}
