import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart' show TableCharacter;
import '../../../l10n/core_l10n.dart';

Future<Set<String>?> pickCharacters(
  BuildContext context, {
  required String title,
  required List<TableCharacter> characters,
  required String confirmLabel,
  Set<String>? initial,
  bool single = false,
}) => showDialog<Set<String>>(
  context: context,
  builder: (_) => _CharacterPicker(
    title: title,
    characters: characters,
    confirmLabel: confirmLabel,
    initial: initial ?? (single ? const {} : {for (final c in characters) c.id}),
    single: single,
  ),
);

class _CharacterPicker extends StatefulWidget {
  const _CharacterPicker({
    required this.title,
    required this.characters,
    required this.confirmLabel,
    required this.initial,
    required this.single,
  });

  final String title;
  final List<TableCharacter> characters;
  final String confirmLabel;
  final Set<String> initial;
  final bool single;

  @override
  State<_CharacterPicker> createState() => _CharacterPickerState();
}

class _CharacterPickerState extends State<_CharacterPicker> {
  late final Set<String> _chosen = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: widget.characters.isEmpty
            ? Text(strings.sessionPickerEmpty)
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final c in widget.characters)
                    widget.single
                        ? ListTile(
                            key: Key('pick-character-${c.id}'),
                            leading: Icon(
                              _chosen.contains(c.id)
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                            ),
                            title: Text(c.name),
                            subtitle: c.detail.isEmpty ? null : Text(c.detail),
                            onTap: () => setState(
                              () => _chosen
                                ..clear()
                                ..add(c.id),
                            ),
                          )
                        : CheckboxListTile(
                            key: Key('pick-character-${c.id}'),
                            value: _chosen.contains(c.id),
                            title: Text(c.name),
                            subtitle: c.detail.isEmpty ? null : Text(c.detail),
                            onChanged: (checked) => setState(
                              () => checked == true ? _chosen.add(c.id) : _chosen.remove(c.id),
                            ),
                          ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.sessionCancel),
        ),
        FilledButton(
          key: const Key('pick-characters-confirm'),
          onPressed: _chosen.isEmpty ? null : () => Navigator.of(context).pop({..._chosen}),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
