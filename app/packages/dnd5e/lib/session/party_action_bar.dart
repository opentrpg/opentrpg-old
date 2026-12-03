import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../l10n/dnd5e_l10n.dart';

class PartyActionBar extends StatelessWidget {
  const PartyActionBar({
    super.key,
    this.onEncounter,
    required this.selectedCount,
    required this.onShortRest,
    required this.onLongRest,
    required this.onNewDay,
    required this.onGrantLevel,
    required this.onMessage,
    required this.onClearSelection,
  });

  final int selectedCount;
  final VoidCallback onShortRest;
  final VoidCallback onLongRest;
  final VoidCallback onNewDay;
  final VoidCallback onGrantLevel;
  final VoidCallback onMessage;
  final VoidCallback onClearSelection;
  final VoidCallback? onEncounter;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final suffix = selectedCount == 0 ? '' : ' ($selectedCount)';
    Widget writing(Key key, VoidCallback onPressed, AppIcons icon, String label) => OfflineAware(
      builder: (context, canWrite) => PartyActionButton(
        key: key,
        onPressed: canWrite ? onPressed : null,
        icon: icon,
        label: label,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PartyActionGrid(
          key: const Key('dm-action-grid'),
          children: [
            writing(
              const Key('dm-short-rest'),
              onShortRest,
              AppIcons.campfire,
              '${l.partyActionShortRest}$suffix',
            ),
            writing(
              const Key('dm-long-rest'),
              onLongRest,
              AppIcons.moon,
              '${l.partyActionLongRest}$suffix',
            ),
            writing(
              const Key('dm-new-day'),
              onNewDay,
              AppIcons.sun,
              '${l.partyActionNewDay}$suffix',
            ),
            writing(
              const Key('party-grant-level'),
              onGrantLevel,
              AppIcons.levelUp,
              '${l.partyActionGrantLevel}$suffix',
            ),
            writing(const Key('dm-message'), onMessage, AppIcons.envelope, l.partyActionMessage),
            if (onEncounter != null)
              PartyActionButton(
                key: const Key('dm-encounter'),
                onPressed: onEncounter,
                icon: AppIcons.sword,
                label: l.partyActionCombat,
              ),
            PartyActionButton(
              key: const Key('dm-dice'),
              onPressed: () => showDiceSheet(context),
              icon: AppIcons.dice,
              label: l.partyActionDice,
            ),
          ],
        ),
        if (selectedCount > 0)
          TextButton.icon(
            key: const Key('dm-clear-selection'),
            onPressed: onClearSelection,
            icon: const Icon(Icons.deselect),
            label: Text(l.partyClearSelection(selectedCount)),
          ),
      ],
    );
  }
}

class PartyActionGrid extends StatelessWidget {
  const PartyActionGrid({super.key, required this.children});

  final List<Widget> children;

  static const _spacing = 8.0;
  static const _height = 48.0;
  static const _wideBreakpoint = 600.0;
  static const _minWidth = 140.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = children.length;
        final oneRow = (constraints.maxWidth - _spacing * (n - 1)) / n >= _minWidth;
        final columns = oneRow
            ? n
            : constraints.maxWidth >= _wideBreakpoint
            ? 3
            : 2;
        final width = (constraints.maxWidth - _spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final child in children) SizedBox(width: width, height: _height, child: child),
          ],
        );
      },
    );
  }
}

class PartyActionButton extends StatelessWidget {
  const PartyActionButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final AppIcons icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      style: tonalButtonStyle(context)
          .merge(FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12))),
      icon: AppIcon(icon, size: 20),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}
