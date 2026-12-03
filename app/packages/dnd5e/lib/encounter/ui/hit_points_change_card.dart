import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_controller.dart';
import '../encounter_models.dart';
import '../hp_change.dart';
import 'hp_kind_button.dart';

class HitPointsChangeCard extends ConsumerStatefulWidget {
  const HitPointsChangeCard({
    super.key,
    required this.campaignId,
    required this.combatants,
    this.autofocus = false,
  });

  final String campaignId;
  final List<Combatant> combatants;
  final bool autofocus;

  @override
  ConsumerState<HitPointsChangeCard> createState() => _HitPointsChangeCardState();
}

class _HitPointsChangeCardState extends ConsumerState<HitPointsChangeCard> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  EncounterController get _controller =>
      ref.read(encounterControllerProvider(widget.campaignId).notifier);

  Future<void> _apply([HpChangeKind? button]) async {
    final l = context.l5e;
    final entry = parseHpEntry(_field.text, fallback: button);
    if (entry == null) {
      setState(
        () => _error = _field.text.trim().isEmpty
            ? l.hpBlockErrorEmpty
            : l.hpBlockErrorFormat(maxHpAmount),
      );
      _focus.requestFocus();
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final ids = [for (final c in widget.combatants) c.id];
    final done = await runTableAction(context, () => _controller.applyHp(l, ids, entry));
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) _field.clear();
    _focus.requestFocus();
  }

  Future<void> _undo() async {
    setState(() => _busy = true);
    String? undone;
    await runTableAction(context, () async => undone = await _controller.undo());
    if (!mounted) return;
    setState(() => _busy = false);
    if (undone != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l5e.hpBlockUndone(undone!))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final history = ref.watch(encounterHistoryProvider(widget.campaignId));
    final last = history.isEmpty ? null : history.last;
    final l = context.l5e;
    return OfflineAware(
      builder: (context, canWrite) {
        final enabled = canWrite && !_busy;
        return Column(
          key: const Key('hp-change-card'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.hpBlockTitle(widget.combatants.length),
              style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
            ),
            const SizedBox(height: 6),
            TextField(
              key: const Key('hp-change-field'),
              controller: _field,
              focusNode: _focus,
              autofocus: widget.autofocus,
              enabled: enabled,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-−tT ]')),
                LengthLimitingTextInputFormatter(8),
              ],
              style: AppTypography.numeric,
              decoration: InputDecoration(
                hintText: l.hpBlockHint,
                errorText: _error,
                errorMaxLines: 2,
                isDense: true,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: enabled ? (_) => _apply() : null,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: HpKindButton(
                    key: const Key('hp-damage'),
                    label: l.hpBlockDamage,
                    color: tokens.blood,
                    onPressed: enabled ? () => _apply(HpChangeKind.damage) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HpKindButton(
                    key: const Key('hp-heal'),
                    label: l.hpBlockHeal,
                    color: tokens.moss,
                    onPressed: enabled ? () => _apply(HpChangeKind.heal) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HpKindButton(
                    key: const Key('hp-temporary'),
                    label: l.hpBlockTemporary,
                    color: tokens.arcane,
                    onPressed: enabled ? () => _apply(HpChangeKind.temporary) : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.hpBlockRules,
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
            if (last != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  AppIcon(AppIcons.undo, size: 16, color: tokens.boneMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      last.description,
                      key: const Key('hp-last-change'),
                      style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('hp-undo'),
                onPressed: enabled && last != null ? _undo : null,
                child: Text(l.hpBlockUndo),
              ),
            ),
          ],
        );
      },
    );
  }
}
