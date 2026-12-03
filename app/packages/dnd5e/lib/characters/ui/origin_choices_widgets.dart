import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/character_wizard_controller.dart' show OriginAnswer;
import '../models.dart';
import 'choice_grant_line.dart';
import 'level_up/level_up_widgets.dart';
import 'origin_choice_support.dart';
import 'origin_feat_extras.dart';

export 'origin_choice_support.dart' show originSourceLabel, originTextLabel;

class OriginChoiceView extends StatefulWidget {
  const OriginChoiceView({
    super.key,
    required this.choice,
    required this.answer,
    required this.onToggle,
    required this.onText,
    required this.onFeat,
    required this.onFeatAbility,
    this.onRemovedSave,
    this.isAvailable,
  });

  final OriginChoice choice;
  final OriginAnswer answer;
  final ValueChanged<String> onToggle;
  final void Function(int slot, String text) onText;
  final ValueChanged<String> onFeat;
  final ValueChanged<String> onFeatAbility;
  final ValueChanged<String>? onRemovedSave;
  final bool Function(LevelUpOption option)? isAvailable;

  @override
  State<OriginChoiceView> createState() => _OriginChoiceViewState();
}

class _OriginChoiceViewState extends State<OriginChoiceView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final choice = widget.choice;
    final answer = widget.answer;
    final isFeat = choice.kind == OriginChoiceKind.feat;
    final count = isFeat
        ? (answer.feat == null ? 0 : 1)
        : answer.picks.where((p) => p.trim().isNotEmpty).length;
    final source = originSourceLabel(l, choice.source);
    final query = _query.trim().toLowerCase();
    final available = widget.isAvailable;
    final visible = [
      for (final o in choice.options)
        if ((query.isEmpty ||
                originItemName(l, choice.kind, o.index, o.name).toLowerCase().contains(query)) &&
            (available == null || available(o)))
          o,
    ];
    final feat = answer.feat == null ? null : choice.option(answer.feat!);

    return Padding(
      key: Key('origin-choice-${choice.key}'),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(choice.name, style: theme.textTheme.titleMedium),
                    Text(
                      choice.required == 0 && choice.choose > 0
                          ? l.originChoicesOptional(source)
                          : source,
                      style: theme.textTheme.labelSmall?.copyWith(color: tokens.boneMuted),
                    ),
                  ],
                ),
              ),
              if (choice.choose > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: Text(
                    l.originChoicesCount(count, choice.choose),
                    key: Key('origin-count-${choice.key}'),
                    style: theme.textTheme.titleMedium?.merge(AppTypography.numeric),
                  ),
                ),
            ],
          ),
          if (choice.label != null || choice.fixed.isNotEmpty)
            ChoiceGrantLine(
              key: Key('origin-fixed-${choice.key}'),
              label: choice.label,
              fixed: choice.fixed.isEmpty
                  ? null
                  : l.originChoicesFixed(
                      choice.fixed.map((f) => originItemName(l, choice.kind, f.index, f.name)).join(', '),
                    ),
            ),
          if (choice.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Paragraphs.text(
                choice.note,
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            ),
          if (choice.warning != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                choice.warning!,
                key: Key('origin-warning-${choice.key}'),
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            ),
          const SizedBox(height: 8),
          if (choice.choose == 0)
            const SizedBox.shrink()
          else if (choice.freeText)
            for (var i = 0; i < choice.choose; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: TextFormField(
                  key: Key('origin-text-${choice.key}-$i'),
                  initialValue: i < answer.picks.length ? answer.picks[i] : '',
                  decoration: InputDecoration(labelText: originTextLabel(l, choice, i)),
                  onChanged: (value) => widget.onText(i, value),
                ),
              )
          else ...[
            if (choice.options.length > originSearchThreshold)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  key: Key('origin-search-${choice.key}'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l.originChoicesSearch,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            if (choice.options.isEmpty)
              Text(l.originChoicesNoOptions)
            else if (visible.isEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Text(l.originChoicesNoMatch)),
            for (final option in visible)
              LevelUpOptionCard(
                key: Key('origin-option-${choice.key}-${option.index}'),
                option: originOptionForDisplay(l, choice, option),
                showSpellLevel: choice.isClassChoice,
                selected: isFeat
                    ? answer.feat == option.index
                    : answer.picks.contains(option.index),
                onTap: () => isFeat ? widget.onFeat(option.index) : widget.onToggle(option.index),
              ),
          ],
          if (feat != null)
            OriginFeatExtras(
              feat: feat,
              answer: answer,
              onFeatAbility: widget.onFeatAbility,
              onRemovedSave: widget.onRemovedSave,
            ),
        ],
      ),
    );
  }
}
