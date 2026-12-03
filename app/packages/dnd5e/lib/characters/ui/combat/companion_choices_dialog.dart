import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../catalog/ui/rich_fact_row.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

typedef CompanionChoices = ({String? ability, String? archetype});

class CompanionChoicesDialog extends StatefulWidget {
  const CompanionChoicesDialog({super.key, required this.feature, this.ability, this.archetype});

  final CompanionFeature feature;
  final String? ability;
  final String? archetype;

  @override
  State<CompanionChoicesDialog> createState() => _CompanionChoicesDialogState();
}

class _CompanionChoicesDialogState extends State<CompanionChoicesDialog> {
  late String? _ability = widget.ability ?? widget.feature.abilityChoice?.from.firstOrNull;
  late String? _archetype = widget.archetype ?? widget.feature.archetypes.firstOrNull?.key;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final f = widget.feature;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l.companionChoicesTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (f.abilityChoice case final choice?) ...[
              Text(l.companionAbilityLabel, style: theme.textTheme.labelLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in choice.from)
                    ChoiceChip(
                      key: Key('companion-ability-$a'),
                      label: Text(abilityLabel(l, a)),
                      selected: _ability == a,
                      onSelected: (_) => setState(() => _ability = a),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (f.archetypes.isNotEmpty) ...[
              Text(l.companionArchetypeLabel, style: theme.textTheme.labelLarge),
              for (final a in f.archetypes)
                ListTile(
                  key: Key('companion-archetype-${a.key}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _archetype == a.key ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  ),
                  title: NameWithOriginal(a.name, original: a.originalName),
                  subtitle: a.features.isEmpty
                      ? null
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final x in a.features)
                              RichFactRow(l.companionLevelFeature(x.level), x.text),
                          ],
                        ),
                  onTap: () => setState(() => _archetype = a.key),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.companionCancel)),
        FilledButton(
          key: const Key('companion-choices-save'),
          onPressed: () =>
              Navigator.of(context)
                  .pop<CompanionChoices>((ability: _ability, archetype: _archetype)),
          child: Text(l.companionSave),
        ),
      ],
    );
  }
}
