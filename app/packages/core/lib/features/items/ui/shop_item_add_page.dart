import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/core_l10n.dart';
import '../data/items_controllers.dart';
import '../data/models.dart';
import 'item_composer.dart';
import 'item_feedback.dart';

class ShopItemAddPage extends ConsumerWidget {
  const ShopItemAddPage({super.key, required this.campaignId, required this.shopId});

  final String campaignId;
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.shopAddTitle)),
      body: ItemComposer(
        campaignId: campaignId,
        mode: ComposerMode.shop,
        submitLabel: context.l10n.shopAddTitle,
        onSubmit: (item) async {
          final done = await runItemAction(
            context,
            () => ref
                .read(shopControllerProvider(shopId).notifier)
                .addItem(
                  ShopItemInput(
                    templateId: item.templateId,
                    overrides: item.overrides,
                    priceCp: item.priceCp,
                    stock: item.stock,
                  ),
                ),
            success: context.l10n.shopItemAdded,
          );
          if (done && context.mounted) Navigator.of(context).pop();
          return done;
        },
      ),
    );
  }
}
