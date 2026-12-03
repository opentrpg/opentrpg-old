import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import 'combat_support.dart';
import 'hp_strip.dart';

const bandButtonPadding = EdgeInsets.symmetric(horizontal: 12);

class HpChangeBlock extends StatelessWidget {
  const HpChangeBlock({
    super.key,
    required this.canEdit,
    required this.solid,
    required this.amount,
    required this.onDamage,
    required this.onHeal,
  });

  final bool canEdit;
  final bool solid;
  final TextEditingController amount;
  final VoidCallback onDamage;
  final VoidCallback onHeal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final tokens = context.tokens;
    return changeBlock(
      Row(
        children: [
          Expanded(
            child: FilledButton.tonalIcon(
              key: const Key('hp-minus'),
              style: buttonStyle(context, tokens.blood),
              onPressed: canEdit ? onDamage : null,
              icon: const Icon(Icons.remove),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l.vitalsDamage, maxLines: 1, softWrap: false),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 72,
            child: Semantics(
              label: l.vitalsAmount,
              child: TextField(
                key: const Key('hp-amount'),
                controller: amount,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: numericStyle(theme.textTheme.titleMedium),
                decoration: const InputDecoration(
                  hintText: '0',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonalIcon(
              key: const Key('hp-plus'),
              style: buttonStyle(context, tokens.moss),
              onPressed: canEdit ? onHeal : null,
              icon: const Icon(Icons.add),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l.vitalsHeal, maxLines: 1, softWrap: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle buttonStyle(BuildContext context, Color tone) {
    if (!solid) {
      return tonalButtonStyle(
        context,
        tone: tone,
      ).merge(FilledButton.styleFrom(padding: bandButtonPadding));
    }
    final tokens = context.tokens;
    final text = bestOn(tone, [tokens.bone, tokens.obsidian]);
    return FilledButton.styleFrom(
      backgroundColor: tone,
      foregroundColor: text,
      iconColor: text,
      padding: bandButtonPadding,
      minimumSize: const Size(0, 44),
      disabledBackgroundColor: tokens.bone.withValues(alpha: 0.12),
      disabledForegroundColor: tokens.bone.withValues(alpha: 0.38),
      disabledIconColor: tokens.bone.withValues(alpha: 0.38),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget changeBlock(Widget row) => !solid
      ? row
      : Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            key: const Key('hp-change-block'),
            constraints: const BoxConstraints(maxWidth: HpStrip.solidBlockWidth),
            child: row,
          ),
        );
}
