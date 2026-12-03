import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/ui/app_message.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../sessions/ui/calendar_settings_dialog.dart';
import '../../../sessions/ui/session_widgets.dart';
import '../../data/campaigns_controller.dart';
import '../../domain/campaign_models.dart';
import '../campaign_form_dialog.dart';
import '../confirm_dialog.dart';
import '../feedback.dart';
import '../transfer_ownership_dialog.dart';

CampaignDetailController _controllerOf(WidgetRef ref, String id) =>
    ref.read(campaignDetailControllerProvider(id).notifier);

Future<void> editCampaign(BuildContext context, WidgetRef ref, CampaignDetail campaign) async {
  final l10n = context.l10n;
  final data = await showDialog<CampaignFormData>(
    context: context,
    builder: (_) => CampaignFormDialog(
      title: l10n.campaignSettingsEditTitle,
      submitLabel: l10n.campaignSettingsSave,
      initialName: campaign.name,
      initialDescription: campaign.description,
      fixedSystemId: campaign.systemId,
    ),
  );
  if (data == null || !context.mounted) return;
  await runAction(
    context,
    () => _controllerOf(ref, campaign.id).edit(name: data.name, description: data.description),
    success: l10n.campaignSettingsUpdated,
    errors: {400: l10n.campaignInvalidData},
  );
}

Future<void> editCampaignCalendar(
  BuildContext context,
  WidgetRef ref,
  CampaignDetail campaign,
) async {
  final l10n = context.l10n;
  final data = await showDialog<CalendarSettings>(
    context: context,
    builder: (_) => CalendarSettingsDialog(
      initialTimeZoneId: campaign.timeZoneId,
      initialOffsets: campaign.reminderOffsetsMinutes,
    ),
  );
  if (data == null || !context.mounted) return;
  await runAction(
    context,
    () => _controllerOf(ref, campaign.id).updateSettings(
      timeZoneId: data.timeZoneId,
      reminderOffsetsMinutes: data.reminderOffsetsMinutes,
    ),
    success: l10n.campaignSettingsCalendarSaved,
    errors: {400: l10n.campaignSettingsCalendarInvalid},
    describe: describeSessionError,
  );
}

Future<void> transferCampaign(
  BuildContext context,
  WidgetRef ref,
  CampaignDetail campaign,
  String myUserId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final data = await showDialog<TransferData>(
    context: context,
    builder: (_) => TransferOwnershipDialog(
      candidates: campaign.members.where((m) => m.userId != myUserId).toList(),
      gm: ref.readGm(context, campaign.id),
      onSubmit: (data) =>
          _controllerOf(ref, campaign.id).transferOwnership(data.to.userId, data.previousOwnerRole),
    ),
  );
  if (data == null) return;
  showAppMessageWith(messenger, l10n.campaignSettingsOwnershipTransferred(data.to.displayName));
}

Future<void> leaveCampaign(BuildContext context, WidgetRef ref, CampaignDetail campaign) async {
  final l10n = context.l10n;
  final confirmed = await confirmAction(
    context,
    title: l10n.campaignSettingsLeaveTitle,
    message: l10n.campaignSettingsLeaveMessage(campaign.name),
    confirmLabel: l10n.campaignSettingsLeaveConfirm,
  );
  if (!confirmed || !context.mounted) return;
  final done = await runAction(
    context,
    () => _controllerOf(ref, campaign.id).leave(),
    success: l10n.campaignSettingsLeft,
    errors: {400: l10n.campaignSettingsOwnerMustTransfer},
  );
  if (done && context.mounted) context.go(AppRoutes.home);
}

Future<void> deleteCampaign(BuildContext context, WidgetRef ref, CampaignDetail campaign) async {
  final l10n = context.l10n;
  final confirmed = await confirmAction(
    context,
    title: l10n.campaignSettingsDeleteTitle,
    message: l10n.campaignSettingsDeleteMessage(campaign.name),
    confirmLabel: l10n.campaignSettingsDeleteConfirm,
  );
  if (!confirmed || !context.mounted) return;
  final done = await runAction(
    context,
    () => _controllerOf(ref, campaign.id).delete(),
    success: l10n.campaignSettingsDeleted,
  );
  if (done && context.mounted) context.go(AppRoutes.home);
}
