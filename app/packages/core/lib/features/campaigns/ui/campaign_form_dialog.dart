import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../../systems/data/systems_repository.dart';
import '../../systems/domain/game_system.dart';

typedef CampaignFormData = ({String name, String description, String systemId});

class CampaignFormDialog extends ConsumerStatefulWidget {
  const CampaignFormDialog({
    super.key,
    required this.title,
    required this.submitLabel,
    this.initialName = '',
    this.initialDescription = '',
    this.fixedSystemId,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final String initialDescription;

  final String? fixedSystemId;

  @override
  ConsumerState<CampaignFormDialog> createState() => _CampaignFormDialogState();
}

class _CampaignFormDialogState extends ConsumerState<CampaignFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.initialName);
  late final _descriptionController = TextEditingController(text: widget.initialDescription);

  String? _pickedSystemId;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<GameSystem> _systems() {
    final loaded = ref.watch(systemsProvider).value;
    return (loaded == null || loaded.isEmpty) ? ref.watch(hostGameSystemsProvider) : loaded;
  }

  String _systemId(List<GameSystem> systems) {
    final fixed = widget.fixedSystemId;
    if (fixed != null) return fixed;
    final picked = _pickedSystemId;
    if (picked != null && systems.any((s) => s.id == picked)) return picked;
    if (systems.isEmpty) return '';
    return systems.firstWhere((s) => s.isDefault, orElse: () => systems.first).id;
  }

  void _submit(String systemId) {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop<CampaignFormData>((
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      systemId: systemId,
    ));
  }

  Widget _systemField(List<GameSystem> systems, String systemId) {
    if (widget.fixedSystemId != null || systems.length < 2) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          context.l10n.campaignFormSystem(gameSystemName(systems, systemId)),
          key: const Key('campaign-system'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return DropdownButtonFormField<String>(
      style: controlTextStyle(context),
      key: const Key('campaign-system-select'),
      initialValue: systemId,
      isExpanded: true,
      decoration: InputDecoration(labelText: context.l10n.campaignFormSystemLabel),
      items: [
        for (final system in systems)
          DropdownMenuItem(
            value: system.id,
            child: Text(system.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => setState(() => _pickedSystemId = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final systems = _systems();
    final systemId = _systemId(systems);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('campaign-name'),
                controller: _nameController,
                maxLength: 100,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.campaignFormName),
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? l10n.campaignFormNameRequired : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('campaign-description'),
                controller: _descriptionController,
                maxLength: 2000,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.campaignFormDescription,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              _systemField(systems, systemId),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.campaignFormCancel),
        ),
        FilledButton(
          key: const Key('campaign-form-submit'),
          onPressed: () => _submit(systemId),
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}
