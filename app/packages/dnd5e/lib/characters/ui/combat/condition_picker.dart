import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show Condition;
import '../../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton;
import '../../../catalog/ui/condition_sheet.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';
import '../../../ui/rule_icon_widgets.dart';

Future<Condition?> showConditionPicker(
  BuildContext context, {
  required Set<String> taken,
  String? campaignId,
}) {
  return showModalBottomSheet<Condition>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, controller) =>
          ConditionPicker(taken: taken, campaignId: campaignId, scrollController: controller),
    ),
  );
}

class ConditionPicker extends ConsumerWidget {
  const ConditionPicker({super.key, required this.taken, this.campaignId, this.scrollController});

  final Set<String> taken;

  final String? campaignId;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditions = ref.watch(conditionsProvider(campaignId));
    final theme = Theme.of(context);
    final l = context.l5e;
    final Widget body = conditions.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.conditionPickerLoadFailed),
          TextButton(
            onPressed: () => ref.invalidate(conditionsProvider(campaignId)),
            child: Text(l.conditionPickerRetry),
          ),
        ],
      ),
      data: (list) {
        final seen = <String>{};
        final available = [
          for (final cond in list)
            if (!taken.contains(cond.index) && seen.add(cond.index))
              (condition: cond, title: conditionTitle(l, cond.index, cond.displayName)),
        ]..sort((a, b) => foldText(a.title).compareTo(foldText(b.title)));
        if (available.isEmpty) {
          return Padding(padding: const EdgeInsets.all(16), child: Text(l.conditionPickerNone));
        }
        return ListView.builder(
          key: const Key('condition-picker-list'),
          controller: scrollController,
          itemCount: available.length,
          itemBuilder: (context, i) {
            final (:condition, :title) = available[i];
            return ListTile(
              key: Key('pick-condition-${condition.index}'),
              leading: conditionRowIcon(condition.index),
              title: Text(title),
              trailing: DetailInfoButton(
                key: Key('condition-info-${condition.index}'),
                tooltip: l.conditionPickerDescription,
                onPressed: () => showConditionSheet(
                  context,
                  Condition(
                    index: condition.index,
                    name: title,
                    description: condition.description,
                    source: condition.source,
                  ),
                ),
              ),
              onTap: () => Navigator.of(context).pop(condition),
            );
          },
        );
      },
    );
    return SafeArea(
      top: false,
      child: Column(
        key: const Key('condition-picker'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              children: [
                Expanded(child: Text(l.conditionPickerTitle, style: theme.textTheme.titleLarge)),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.conditionPickerCancel),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
