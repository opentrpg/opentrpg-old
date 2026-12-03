import 'package:material_ui/material_ui.dart';

import '../../../core/content/content_visibility.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';

class MapFormData {
  const MapFormData({required this.name, required this.visibility, this.startCovered = false});

  final String name;
  final ContentVisibility visibility;
  final bool startCovered;
}

class MapFormDialog extends StatefulWidget {
  const MapFormDialog({
    super.key,
    required this.title,
    this.initialName = '',
    this.initialVisibility = ContentVisibility.players,
    required this.gm,
    this.offerStartCovered = false,
  });

  final String title;
  final String initialName;
  final ContentVisibility initialVisibility;
  final String gm;
  final bool offerStartCovered;

  @override
  State<MapFormDialog> createState() => _MapFormDialogState();
}

class _MapFormDialogState extends State<MapFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.initialName);
  late ContentVisibility _visibility = widget.initialVisibility;
  bool _startCovered = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      MapFormData(
        name: _name.text.trim(),
        visibility: _visibility,
        startCovered: widget.offerStartCovered && _startCovered,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('map-field-name'),
              controller: _name,
              autofocus: true,
              maxLength: 100,
              decoration: InputDecoration(labelText: l10n.mapsFormNameLabel),
              validator: (v) => (v ?? '').trim().isEmpty ? l10n.mapsFormNameRequired : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            DropdownButtonFormField<ContentVisibility>(
              style: controlTextStyle(context),
              key: const Key('map-field-visibility'),
              initialValue: _visibility,
              decoration: InputDecoration(labelText: l10n.mapsFormVisibility),
              items: [
                for (final v in ContentVisibility.values)
                  DropdownMenuItem(value: v, child: Text(v.text(l10n, widget.gm))),
              ],
              onChanged: (v) => setState(() => _visibility = v ?? _visibility),
            ),
            if (widget.offerStartCovered)
              SwitchListTile(
                key: const Key('map-field-start-covered'),
                contentPadding: EdgeInsets.zero,
                value: _startCovered,
                title: Text(l10n.mapsFormStartCovered),
                subtitle: Text(l10n.mapsFormStartCoveredHint),
                onChanged: (v) => setState(() => _startCovered = v),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.mapsFormCancel)),
        FilledButton(
          key: const Key('map-form-submit'),
          onPressed: _submit,
          child: Text(l10n.mapsFormSave),
        ),
      ],
    );
  }
}
