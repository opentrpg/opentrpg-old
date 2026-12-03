import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/systems/game_system_ui.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/row_icon.dart';
import '../../../../core/theme/styled_card.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../characters/data/characters_controller.dart';
import '../../data/todo_state.dart';
import 'todo_items.dart';

class TodoTray extends ConsumerWidget {
  const TodoTray({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(campaignTodoItemsProvider(campaignId)).items;
    if (items.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final folded = ref.watch(todoFoldedProvider);
    final theme = Theme.of(context);
    return ReservedGold(
      reason: GoldReason.pending,
      child: StyledCard(
        key: const Key('todo-tray'),
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        stripe: context.tokens.oldGold,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('todo-header'),
              dense: true,
              title: Text(l.todoTitle, style: theme.textTheme.titleMedium),
              trailing: TextButton(
                key: const Key('todo-fold'),
                onPressed: () => ref.read(todoFoldedProvider.notifier).toggle(),
                child: Text(folded ? l.todoUnfold(items.length) : l.todoFold),
              ),
            ),
            if (!folded)
              for (final item in items) _TodoRow(campaignId: campaignId, item: item),
          ],
        ),
      ),
    );
  }
}

class _TodoRow extends ConsumerWidget {
  const _TodoRow({required this.campaignId, required this.item});

  final String campaignId;
  final PendingItem item;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    ref.read(todoSeenProvider(campaignId).notifier).markSeen(item.key);
    final route = item.route;
    if (route != null) {
      await context.push<void>(route);
      if (context.mounted) ref.invalidate(characterControllerProvider(item.characterId));
    } else {
      await item.open?.call(context, ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final detail = item.hasProgress ? l.todoStep(item.step!, item.steps!) : item.detail;
    final subtitle = [if (item.characterName.isNotEmpty) item.characterName, ?detail].join(' · ');
    return ListTile(
      key: Key('todo-${item.key}'),
      leading: RowIcon(
        item.icon,
        color: item.kind == PendingKinds.message ? tokens.arcane : tokens.oldGold,
      ),
      title: Text(item.title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle, key: Key('todo-detail-${item.key}')),
      trailing: FilledButton.tonal(
        key: Key('todo-open-${item.key}'),
        onPressed: () => _open(context, ref),
        child: Text(l.todoOpen),
      ),
    );
  }
}
