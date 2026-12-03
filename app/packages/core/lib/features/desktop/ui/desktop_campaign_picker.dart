import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/domain/campaign_models.dart';

class DesktopCampaignPicker extends ConsumerWidget {
  const DesktopCampaignPicker({
    super.key,
    required this.campaign,
    required this.folded,
    required this.onPick,
    required this.onAll,
  });

  final CampaignDetail? campaign;
  final bool folded;
  final ValueChanged<String> onPick;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final campaigns = ref.watch(campaignsControllerProvider).value ?? const [];
    final l10n = context.l10n;
    final name = campaign?.name ?? l10n.desktopPickerChoose;
    return MenuAnchor(
      menuChildren: [
        for (final c in campaigns)
          MenuItemButton(
            key: Key('desktop-campaign-${c.id}'),
            onPressed: () => onPick(c.id),
            leadingIcon: Icon(c.id == campaign?.id ? Icons.check : null, size: 18),
            child: Text(c.name),
          ),
        if (campaigns.isNotEmpty) const Divider(height: 1),
        MenuItemButton(
          key: const Key('desktop-campaign-all'),
          onPressed: onAll,
          leadingIcon: const AppIcon(AppIcons.castle, size: 18),
          child: Text(l10n.desktopPickerAll),
        ),
      ],
      builder: (context, controller, _) {
        void toggle() => controller.isOpen ? controller.close() : controller.open();
        final initial = Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.stoneRaised,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: tokens.rune),
          ),
          child: Text(
            campaign == null ? '?' : campaign!.name.characters.first.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(color: tokens.emberText),
          ),
        );
        return Tooltip(
          message: folded ? name : l10n.desktopPickerChange,
          waitDuration: const Duration(milliseconds: 500),
          child: InkWell(
            key: const Key('desktop-campaign-picker'),
            borderRadius: BorderRadius.circular(8),
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: folded
                  ? initial
                  : Row(
                      children: [
                        initial,
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            key: const Key('desktop-campaign-name'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: campaign == null ? tokens.boneMuted : tokens.bone,
                              height: 1.2,
                            ),
                          ),
                        ),
                        Icon(Icons.unfold_more, size: 18, color: tokens.boneMuted),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
