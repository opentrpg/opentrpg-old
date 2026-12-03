import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../../characters/domain/character_format.dart' show conditionTitle;
import '../../../characters/models.dart' show classesLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';

class DmSheetHeader extends StatelessWidget {
  const DmSheetHeader({super.key, required this.member, required this.onChangeOwner});

  final PartyMember member;
  final VoidCallback onChangeOwner;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final theme = Theme.of(context);
    final l = context.l5e;
    final classes = m.classes.isEmpty ? l.partyMemberNoClass : classesLabel(m.classes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(m.name, style: theme.textTheme.headlineSmall),
        Text(l.partyMemberClassLevel(classes, m.level), style: theme.textTheme.bodyMedium),
        Row(
          children: [
            Expanded(
              child: Text(
                m.ownerUserId == null
                    ? l.dmSheetNpc
                    : l.dmSheetPlayer(m.ownerDisplayName ?? l.dmSheetUnknownPlayer),
                key: const Key('dm-sheet-owner'),
                style: theme.textTheme.bodySmall,
              ),
            ),
            OfflineAware(
              builder: (context, canWrite) => TextButton.icon(
                key: const Key('character-owner'),
                onPressed: canWrite ? onChangeOwner : null,
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: Text(l.dmSheetChangePlayer),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DmSheetConditions extends StatelessWidget {
  const DmSheetConditions({
    super.key,
    required this.member,
    required this.names,
    required this.onAdd,
    required this.onRemove,
  });

  final PartyMember member;
  final Map<String, String> names;
  final VoidCallback onAdd;
  final void Function(String index, String title) onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.dmSheetConditions, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        OfflineAware(
          builder: (context, canWrite) => Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final c in member.conditions)
                InputChip(
                  key: Key('dm-condition-${c.index}'),
                  avatar: AppIcon(AppIcons.chains, size: 16, color: tokens.boneMuted),
                  label: Text(conditionTitle(l, c.index, names[c.index], c.note)),
                  deleteButtonTooltipMessage: l.dmSheetRemove,
                  onDeleted: canWrite
                      ? () => onRemove(c.index, conditionTitle(l, c.index, names[c.index], c.note))
                      : null,
                ),
              if (member.conditions.isEmpty) Text(l.dmSheetNoConditions),
              ActionChip(
                key: const Key('dm-condition-add'),
                avatar: const Icon(Icons.add, size: 18),
                label: Text(l.dmSheetAdd),
                onPressed: canWrite ? onAdd : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DmSheetOpenFullButton extends StatelessWidget {
  const DmSheetOpenFullButton({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        key: const Key('dm-open-sheet'),
        onPressed: () {
          final host = DesktopShellScope.maybeOf(context);
          final router = GoRouter.of(context);
          Navigator.of(context).pop();
          final location = AppRoutes.character(characterId);
          if (host != null) {
            host.open(location, newTab: true);
          } else {
            unawaited(router.push(location));
          }
        },
        icon: const AppIcon(AppIcons.scroll, size: 20),
        label: Text(context.l5e.dmSheetOpenFull),
      ),
    );
  }
}
