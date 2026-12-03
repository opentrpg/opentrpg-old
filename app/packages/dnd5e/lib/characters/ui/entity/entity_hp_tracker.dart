import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/component_widgets.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../combat/combat_support.dart';
import 'entity_commands.dart';

class EntityHpTracker extends ConsumerStatefulWidget {
  const EntityHpTracker({super.key, required this.entity, required this.canRepair});

  final CharacterEntity entity;
  final bool canRepair;

  @override
  ConsumerState<EntityHpTracker> createState() => _EntityHpTrackerState();
}

class _EntityHpTrackerState extends ConsumerState<EntityHpTracker> {
  final _amount = TextEditingController(text: '1');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(EntityRepository r, int amount) action) async {
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount < 1) {
      showCombatMessage(context, context.l5e.entityAmountInvalid);
      return;
    }
    await runEntity(context, ref, (r) => action(r, amount));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final e = widget.entity;
    final owner = e.ownerCharacterId;
    return OfflineAware(
      builder: (context, canWrite) {
        final lost = e.status == EntityStatus.lost;
        final enabled = canWrite && !lost;
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 88,
                child: TextField(
                  key: Key('entity-amount-${e.id}'),
                  controller: _amount,
                  enabled: enabled,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.entityAmount, isDense: true),
                ),
              ),
              FilledButton(
                key: Key('entity-damage-${e.id}'),
                style: tonalButtonStyle(context, tone: tokens.blood),
                onPressed: enabled ? () => _run((r, n) => r.damage(owner, e.id, n)) : null,
                child: Text(l.entityDamage),
              ),
              if (widget.canRepair)
                FilledButton(
                  key: Key('entity-repair-${e.id}'),
                  style: tonalButtonStyle(context, tone: tokens.moss),
                  onPressed: enabled
                      ? () => _run((r, n) => r.restore(owner, e.id, EntityHpKind.repair, n))
                      : null,
                  child: Text(l.entityRepair),
                ),
              if (!e.healingExcluded)
                FilledButton(
                  key: Key('entity-heal-${e.id}'),
                  style: tonalButtonStyle(context, tone: tokens.moss),
                  onPressed: enabled
                      ? () => _run((r, n) => r.restore(owner, e.id, EntityHpKind.heal, n))
                      : null,
                  child: Text(l.entityHeal),
                ),
            ],
          ),
        );
      },
    );
  }
}
