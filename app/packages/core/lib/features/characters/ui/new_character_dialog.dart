import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';

typedef NewCharacterData = ({String name, ({String? userId})? owner});

const _npcValue = '__npc__';

class NewCharacterDialog extends StatefulWidget {
  const NewCharacterDialog({
    super.key,
    required this.members,
    required this.myUserId,
    required this.canChooseOwner,
  });

  final List<Member> members;
  final String myUserId;

  final bool canChooseOwner;

  @override
  State<NewCharacterDialog> createState() => _NewCharacterDialogState();
}

class _NewCharacterDialogState extends State<NewCharacterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _owner = _npcValue;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ({String? userId})? owner;
    if (widget.canChooseOwner) {
      owner = _owner == _npcValue ? (userId: null) : (userId: _owner);
    }
    Navigator.of(context).pop<NewCharacterData>((name: _nameController.text.trim(), owner: owner));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.newCharacterTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('character-name'),
                controller: _nameController,
                maxLength: 100,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.newCharacterName),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? l10n.newCharacterNameRequired : null,
              ),
              if (widget.canChooseOwner) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  style: controlTextStyle(context),
                  key: const Key('character-owner'),
                  initialValue: _owner,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.newCharacterFor),
                  items: [
                    DropdownMenuItem(value: _npcValue, child: Text(l10n.newCharacterNpc)),
                    for (final m in widget.members)
                      if (m.role == CampaignRole.player && m.userId != widget.myUserId)
                        DropdownMenuItem(
                          value: m.userId,
                          child: Text(m.displayName, overflow: TextOverflow.ellipsis),
                        ),
                  ],
                  onChanged: (value) => setState(() => _owner = value ?? _npcValue),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.newCharacterCancel),
        ),
        FilledButton(
          key: const Key('character-create-submit'),
          onPressed: _submit,
          child: Text(l10n.newCharacterCreate),
        ),
      ],
    );
  }
}
