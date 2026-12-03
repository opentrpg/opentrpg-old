import 'package:material_ui/material_ui.dart';

import '../../../core/content/content_visibility.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class LoreEditorFields extends StatelessWidget {
  const LoreEditorFields({
    super.key,
    required this.formKey,
    required this.title,
    required this.content,
    required this.category,
    required this.onCategory,
    required this.visibility,
    required this.onVisibility,
    required this.parents,
    required this.parentValue,
    required this.onParent,
    required this.attachments,
    required this.gm,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController title;
  final TextEditingController content;
  final LoreCategory category;
  final ValueChanged<LoreCategory> onCategory;
  final ContentVisibility visibility;
  final ValueChanged<ContentVisibility> onVisibility;
  final List<LoreSummary> parents;
  final String? parentValue;
  final ValueChanged<String?> onParent;
  final Widget attachments;
  final String gm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            key: const Key('lore-field-title'),
            controller: title,
            maxLength: 200,
            decoration: InputDecoration(labelText: l10n.loreEditorTitleLabel),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.loreEditorTitleRequired : null,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<LoreCategory>(
            style: controlTextStyle(context),
            key: const Key('lore-field-category'),
            initialValue: category,
            decoration: InputDecoration(labelText: l10n.loreEditorCategory),
            items: [
              for (final c in LoreCategory.values)
                DropdownMenuItem(value: c, child: Text(c.labelIn(l10n))),
            ],
            onChanged: (value) => onCategory(value ?? category),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ContentVisibility>(
            style: controlTextStyle(context),
            key: const Key('lore-field-visibility'),
            initialValue: visibility,
            decoration: InputDecoration(labelText: l10n.loreEditorVisibility),
            items: [
              for (final v in ContentVisibility.values)
                DropdownMenuItem(value: v, child: Text(v.text(l10n, gm))),
            ],
            onChanged: (value) => onVisibility(value ?? visibility),
          ),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: ValueKey(parents.length),
            child: DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('lore-field-parent'),
              initialValue: parentValue,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.loreEditorParent),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.loreEditorNoParent)),
                for (final p in parents)
                  DropdownMenuItem<String?>(
                    value: p.id,
                    child: Text(p.title, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: onParent,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('lore-field-content'),
            controller: content,
            minLines: 8,
            maxLines: null,
            maxLength: 100000,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: l10n.loreEditorContent,
              helperText: l10n.loreEditorContentHelp,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          attachments,
        ],
      ),
    );
  }
}
