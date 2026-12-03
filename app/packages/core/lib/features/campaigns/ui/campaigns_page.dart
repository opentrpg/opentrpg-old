import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../sessions/data/sessions_controllers.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_models.dart';
import 'campaign_archive_ui.dart';
import 'campaign_card.dart';
import 'campaign_form_dialog.dart';
import 'feedback.dart';
import 'invitation_card.dart';

class CampaignsPage extends ConsumerWidget {
  const CampaignsPage({super.key});

  Future<void> _createCampaign(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final data = await showDialog<CampaignFormData>(
      context: context,
      builder: (_) =>
          CampaignFormDialog(title: l10n.campaignsNew, submitLabel: l10n.campaignsCreate),
    );
    if (data == null || !context.mounted) return;
    String? createdId;
    final created = await runAction(
      context,
      () async {
        final campaign = await ref
            .read(campaignsControllerProvider.notifier)
            .create(name: data.name, description: data.description, systemId: data.systemId);
        createdId = campaign.id;
      },
      success: l10n.campaignsCreated,
      errors: {400: l10n.campaignInvalidData},
    );
    if (created && createdId != null && context.mounted) {
      await GoRouter.maybeOf(context)?.push(AppRoutes.campaignContentSetup(createdId!));
    }
  }

  Future<void> _reload(WidgetRef ref) {
    ref.invalidate(mySessionsControllerProvider);
    return Future.wait([
      ref.read(campaignsControllerProvider.notifier).reload(),
      ref.read(myInvitationsControllerProvider.notifier).reload(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final campaigns = ref.watch(campaignsControllerProvider);
    final empty =
        (campaigns.value?.isEmpty ?? false) &&
        (ref.watch(myInvitationsControllerProvider).value?.isEmpty ?? true);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: empty
          ? null
          : OfflineAwareFab(
              fabKey: const Key('campaigns-new'),
              onPressed: () => _createCampaign(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.campaignsNew),
            ),
      body: campaigns.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCampaignError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(campaignsControllerProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.campaignsRetry),
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          final invitations =
              ref.watch(myInvitationsControllerProvider).value ?? const <MyInvitation>[];
          if (items.isEmpty && invitations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => _reload(ref),
              child: ListView(
                children: [
                  EmptyState(
                    key: const Key('campaigns-empty'),
                    icon: AppIcons.castle,
                    title: l10n.campaignsEmptyTitle,
                    message: l10n.campaignsEmptyMessage(ref.watchGm(context)),
                    actions: [
                      OfflineAware(
                        builder: (context, canWrite) => FilledButton.icon(
                          key: const Key('campaigns-new'),
                          onPressed: canWrite ? () => _createCampaign(context, ref) : null,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.campaignsNew),
                        ),
                      ),
                      OfflineAware(
                        builder: (context, canWrite) => OutlinedButton.icon(
                          key: const Key('campaigns-empty-import'),
                          onPressed: canWrite ? () => importCampaignArchive(context, ref) : null,
                          icon: const Icon(Icons.file_upload_outlined),
                          label: Text(l10n.campaignsImport),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _reload(ref),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              children: [
                for (final invitation in invitations) InvitationCard(invitation: invitation),
                if (items.isNotEmpty)
                  SectionHeader(
                    l10n.campaignsYours,
                    padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
                  ),
                for (final campaign in items) CampaignCard(campaign: campaign),
              ],
            ),
          );
        },
      ),
    );
  }
}
