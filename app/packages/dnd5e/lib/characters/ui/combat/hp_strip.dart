import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/shake.dart';

import '../../models.dart';
import 'hp_strip_actions.dart';
import 'hp_strip_body.dart';

class HpStrip extends ConsumerStatefulWidget {
  const HpStrip({super.key, required this.character, required this.canEdit, this.solid = false});

  final CharacterDetail character;
  final bool canEdit;
  final bool solid;

  static const solidBlockWidth = 360.0;

  @override
  ConsumerState<HpStrip> createState() => _HpStripState();
}

class _HpStripState extends ConsumerState<HpStrip> with HpStripActions {
  int _hits = 0;
  int _heals = 0;

  @override
  void didUpdateWidget(HpStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.character;
    final after = widget.character;
    if (before.id != after.id) return;
    if (after.hitPointsCurrent < before.hitPointsCurrent) {
      _hits++;
    } else if (after.hitPointsCurrent > before.hitPointsCurrent) {
      _heals++;
    }
  }

  @override
  void dispose() {
    amount.dispose();
    maxTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    const tintRadius = BorderRadius.all(Radius.circular(8));
    return ShakeAndTint(
      key: const Key('hp-shake'),
      trigger: _hits == 0 ? null : _hits,
      borderRadius: tintRadius,
      child: PulseTint(
        key: const Key('hp-pulse'),
        trigger: _heals == 0 ? null : _heals,
        borderRadius: tintRadius,
        child: HpStripBody(
          character: c,
          canEdit: widget.canEdit,
          solid: widget.solid,
          maxTap: maxTap,
          amount: amount,
          onEditTemp: editTemp,
          onDamage: damageFromField,
          onHeal: healFromField,
          onAdjust: adjust,
        ),
      ),
    );
  }
}
