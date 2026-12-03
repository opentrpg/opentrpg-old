import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../models.dart' show HpMode;
import 'hp_mode_chooser.dart';
import 'level_up_widgets.dart';

export '../../data/level_up_controller.dart' show fixedHitPoints;

String hitPointsPreview(Dnd5eLocalizations l, {required int? rolled, required int conModifier}) {
  final con = conModifier >= 0
      ? l.levelUpHpConPlus(conModifier)
      : l.levelUpHpConMinus(conModifier.abs());
  if (rolled == null) return con;
  final total = rolled + conModifier < 1 ? 1 : rolled + conModifier;
  return l.levelUpHpTotal(con, total);
}

class LevelUpHitPointsStep extends ConsumerStatefulWidget {
  const LevelUpHitPointsStep({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<LevelUpHitPointsStep> createState() => _LevelUpHitPointsStepState();
}

class _LevelUpHitPointsStepState extends ConsumerState<LevelUpHitPointsStep> {
  late final TextEditingController _text = TextEditingController(
    text: ref.read(levelUpControllerProvider(widget.characterId)).hitPointsText,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _fill(int value) {
    _text.text = '$value';
    ref.read(levelUpControllerProvider(widget.characterId).notifier).setHitPoints('$value');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = ref.watch(levelUpControllerProvider(widget.characterId));
    final controller = ref.read(levelUpControllerProvider(widget.characterId).notifier);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final die = state.hitDie;
    final con = state.plan?.conModifier ?? 0;
    final rolled = state.hitPointsRolled;
    final outOfRange = _text.text.trim().isNotEmpty && rolled == null;
    final fixed = state.hpMode == HpMode.fixed;
    final modesUnknown = state.hitPointModes.isEmpty;
    return LevelUpStepList(
      children: [
        SectionHeader(
          l.levelUpHpTitle,
          padding: LevelUpNote.headingPadding,
          subtitle: LevelUpNote.of(
            fixed ? l.levelUpHpFixedSubtitle(die) : l.levelUpHpSubtitle(die),
          ),
        ),
        Center(
          child: SizedBox.square(
            dimension: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(AppIcons.dice, size: 120, color: tokens.ember.withValues(alpha: 0.35)),
                Text(
                  'd$die',
                  key: const Key('levelup-hp-die'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: tokens.emberText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.hitPointModes.length > 1) ...[
          const SizedBox(height: 16),
          HpModeChooser(
            modes: state.hitPointModes,
            selected: state.hpMode,
            onSelected: controller.setHpMode,
          ),
        ],
        const SizedBox(height: 16),
        if (fixed)
          Center(
            child: Text(
              l.levelUpHpFixedValue(fixedHitPoints(die)),
              key: const Key('levelup-hp-fixed-value'),
              style: theme.textTheme.titleMedium,
            ),
          ),
        if (!fixed)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 48),
              SizedBox(
                width: 160,
                child: TextField(
                  key: const Key('levelup-hp-field'),
                  controller: _text,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  style: theme.textTheme.displaySmall?.merge(AppTypography.numeric),
                  decoration: InputDecoration(
                    hintText: '1-$die',
                    errorText: outOfRange ? l.levelUpHpRange(die) : null,
                  ),
                  onChanged: (value) {
                    controller.setHitPoints(value);
                    setState(() {});
                  },
                ),
              ),
              RollInputButton(
                key: const Key('levelup-hp-roll'),
                expression: '1d$die',
                label: state.plan == null
                    ? l.levelUpHpRollLabel
                    : l.levelUpHpRollLabelLevel(state.plan!.targetLevel),
                onRolled: (total, _) => _fill(total),
              ),
            ],
          ),
        if (modesUnknown) ...[
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton(
              key: const Key('levelup-hp-fixed'),
              onPressed: () => _fill(fixedHitPoints(die)),
              child: Text(l.levelUpHpUseFixed(fixedHitPoints(die))),
            ),
          ),
          Center(
            child: Text(
              l.levelUpHpFixedHint,
              key: const Key('levelup-hp-fixed-hint'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Center(
          child: Text(
            hitPointsPreview(l, rolled: rolled, conModifier: con),
            key: const Key('levelup-hp-preview'),
            style: theme.textTheme.titleLarge?.copyWith(color: tokens.moss),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            l.levelUpHpMinimum,
            style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
          ),
        ),
      ],
    );
  }
}
