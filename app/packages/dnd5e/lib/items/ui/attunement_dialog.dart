import 'package:material_ui/material_ui.dart';

import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/features/campaigns/ui/feedback.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_item.dart';

const attunementLimitCode = 'attunement-limit';
bool isAttunementLimit(Object error) => problemCode(error) == attunementLimitCode;
Future<CharacterItem?> showAttunementReplaceDialog(
  BuildContext context, {
  required List<CharacterItem> attuned,
  required String newItemName,
}) => showDialog<CharacterItem>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    key: const Key('attunement-dialog'),
    title: Text(dialogContext.l5e.attunementTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dialogContext.l5e.attunementBody(maxAttunedItems, newItemName)),
          const SizedBox(height: 8),
          for (final item in attuned)
            ListTile(
              key: Key('attunement-drop-${item.id}'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link_off),
              title: Text(item.effective.name),
              onTap: () => Navigator.of(dialogContext).pop(item),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        key: const Key('attunement-cancel'),
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: Text(dialogContext.l5e.attunementCancel),
      ),
    ],
  ),
);
Future<bool> attuneWithReplacement(
  BuildContext context, {
  required CharacterItem item,
  required List<CharacterItem> attunedItems,
  required Future<void> Function(InventoryPatch patch) write,
  String? success,
}) async {
  final l = context.l5e;
  final messenger = ScaffoldMessenger.of(context);
  void show(String message) => showAppMessageWith(messenger, message);
  try {
    await write(const InventoryPatch(system: {'attuned': true}));
    show(success ?? l.attunementAttuned);
    return true;
  } catch (error) {
    if (!isAttunementLimit(error)) {
      show(describeItemError(error));
      return false;
    }
  }
  if (!context.mounted) return false;
  final dropped = await showAttunementReplaceDialog(
    context,
    attuned: [
      for (final a in attunedItems)
        if (a.id != item.id && a.system['attuned'] == true) a,
    ],
    newItemName: item.effective.name,
  );
  if (dropped == null || !context.mounted) return false;
  return runAction(
    context,
    () => write(InventoryPatch(system: {'attuned': true, 'replaceAttunedItemId': dropped.id})),
    success: l.attunementReplaced(item.effective.name, dropped.effective.name),
    describe: describeItemError,
  );
}
