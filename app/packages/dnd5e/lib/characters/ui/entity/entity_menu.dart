import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'entity_commands.dart';

enum _EntityAction { lost, replace }

class EntityMenu extends ConsumerWidget {
  const EntityMenu({super.key, required this.entity});

  final CharacterEntity entity;

  Future<void> _act(BuildContext context, WidgetRef ref, _EntityAction action) async {
    final l = context.l5e;
    final e = entity;
    switch (action) {
      case _EntityAction.lost:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.entityLostTitle(e.name)),
                if (OriginalNameSuffix.differs(e.name, e.originalName))
                  OriginalNameSuffix(e.originalName!, separator: false),
              ],
            ),
            content: Text(l.entityLostBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l.entityCancel),
              ),
              FilledButton(
                key: const Key('entity-lost-confirm'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l.entityMenuLost),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        await runEntity(
          context,
          ref,
          (r) => r.lost(e.ownerCharacterId, e.id),
          success: l.entityMarkedLost(e.name),
        );
      case _EntityAction.replace:
        await runEntity(
          context,
          ref,
          (r) => r.replace(e.ownerCharacterId, e.id),
          success: l.entityReplaced(e.name),
          inventoryOf: e.ownerCharacterId,
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final e = entity;
    final lost = e.status == EntityStatus.lost;
    if (lost && e.replacement == null) return const SizedBox.shrink();
    return PopupMenuButton<_EntityAction>(
      key: Key('entity-menu-${e.id}'),
      tooltip: l.entityMenuTooltip,
      enabled: ref.watch(canWriteProvider),
      onSelected: (action) => _act(context, ref, action),
      itemBuilder: (_) => [
        if (!lost) PopupMenuItem(value: _EntityAction.lost, child: Text(l.entityMenuLost)),
        if (lost && e.replacement != null)
          PopupMenuItem(
            value: _EntityAction.replace,
            child: Text(l.entityMenuReplace(e.replacement!.totalText)),
          ),
      ],
    );
  }
}
