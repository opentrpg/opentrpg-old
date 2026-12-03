import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../models.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'lay_on_hands_target_sheet.dart';
import 'panel_support.dart';

class LayOnHandsRow extends ConsumerStatefulWidget {
  const LayOnHandsRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  ConsumerState<LayOnHandsRow> createState() => _LayOnHandsRowState();
}

class _LayOnHandsRowState extends ConsumerState<LayOnHandsRow> {
  int _amount = 1;

  CharacterDetail get _character => widget.panel.character;
  bool get _canEdit => widget.panel.canEdit;

  Future<void> _healSelf(int remaining) async {
    final amount = _amount.clamp(1, remaining);
    await runCombat(
      context,
      () => panelController(ref, _character).layOnHands(amount),
      success: context.l5e.layOnHandsHealedSelf(amount),
    );
  }

  Future<void> _healOther(int remaining) async {
    final target = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          LayOnHandsTargetSheet(campaignId: _character.campaignId, ownId: _character.id),
    );
    if (target == null || !mounted) return;
    final amount = _amount.clamp(1, remaining);
    await runCombat(
      context,
      () => panelController(
        ref,
        _character,
      ).layOnHands(amount, targetSelf: false, note: 'Curar a $target'),
      success: context.l5e.layOnHandsHealedOther(amount, target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final loh = panelMap(widget.panel.panel.data['layOnHands']);
    final pool = panelInt(loh['pool']) ?? 0;
    final used = panelInt(loh['used']) ?? 0;
    final remaining = (pool - used).clamp(0, pool);
    final amount = remaining == 0 ? 0 : _amount.clamp(1, remaining);
    return CombatActionRow(
      icon: AppIcons.drop,
      title: featureLabel('lay-on-hands'),
      original: featureOriginal('lay-on-hands'),
      actionKind: ActionKind.action,
      cost: '$remaining / $pool',
      costKey: const Key('loh-remaining'),
      subtitle: l.layOnHandsDescription,
      info: const FeatureInfoButton(index: 'lay-on-hands'),
      details: [
        if (remaining > 1)
          Row(
            children: [
              Expanded(
                child: Slider(
                  key: const Key('loh-slider'),
                  min: 1,
                  max: remaining.toDouble(),
                  divisions: remaining - 1,
                  value: amount.toDouble(),
                  label: '$amount',
                  onChanged: _canEdit ? (v) => setState(() => _amount = v.round()) : null,
                ),
              ),
              SizedBox(
                width: 32,
                child: Text(
                  '$amount',
                  key: const Key('loh-amount'),
                  style: numericStyle(theme.textTheme.bodyMedium),
                ),
              ),
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(remaining == 0 ? l.layOnHandsDepleted : l.layOnHandsAmountOne),
          ),
      ],
      actions: [
        FilledButton.icon(
          key: const Key('loh-heal-self'),
          onPressed: _canEdit && remaining > 0 ? () => _healSelf(remaining) : null,
          icon: const AppIcon(AppIcons.drop, size: 18),
          label: Text(l.layOnHandsHealSelf),
        ),
        FilledButton.tonalIcon(
          key: const Key('loh-heal-other'),
          style: tonalButtonStyle(context),
          onPressed: _canEdit && remaining > 0 ? () => _healOther(remaining) : null,
          icon: const AppIcon(AppIcons.heart, size: 18),
          label: Text(l.layOnHandsHealOther),
        ),
      ],
    );
  }
}
