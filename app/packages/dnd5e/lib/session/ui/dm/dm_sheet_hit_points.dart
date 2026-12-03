import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/big_number.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';
import 'party_hp_bar.dart';

class DmSheetHitPoints extends StatelessWidget {
  const DmSheetHitPoints({
    super.key,
    required this.member,
    required this.amount,
    required this.value,
    required this.onAmountChanged,
    required this.onMaximum,
    required this.onDamage,
    required this.onHeal,
    required this.onTemporary,
  });

  final PartyMember member;
  final TextEditingController amount;
  final int? value;
  final VoidCallback onAmountChanged;
  final VoidCallback onMaximum;
  final VoidCallback onDamage;
  final VoidCallback onHeal;
  final VoidCallback onTemporary;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final hasValue = value != null && value! > 0;
    final temporary = m.temporaryHitPoints > 0
        ? l.dmSheetTemporarySuffix(m.temporaryHitPoints)
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HpBar(member: m),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: '${l.partyMemberHp(m.hitPointsCurrent, m.hitPointsMax)}$temporary',
                excludeSemantics: true,
                child: Wrap(
                  key: const Key('dm-sheet-hp'),
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    BigNumber(
                      '${m.hitPointsCurrent}',
                      unit: l.combatantHpOutOf(m.hitPointsMax),
                      color: HpBar.isLow(m) ? tokens.bloodText : null,
                    ),
                    if (temporary.isNotEmpty)
                      Text(
                        temporary,
                        style: theme.textTheme.titleMedium
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: tokens.arcaneText),
                      ),
                  ],
                ),
              ),
            ),
            OfflineAware(
              builder: (context, canWrite) => TextButton.icon(
                key: const Key('dm-hp-max'),
                onPressed: canWrite ? onMaximum : null,
                icon: const AppIcon(AppIcons.quill, size: 18),
                label: Text(l.dmSheetMaxButton),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('dm-amount'),
          controller: amount,
          keyboardType: TextInputType.number,
          onChanged: (_) => onAmountChanged(),
          decoration: InputDecoration(
            labelText: l.dmSheetAmount,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        OfflineAware(
          builder: (context, canWrite) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                key: const Key('dm-damage'),
                style: tonalButtonStyle(context, tone: tokens.blood),
                onPressed: canWrite && hasValue ? onDamage : null,
                icon: const AppIcon(AppIcons.splash, size: 20),
                label: Text(l.dmSheetDamage),
              ),
              FilledButton.tonalIcon(
                key: const Key('dm-heal'),
                style: tonalButtonStyle(context, tone: tokens.moss),
                onPressed: canWrite && hasValue ? onHeal : null,
                icon: const AppIcon(AppIcons.drop, size: 20),
                label: Text(l.dmSheetHeal),
              ),
              OutlinedButton.icon(
                key: const Key('dm-temp'),
                onPressed: canWrite && value != null ? onTemporary : null,
                icon: const AppIcon(AppIcons.shield, size: 20),
                label: Text(l.dmSheetSetTemporary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
