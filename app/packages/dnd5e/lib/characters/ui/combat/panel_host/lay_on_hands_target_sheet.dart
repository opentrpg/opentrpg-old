import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';

class LayOnHandsTargetSheet extends ConsumerStatefulWidget {
  const LayOnHandsTargetSheet({
    super.key,
    required this.campaignId,
    required this.ownId,
    this.pickIds = false,
    this.title,
    this.freeLabel,
    this.confirmLabel,
    this.names = const [],
  });

  final String campaignId;
  final String ownId;
  final bool pickIds;
  final String? title;
  final String? freeLabel;
  final String? confirmLabel;
  final List<String> names;

  @override
  ConsumerState<LayOnHandsTargetSheet> createState() => _LayOnHandsTargetSheetState();
}

class _LayOnHandsTargetSheetState extends ConsumerState<LayOnHandsTargetSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final characters = ref.watch(campaignCharactersControllerProvider(widget.campaignId));
    final others = [
      for (final c in characters.value ?? const <CharacterSummary>[])
        if (c.id != widget.ownId) c,
    ];
    final name = _controller.text.trim();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          key: const Key('loh-other-sheet'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title ?? l.layOnHandsTargetTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (characters.isLoading && others.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (characters.hasError && others.isEmpty)
                Text(l.layOnHandsTargetError)
              else
                for (final c in others)
                  ListTile(
                    key: Key('loh-target-${c.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: const AppIcon(AppIcons.hood),
                    title: Text(c.name),
                    subtitle: c.ownerDisplayName == null ? null : Text(c.ownerDisplayName!),
                    onTap: () => Navigator.of(context).pop(widget.pickIds ? c.id : c.name),
                  ),
              for (final (i, other) in widget.names.indexed)
                ListTile(
                  key: Key('loh-target-name-$i'),
                  contentPadding: EdgeInsets.zero,
                  leading: const AppIcon(AppIcons.druid),
                  title: Text(other),
                  onTap: () => Navigator.of(context).pop(other),
                ),
              if (!widget.pickIds) ...[
                const SizedBox(height: 8),
                TextField(
                  key: const Key('loh-target-free'),
                  controller: _controller,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => name.isEmpty ? null : Navigator.of(context).pop(name),
                  decoration: InputDecoration(
                    labelText: widget.freeLabel ?? l.layOnHandsTargetOther,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('loh-target-free-confirm'),
                  onPressed: name.isEmpty ? null : () => Navigator.of(context).pop(name),
                  child: Text(widget.confirmLabel ?? l.layOnHandsTargetConfirm),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
