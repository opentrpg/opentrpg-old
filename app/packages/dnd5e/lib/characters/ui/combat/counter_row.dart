import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_errors.dart';
import 'combat_rows.dart';
import 'counter_actions.dart';
import 'number_prompt.dart';

extension CounterEventLabel on CounterEvent {
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    CounterEvent.damageTaken => l.counterSourceDamageTaken,
    CounterEvent.damageDealt => l.counterSourceDamageDealt,
    CounterEvent.damagePrevented => l.counterSourceDamagePrevented,
  };
}

class CounterRow extends ConsumerWidget {
  const CounterRow({
    super.key,
    required this.character,
    required this.counter,
    required this.canEdit,
  });

  final CharacterDetail character;
  final CharacterCounter counter;
  final bool canEdit;

  Future<void> _set(BuildContext context, WidgetRef ref, int value, {String? success}) async {
    await runCombat(
      context,
      () => combatController(ref, character).setCounter(counter.key, value),
      success: success,
    );
  }

  Future<void> _prompt(BuildContext context, WidgetRef ref) async {
    final l = context.l5e;
    final value = await promptNumber(
      context,
      title: l.counterSetTitle(counter.name),
      label: l.counterSetLabel,
      initial: counter.value,
      max: counter.cap,
    );
    if (value == null || !context.mounted) return;
    await _set(context, ref, value, success: l.counterUpdated);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final small = Theme.of(context).textTheme.bodySmall;
    final c = counter;
    final active = c.activeLabels;
    final resets = [
      for (final r in c.resetOn) r.labelOf(context.l10n),
      if (c.idleRounds case final rounds?) l.counterIdleRounds(rounds),
    ];
    return CombatActionRow(
      icon: AppIcons.blockCounter,
      title: c.name,
      original: c.originalName,
      cost: '${c.value} / ${c.cap}',
      costKey: Key('counter-${c.key}-value'),
      subtitle: l.counterCounts(c.sources.map((s) => s.labelOf(l)).join(' · ')),
      details: [
        Semantics(
          label: l.counterValueSemantics(c.name, c.value, c.cap),
          child: _ThresholdMarks(counter: c),
        ),
        if (active.isNotEmpty)
          Text(
            l.counterActive(active.join(' · ')),
            key: Key('counter-${c.key}-active'),
            style: small,
          ),
        if (resets.isNotEmpty)
          Text(
            l.counterResets(resets.join(' · ')),
            key: Key('counter-${c.key}-resets'),
            style: small,
          ),
        if (character.combat.actionsOf(c.key).isNotEmpty)
          CounterActionButtons(character: character, counter: c, canEdit: canEdit),
      ],
      actions: [
        IconButton.filledTonal(
          key: Key('counter-${c.key}-minus'),
          tooltip: l.counterDecrease,
          onPressed: canEdit && c.value > 0 ? () => _set(context, ref, c.value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton.filledTonal(
          key: Key('counter-${c.key}-plus'),
          tooltip: l.counterIncrease,
          onPressed: canEdit && c.value < c.cap ? () => _set(context, ref, c.value + 1) : null,
          icon: const Icon(Icons.add),
        ),
        IconButton(
          key: Key('counter-${c.key}-set'),
          tooltip: l.counterSetTooltip,
          onPressed: canEdit ? () => _prompt(context, ref) : null,
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    );
  }
}

class _ThresholdMarks extends StatelessWidget {
  const _ThresholdMarks({required this.counter});

  final CharacterCounter counter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l5e;
    final c = counter;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                LinearProgressIndicator(
                  key: Key('counter-${c.key}-bar'),
                  value: c.cap == 0 ? 0 : (c.value / c.cap).clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                for (final t in c.thresholds)
                  if (t.at < c.cap)
                    Positioned(
                      left: constraints.maxWidth * t.at / c.cap,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 2, color: scheme.onSurface),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final t in c.thresholds)
                Text(
                  l.counterThresholdMark(t.at),
                  key: Key('counter-${c.key}-mark-${t.at}'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: t.active ? scheme.primary : scheme.onSurfaceVariant,
                    fontWeight: t.active ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
