import 'package:material_ui/material_ui.dart';

import '../../../core/content/content_visibility.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../../lore/data/models.dart';
import '../data/models.dart';
import 'pin_color_picker.dart';

class PinFormDialog extends StatefulWidget {
  const PinFormDialog({
    super.key,
    required this.title,
    this.initial,
    this.loreEntries = const [],
    this.maps = const [],
    required this.gm,
  });

  final String title;
  final PinDraft? initial;

  final List<LoreSummary> loreEntries;

  final List<MapSummary> maps;

  final String gm;

  @override
  State<PinFormDialog> createState() => _PinFormDialogState();
}

class _PinFormDialogState extends State<PinFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.initial?.title);
  late final TextEditingController _note = TextEditingController(text: widget.initial?.note);
  late PinIcon _icon = widget.initial?.icon ?? PinIcon.place;
  late String? _color = widget.initial?.color;
  late String? _loreEntryId = widget.initial?.loreEntryId;
  late String? _linkedMapId = widget.initial?.linkedMapId;
  late ContentVisibility _visibility = widget.initial?.visibility ?? ContentVisibility.players;

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PinDraft(
        title: _title.text.trim(),
        note: _note.text.trim(),
        icon: _icon,
        color: _color,
        loreEntryId: _loreEntryId,
        linkedMapId: _linkedMapId,
        visibility: _visibility,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lore = [...widget.loreEntries]
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    final loreValue = lore.any((e) => e.id == _loreEntryId) ? _loreEntryId : null;
    final mapValue = widget.maps.any((m) => m.id == _linkedMapId) ? _linkedMapId : null;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const Key('pin-field-title'),
                  controller: _title,
                  autofocus: true,
                  maxLength: 100,
                  decoration: InputDecoration(labelText: l10n.mapsPinFormTitleLabel),
                  validator: (v) => (v ?? '').trim().isEmpty ? l10n.mapsPinFormTitleRequired : null,
                ),
                TextFormField(
                  key: const Key('pin-field-note'),
                  controller: _note,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 10000,
                  decoration: InputDecoration(
                    labelText: l10n.mapsPinFormNoteLabel,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 8),
                Text(l10n.mapsPinFormIcon, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final icon in PinIcon.values)
                      ChoiceChip(
                        key: Key('pin-icon-${icon.apiValue}'),
                        avatar: Icon(icon.icon, size: 18),
                        label: Text(icon.labelIn(l10n)),
                        selected: _icon == icon,
                        onSelected: (_) => setState(() => _icon = icon),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.mapsPinFormColor, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                PinColorPicker(selected: _color, onSelected: (hex) => setState(() => _color = hex)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  style: controlTextStyle(context),
                  key: const Key('pin-field-lore'),
                  initialValue: loreValue,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.mapsPinFormLoreLabel),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(l10n.mapsPinFormNoLore)),
                    for (final e in lore)
                      DropdownMenuItem<String?>(
                        value: e.id,
                        child: Text(e.title, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _loreEntryId = v),
                ),
                if (widget.maps.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    style: controlTextStyle(context),
                    key: const Key('pin-field-linked-map'),
                    initialValue: mapValue,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.mapsPinFormLinkedMapLabel),
                    items: [
                      DropdownMenuItem<String?>(value: null, child: Text(l10n.mapsPinFormNoMap)),
                      for (final m in widget.maps)
                        DropdownMenuItem<String?>(
                          value: m.id,
                          child: Text(m.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _linkedMapId = v),
                  ),
                DropdownButtonFormField<ContentVisibility>(
                  style: controlTextStyle(context),
                  key: const Key('pin-field-visibility'),
                  initialValue: _visibility,
                  decoration: InputDecoration(labelText: l10n.mapsPinFormVisibility),
                  items: [
                    for (final v in ContentVisibility.values)
                      DropdownMenuItem(value: v, child: Text(v.text(l10n, widget.gm))),
                  ],
                  onChanged: (v) => setState(() => _visibility = v ?? _visibility),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.mapsPinFormCancel),
        ),
        FilledButton(
          key: const Key('pin-form-submit'),
          onPressed: _submit,
          child: Text(l10n.mapsPinFormSave),
        ),
      ],
    );
  }
}
