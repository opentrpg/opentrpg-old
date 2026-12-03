import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class ShopFormData {
  const ShopFormData({required this.name, this.description, required this.buybackPercent});

  final String name;
  final String? description;
  final int buybackPercent;
}

class ShopFormDialog extends StatefulWidget {
  const ShopFormDialog({super.key, required this.title, this.initial});

  final String title;
  final ShopSummary? initial;

  @override
  State<ShopFormDialog> createState() => _ShopFormDialogState();
}

class _ShopFormDialogState extends State<ShopFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.initial?.name ?? '');
  late final TextEditingController _description = TextEditingController(
    text: widget.initial?.description ?? '',
  );
  late final TextEditingController _buyback = TextEditingController(
    text: '${widget.initial?.buybackPercent ?? 50}',
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _buyback.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _description.text.trim();
    Navigator.of(context).pop(
      ShopFormData(
        name: _name.text.trim(),
        description: description.isEmpty ? null : description,
        buybackPercent: int.parse(_buyback.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('shop-name'),
                controller: _name,
                autofocus: true,
                validator: (v) => (v ?? '').trim().isEmpty ? l.shopFormNameRequired : null,
                decoration: InputDecoration(
                  labelText: l.shopFormName,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shop-description'),
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l.shopFormDescription,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('shop-buyback'),
                controller: _buyback,
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null || n < 0 || n > 100 ? l.shopFormBuybackRange : null;
                },
                decoration: InputDecoration(
                  labelText: l.shopFormBuyback,
                  helperText: l.shopFormBuybackHelper,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.itemsCancel)),
        FilledButton(
          key: const Key('shop-form-submit'),
          onPressed: _submit,
          child: Text(l.itemsSave),
        ),
      ],
    );
  }
}
