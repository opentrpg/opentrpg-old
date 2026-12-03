import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/campaign_models.dart';

enum CampaignMenuAction { changeRequests, transactions, settings, documents }

class CampaignMenuItem extends PopupMenuItem<CampaignMenuAction> {
  const CampaignMenuItem({
    super.key,
    required CampaignMenuAction super.value,
    required this.icon,
    required this.label,
  }) : super(child: null);

  final AppIcons icon;
  final String label;

  @override
  PopupMenuItemState<CampaignMenuAction, CampaignMenuItem> createState() => CampaignMenuItemState();
}

class CampaignMenuItemState extends PopupMenuItemState<CampaignMenuAction, CampaignMenuItem> {
  @override
  Widget? buildChild() => Row(
    children: [
      AppIcon(widget.icon, size: 22),
      const SizedBox(width: 12),
      Flexible(child: Text(widget.label)),
    ],
  );
}

List<PopupMenuEntry<CampaignMenuAction>> campaignMenuItems(
  CoreLocalizations l10n,
  CampaignRole? role,
) => [
  if (role != null && !role.isAtLeastDm)
    CampaignMenuItem(
      key: const Key('campaign-menu-change-requests'),
      value: CampaignMenuAction.changeRequests,
      icon: AppIcons.quill,
      label: l10n.campaignShellMenuChangeRequests,
    ),
  if (role != null)
    CampaignMenuItem(
      key: const Key('campaign-menu-transactions'),
      value: CampaignMenuAction.transactions,
      icon: AppIcons.coins,
      label: l10n.campaignShellMenuTransactions,
    ),
  CampaignMenuItem(
    key: const Key('campaign-menu-settings'),
    value: CampaignMenuAction.settings,
    icon: AppIcons.gear,
    label: l10n.campaignShellMenuSettings,
  ),
  CampaignMenuItem(
    key: const Key('campaign-menu-documents'),
    value: CampaignMenuAction.documents,
    icon: AppIcons.book,
    label: l10n.campaignShellMenuDocuments,
  ),
];
