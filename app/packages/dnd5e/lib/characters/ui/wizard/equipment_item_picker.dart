import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/features/items/ui/item_search_list.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';

class EquipmentItemPickerPage extends ConsumerWidget {
  const EquipmentItemPickerPage({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final lines = ref.watch(characterWizardControllerProvider(args).select((s) => s.equipment));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.wizardEquipmentAddItem),
        actions: [
          TextButton(
            key: const Key('wizard-item-done'),
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              Navigator.of(context).pop();
            },
            child: Text(
              lines.isEmpty ? l.wizardEquipmentDone : l.wizardEquipmentDoneCount(lines.length),
            ),
          ),
        ],
      ),
      body: ItemSearchList(
        campaignId: args.campaignId,
        onSelected: (item) {
          ref
              .read(characterWizardControllerProvider(args).notifier)
              .addEquipment(item.id, item.name);
          showAppMessage(context, l.wizardEquipmentAdded(item.name));
        },
      ),
    );
  }
}
