import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show Condition;
import '../../../characters/ui/combat/dead_notice.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_controller.dart';
import 'dm_sheet_actions.dart';
import 'dm_sheet_hit_points.dart';
import 'dm_sheet_sections.dart';

Future<void> showDmCharacterSheet(
  BuildContext context, {
  required String campaignId,
  required String characterId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (_) => DmCharacterSheet(campaignId: campaignId, characterId: characterId),
);

class DmCharacterSheet extends ConsumerStatefulWidget {
  const DmCharacterSheet({super.key, required this.campaignId, required this.characterId});

  final String campaignId;
  final String characterId;

  @override
  ConsumerState<DmCharacterSheet> createState() => _DmCharacterSheetState();
}

class _DmCharacterSheetState extends ConsumerState<DmCharacterSheet>
    with DmSheetActions<DmCharacterSheet> {
  final _amount = TextEditingController();

  @override
  String get campaignId => widget.campaignId;

  @override
  TextEditingController get amount => _amount;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final party = ref.watch(partyControllerProvider(widget.campaignId)).value ?? const [];
    final m = party.where((p) => p.id == widget.characterId).firstOrNull;
    if (m == null) {
      return SizedBox(height: 160, child: Center(child: Text(context.l5e.dmSheetGone)));
    }
    final names = {
      for (final c in ref.watch(conditionsProvider(null)).value ?? const <Condition>[])
        c.index: c.displayName,
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          key: const Key('dm-character-sheet'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DmSheetHeader(member: m, onChangeOwner: () => changeOwner(m)),
              if (m.isDead) DeadNotice(onRevive: () => revive(m)),
              const SizedBox(height: 8),
              DmSheetHitPoints(
                member: m,
                amount: _amount,
                value: amountValue,
                onAmountChanged: () => setState(() {}),
                onMaximum: () => setMaximum(m),
                onDamage: () => damage(m),
                onHeal: () => heal(m),
                onTemporary: () => setTemporary(m),
              ),
              const SizedBox(height: 16),
              DmSheetConditions(
                member: m,
                names: names,
                onAdd: () => addCondition(m),
                onRemove: (index, title) => removeCondition(m, index, title),
              ),
              const SizedBox(height: 16),
              DmSheetOpenFullButton(characterId: m.id),
            ],
          ),
        ),
      ),
    );
  }
}
