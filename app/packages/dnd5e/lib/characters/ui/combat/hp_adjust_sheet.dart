import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import 'combat_support.dart';

enum HpAdjustKind { damage, heal, temporary }

typedef HpAdjust = ({HpAdjustKind kind, int amount});

int? parseSignedHp(String text) {
  final clean = text.trim().replaceAll('−', '-').replaceAll(' ', '');
  final value = int.tryParse(clean.startsWith('+') ? clean.substring(1) : clean);
  return value == null || value == 0 ? null : value;
}

HpAdjust? signedAdjust(String text) => switch (parseSignedHp(text)) {
  final v? when v < 0 => (kind: HpAdjustKind.damage, amount: -v),
  final v? => (kind: HpAdjustKind.heal, amount: v),
  null => null,
};

Future<HpAdjust?> showHpAdjustSheet(BuildContext context) => showModalBottomSheet<HpAdjust>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const HpAdjustSheet(),
);

class HpAdjustSheet extends StatefulWidget {
  const HpAdjustSheet({super.key});

  @override
  State<HpAdjustSheet> createState() => _HpAdjustSheetState();
}

class _HpAdjustSheetState extends State<HpAdjustSheet> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _magnitude => (parseSignedHp(_amount.text) ?? 1).abs();

  void _pop(HpAdjust? adjust) {
    if (adjust != null) Navigator.of(context).pop(adjust);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final signed = signedAdjust(_amount.text);
    Widget button(String key, String label, HpAdjustKind kind, Color tone) => Expanded(
      child: FilledButton.tonal(
        key: Key(key),
        style: tonalButtonStyle(context, tone: tone),
        onPressed: () => _pop((kind: kind, amount: _magnitude)),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
      ),
    );
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.vitalsAdjustTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('hp-amount'),
                    controller: _amount,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(signed: true),
                    style: numericStyle(theme.textTheme.titleLarge),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _pop(signedAdjust(_amount.text)),
                    decoration: InputDecoration(
                      hintText: l.vitalsAdjustHint,
                      labelText: l.vitalsAmount,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('hp-apply'),
                  onPressed: signed == null ? null : () => _pop(signed),
                  child: Text(l.vitalsAdjustApply),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                button('hp-minus', l.vitalsDamage, HpAdjustKind.damage, tokens.blood),
                const SizedBox(width: 8),
                button('hp-plus', l.vitalsHeal, HpAdjustKind.heal, tokens.moss),
                const SizedBox(width: 8),
                button('hp-temp', l.vitalsTemporary, HpAdjustKind.temporary, tokens.arcane),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
