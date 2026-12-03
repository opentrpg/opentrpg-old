import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/components.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import 'item_feedback.dart';
import 'composed_item.dart';
import 'composer_extras.dart';
import 'item_search_list.dart';

export 'composed_item.dart';

class ItemComposer extends ConsumerStatefulWidget {
  const ItemComposer({
    super.key,
    required this.campaignId,
    required this.mode,
    required this.submitLabel,
    required this.onSubmit,
  });

  final String campaignId;
  final ComposerMode mode;
  final String submitLabel;

  final Future<bool> Function(ComposedItem item) onSubmit;

  @override
  ConsumerState<ItemComposer> createState() => _ItemComposerState();
}

class _ItemComposerState extends ConsumerState<ItemComposer> {
  final _extrasKey = GlobalKey<FormState>();
  var _formKey = GlobalKey();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _stock = TextEditingController();
  ItemSummary? _template;
  bool _busy = false;

  GameSystemUi get _system => ref.read(campaignSystemUiProvider(widget.campaignId));

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await Navigator.of(context).push<ItemSummary>(
      MaterialPageRoute(builder: (_) => TemplatePickerPage(campaignId: widget.campaignId)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _template = picked;
      _formKey = GlobalKey();
      if (widget.mode == ComposerMode.shop && picked.costCp != null) {
        _price.text = _system.moneyInputText(picked.costCp!);
      }
    });
  }

  void _clear() => setState(() {
    _template = null;
    _formKey = GlobalKey();
  });

  Future<void> _submit() async {
    final extrasValid = _extrasKey.currentState?.validate() ?? false;
    final form = _formKey.currentState;
    if (form is! ItemFormReader || !(form as ItemFormReader).validate() || !extrasValid) return;
    final system = _system;
    final template = _template;
    final base = template == null ? null : ref.read(system.itemTemplate(template.id)).requireValue;
    final stockText = _stock.text.trim();
    final item = ComposedItem(
      templateId: template?.id,
      overrides: (form as ItemFormReader).readOverrides(template: base),
      quantity: int.tryParse(_quantity.text.trim()) ?? 1,
      priceCp: system.parseMoney(_price.text) ?? 0,
      stock: stockText.isEmpty ? null : int.tryParse(stockText),
    );
    setState(() => _busy = true);
    try {
      await widget.onSubmit(item);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final template = _template;
    final theme = Theme.of(context);
    final system = ref.watch(campaignSystemUiProvider(widget.campaignId));
    final templateProvider = template == null ? null : system.itemTemplate(template.id);
    final detail = templateProvider == null ? null : ref.watch(templateProvider);

    Widget form;
    if (templateProvider == null) {
      form = system.itemFormSection(ItemFormScope(formKey: _formKey)) ?? const SizedBox.shrink();
    } else {
      form = detail!.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) =>
            ItemsErrorView(error: error, onRetry: () => ref.invalidate(templateProvider)),
        data: (d) =>
            system.itemFormSection(ItemFormScope(formKey: _formKey, template: d)) ??
            const SizedBox.shrink(),
      );
    }

    final canSubmit = !_busy && (template == null || (detail?.hasValue ?? false));

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        Card(
          child: ListTile(
            key: const Key('composer-template'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(template?.name ?? l.composerFromScratch),
            subtitle: Text(template == null ? l.composerFillHint : l.composerOverridesHint),
            trailing: Wrap(
              spacing: 4,
              children: [
                if (template != null)
                  IconButton(
                    key: const Key('composer-clear'),
                    tooltip: l.composerClearTemplate,
                    onPressed: _clear,
                    icon: const Icon(Icons.close),
                  ),
                FilledButton.tonal(
                  key: const Key('composer-pick'),
                  style: tonalButtonStyle(context),
                  onPressed: _pick,
                  child: Text(l.composerTemplate),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        form,
        const SizedBox(height: 8),
        ComposerExtrasForm(
          formKey: _extrasKey,
          mode: widget.mode,
          system: system,
          quantity: _quantity,
          price: _price,
          stock: _stock,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('composer-submit'),
          onPressed: canSubmit ? _submit : null,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(widget.submitLabel),
        ),
        const SizedBox(height: 8),
        Text(l.composerFooter, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
