import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../character_tabs.dart' show OverrideMark;
import 'combat_support.dart';
import 'counter_events.dart';
import 'death_saves_strip.dart';
import 'hp_bar.dart';
import 'hp_change_block.dart';
import 'hp_max_dialog.dart';

class HpStripBody extends StatelessWidget {
  const HpStripBody({
    super.key,
    required this.character,
    required this.canEdit,
    required this.solid,
    required this.maxTap,
    required this.amount,
    required this.onEditTemp,
    required this.onDamage,
    required this.onHeal,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool solid;
  final TapGestureRecognizer maxTap;
  final TextEditingController amount;
  final VoidCallback onEditTemp;
  final VoidCallback onDamage;
  final VoidCallback onHeal;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final max = c.sheet.hitPointsMax;
    final fraction = max <= 0 ? 0.0 : (c.hitPointsCurrent / max).clamp(0.0, 1.0);
    final theme = Theme.of(context);
    final l = context.l5e;
    final tokens = context.tokens;
    final down = c.hitPointsCurrent == 0;
    final low = fraction <= .25;
    final figures = numericStyle(theme.textTheme.headlineMedium)?.copyWith(
      color: low ? tokens.bloodText : tokens.bone,
      fontWeight: FontWeight.w700,
      height: 1.1,
    );
    final muted = numericStyle(theme.textTheme.titleMedium)?.copyWith(color: tokens.boneMuted);
    final temp = c.temporaryHitPoints;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                l.vitalsHpShort,
                style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
              ),
            ),
            KeyedSubtree(
              key: const Key('hp-max-edit'),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${c.hitPointsCurrent}'),
                    TextSpan(
                      text: ' / $max',
                      recognizer: canEdit ? maxTap : null,
                      mouseCursor: canEdit ? SystemMouseCursors.click : null,
                    ),
                  ],
                ),
                key: const Key('combat-hp'),
                style: figures,
                semanticsLabel: l.vitalsHpSemantics(c.hitPointsCurrent, max),
              ),
            ),
            OverrideMark(character: c, field: hitPointsMaxField),
            const SizedBox(width: 4),
            if (temp > 0 || canEdit)
              Flexible(
                child: Tooltip(
                  message: temp > 0 ? l.vitalsTemporary : l.vitalsAddTemporary,
                  child: InkWell(
                    key: const Key('temp-hp'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: canEdit ? onEditTemp : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Center(
                          widthFactor: 1,
                          child: temp > 0
                              ? Text(
                                  l.vitalsTempShort(temp),
                                  style: muted?.copyWith(color: tokens.arcaneText),
                                  semanticsLabel: l.vitalsTemporaryValue(temp),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Text(
                                  l.vitalsTempAdd,
                                  key: const Key('temp-hp-add'),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: tokens.boneMuted,
                                  ),
                                  semanticsLabel: l.vitalsAddTemporary,
                                  maxLines: 1,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        if (down)
          DeathSavesStrip(character: c, canEdit: canEdit)
        else
          HpBar(fraction: fraction, current: c.hitPointsCurrent, max: max),
        const SizedBox(height: 8),
        HpChangeBlock(
          canEdit: canEdit,
          solid: solid,
          amount: amount,
          onDamage: onDamage,
          onHeal: onHeal,
        ),
        if (canEdit && c.combat.listeningTo(CounterEvent.damagePrevented).isNotEmpty)
          CounterPreventedField(character: c),
      ],
    );
  }
}
