import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' hide Page;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'wizard_widgets.dart';

class EquipmentCategoryPickerPage extends ConsumerWidget {
  const EquipmentCategoryPickerPage({
    super.key,
    required this.args,
    required this.pickKey,
    required this.pick,
  });

  final WizardArgs args;
  final String pickKey;
  final StartingCategoryPick pick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final picked = state.categoryPicks[pickKey] ?? const <EquipmentCategoryItem>[];
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final category = ref.watch(
      equipmentCategoryProvider((index: pick.category, campaignId: args.campaignId)),
    );
    return Scaffold(
      key: const Key('equipment-category-picker'),
      appBar: AppBar(
        title: Text(pick.name),
        actions: [
          TextButton(
            key: const Key('equipment-category-done'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.wizardEquipmentDone),
          ),
        ],
      ),
      body: category.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => WizardLoadError(
          error: error,
          onRetry: () => ref.invalidate(
            equipmentCategoryProvider((index: pick.category, campaignId: args.campaignId)),
          ),
        ),
        data: (data) {
          final items = state.offeredCategoryItems(pick, data.items);
          if (items.isEmpty && pick.proficientOnly) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l.wizardEquipmentNoKit,
                  key: const Key('equipment-category-none-proficient'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l.wizardEquipmentCategoryCounter(pick.choose, picked.length),
                  key: const Key('equipment-category-counter'),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final item in items)
                      ListTile(
                        key: Key('equipment-category-item-${item.index}'),
                        title: Text(item.name),
                        onTap: () => controller.toggleCategoryItem(pickKey, pick.choose, item),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DetailInfoButton(
                              key: Key('detail-item-${item.templateId}'),
                              onPressed: () => openItemDetail(context, item.templateId),
                            ),
                            Checkbox(
                              value: picked.any((e) => e.templateId == item.templateId),
                              onChanged: (_) =>
                                  controller.toggleCategoryItem(pickKey, pick.choose, item),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
