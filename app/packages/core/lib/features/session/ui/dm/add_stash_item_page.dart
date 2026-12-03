import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/core_l10n.dart';
import '../../../items/data/models.dart';
import '../../../items/ui/item_composer.dart';
import '../../../items/ui/item_search_list.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';
import '../../../../core/theme/icon_label.dart';
import '../../../../core/theme/icons.dart';

class AddStashItemPage extends ConsumerStatefulWidget {
  const AddStashItemPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<AddStashItemPage> createState() => _AddStashItemPageState();
}

class _AddStashItemPageState extends ConsumerState<AddStashItemPage> {
  ItemSummary? _selected;
  final _quantity = TextEditingController(text: '1');
  bool _busy = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<bool> _add({
    String? templateId,
    required int quantity,
    ItemOverrides overrides = const ItemOverrides(),
  }) async {
    final strings = context.l10n;
    final done = await runTableAction(
      context,
      () => ref
          .read(stashControllerProvider(widget.campaignId).notifier)
          .addItem(templateId: templateId, overrides: overrides, quantity: quantity),
      success: strings.sessionStashLootAdded,
    );
    if (done && mounted) Navigator.of(context).pop(true);
    return done;
  }

  Future<void> _quickAdd() async {
    final item = _selected;
    final quantity = int.tryParse(_quantity.text.trim());
    if (item == null || quantity == null || quantity < 1) return;
    setState(() => _busy = true);
    try {
      await _add(templateId: item.id, quantity: quantity);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final quantity = int.tryParse(_quantity.text.trim());
    final canAdd = _selected != null && quantity != null && quantity >= 1 && !_busy;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.sessionStashAddTitle),
          bottom: TabBar(
            tabs: [
              IconTab(
                key: const Key('stash-add-catalog'),
                icon: AppIcons.book,
                text: strings.sessionStashCatalog,
              ),
              IconTab(
                key: const Key('stash-add-custom'),
                icon: AppIcons.quill,
                text: strings.sessionStashCustom,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Expanded(
                  child: ItemSearchList(
                    campaignId: widget.campaignId,
                    selectedId: _selected?.id,
                    onSelected: (item) => setState(() => _selected = item),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: TextField(
                            key: const Key('stash-add-quantity'),
                            controller: _quantity,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: strings.sessionStashQuantity,
                              isDense: true,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('stash-add-submit'),
                            onPressed: canAdd ? _quickAdd : null,
                            icon: const Icon(Icons.add),
                            label: Text(
                              _selected == null
                                  ? strings.sessionStashPickItem
                                  : strings.sessionStashAddItem(_selected!.name),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ItemComposer(
              campaignId: widget.campaignId,
              mode: ComposerMode.inventory,
              submitLabel: strings.sessionStashAddToLoot,
              onSubmit: (item) => _add(
                templateId: item.templateId,
                quantity: item.quantity,
                overrides: item.overrides,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
