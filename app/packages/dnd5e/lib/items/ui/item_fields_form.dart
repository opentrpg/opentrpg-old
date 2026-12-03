import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

import '../../catalog/data/models.dart' show ItemDetail;
import '../domain/item_form_data.dart';
import 'item_form_basics.dart';
import 'item_form_model.dart';
import 'item_form_sections.dart';
import 'item_modifiers_section.dart';

export 'item_modifiers_section.dart' show maxItemModifiers;

class ItemFieldsForm extends StatefulWidget {
  const ItemFieldsForm({super.key, this.template, this.templateMode = false});

  final ItemSummary? template;

  ItemFormData get initial => _formDataOf(template);

  final bool templateMode;

  @override
  State<ItemFieldsForm> createState() => ItemFieldsFormState();
}

ItemFormData _formDataOf(ItemSummary? template) => switch (template) {
  null => const ItemFormData(),
  final ItemDetail detail => ItemFormData.fromDetail(detail),
  final summary => ItemFormData.fromDetail(ItemDetail.fromJson(summary.raw)),
};

class ItemFieldsFormState extends State<ItemFieldsForm> implements ItemFormReader {
  final _formKey = GlobalKey<FormState>();

  late final ItemFormModel _model = ItemFormModel(widget.initial);

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  bool validate() => _formKey.currentState?.validate() ?? false;

  ItemFormData read() => _model.read(templateMode: widget.templateMode);

  @override
  Map<String, dynamic> readTemplate() => read().toInput().toJson();

  @override
  ItemOverrides readOverrides({ItemSummary? template}) =>
      read().toOverrides(base: template == null ? null : _formDataOf(template));

  void _update(VoidCallback change) => setState(change);

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...itemFormBasicsFields(
            context,
            _model,
            templateMode: widget.templateMode,
            update: _update,
          ),
          ...itemFormCombatFields(context, _model),
          ...itemFormArmorFields(context, _model, update: _update),
          const SizedBox(height: 8),
          ItemModifiersSection(model: _model, onChanged: () => setState(() {})),
          const SizedBox(height: 16),
          ...itemFormTextFields(context, _model),
        ],
      ),
    );
  }
}
