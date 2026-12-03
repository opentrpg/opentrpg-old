import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/retraining_models.dart';
import '../domain/character_format.dart' show abilityAbbreviation, abilityName;
import '../models.dart';
import 'level_up/level_up_widgets.dart';
import 'retraining_actions.dart';
import 'retraining_page.dart';

mixin RetrainingEditor on ConsumerState<RetrainingPage>, RetrainingActions {
  List<Widget> editor(RetrainChoice choice) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return [
      SegmentedButton<bool>(
        key: const Key('retrain-kind'),
        segments: [
          ButtonSegment(value: false, label: Text(l.retrainingKindAbility)),
          ButtonSegment(value: true, label: Text(l.retrainingKindFeat)),
        ],
        selected: {feat},
        onSelectionChanged: (value) => setState(() {
          feat = value.first;
          error = null;
        }),
      ),
      const SizedBox(height: 12),
      if (!feat) ...[
        Text(
          l.retrainingSpread(RetrainingActions.points, RetrainingActions.points - spent),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        for (final key in abilityKeys) _asiRow(choice, key),
      ] else ...[
        for (final option in choice.feats)
          LevelUpOptionCard(
            key: Key('retrain-feat-${option.index}'),
            option: option,
            selected: pickedFeat == option.index,
            onTap: () => setState(() {
              pickedFeat = pickedFeat == option.index ? null : option.index;
              ability = null;
              error = null;
            }),
          ),
        if (choice.feats.where((f) => f.index == pickedFeat).firstOrNull case final picked?
            when picked.abilityIncrease?.needsPick ?? false) ...[
          const SizedBox(height: 8),
          Text(
            l.retrainingFeatRaises(picked.name, picked.abilityIncrease!.amount),
            style: theme.textTheme.titleSmall,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final key in picked.abilityIncrease!.options)
                ChoiceChip(
                  key: Key('retrain-ability-$key'),
                  label: Text(abilityAbbreviation(l, key)),
                  selected: ability == key,
                  onSelected: (_) => setState(() => ability = key),
                ),
            ],
          ),
        ],
      ],
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            error!,
            key: const Key('retrain-error'),
            style: TextStyle(color: tokens.blood),
          ),
        ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: OfflineAware(
          builder: (context, canWrite) => FilledButton.icon(
            key: const Key('retrain-confirm'),
            onPressed: canWrite && !busy && complete(choice) && !unchanged(choice)
                ? () => confirm(choice)
                : null,
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(l.retrainingSave),
          ),
        ),
      ),
    ];
  }

  Widget _asiRow(RetrainChoice choice, String key) {
    final l = context.l5e;
    final current = asi[key] ?? 0;
    final score = choice.score(key);
    final canAdd =
        spent < RetrainingActions.points &&
        current < RetrainingActions.points &&
        score + current < choice.max(key);
    return Row(
      key: Key('retrain-asi-$key'),
      children: [
        Expanded(child: Text(abilityName(l, key))),
        Text(current == 0 ? '$score' : '$score → ${score + current}'),
        IconButton(
          key: Key('retrain-asi-$key-minus'),
          tooltip: l.retrainingRemovePoint,
          onPressed: current > 0 ? () => setState(() => asi[key] = current - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          key: Key('retrain-asi-$key-plus'),
          tooltip: l.retrainingAddPoint,
          onPressed: canAdd ? () => setState(() => asi[key] = current + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
