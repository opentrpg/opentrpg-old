import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../encounter_controller.dart';
import '../encounter_models.dart';
import '../hp_change.dart';

/// Thin hit point bar of a combatant: the current hit points in resin (or in
/// [AppTokens.blood] at 25 % or less), then the temporary ones in the arcane
/// colour, over the track of what is missing. Same look as the party's.
class CombatantHpBar extends StatelessWidget {
  const CombatantHpBar({super.key, required this.combatant, this.height = 6});

  final Combatant combatant;
  final double height;

  static bool isLow(Combatant c) {
    final max = c.hitPointsMax < 1 ? 1 : c.hitPointsMax;
    return c.hitPointsCurrent.clamp(0, max) / max <= 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final c = combatant;
    final current = c.hitPointsCurrent.clamp(0, c.hitPointsMax < 1 ? 1 : c.hitPointsMax);
    final temp = c.temporaryHitPoints < 0 ? 0 : c.temporaryHitPoints;
    final max = c.hitPointsMax < 1 ? 1 : c.hitPointsMax;
    // The temporary hit points stretch the bar instead of hiding the missing ones.
    final missing = max - current;
    return Semantics(
      label: 'Barra de PG',
      value: '$current de $max${temp > 0 ? ', $temp temporales' : ''}',
      child: ClipRRect(
        key: Key('combatant-hp-bar-${c.id}'),
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: tokens.stoneRaised,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (current > 0)
                  Expanded(
                    flex: current,
                    child: isLow(c)
                        ? ColoredBox(color: tokens.blood, child: const SizedBox.expand())
                        : const ResinSurface(shape: RoundedRectangleBorder(), seed: 7),
                  ),
                if (temp > 0)
                  Expanded(
                    flex: temp,
                    child: ColoredBox(color: tokens.arcane, child: const SizedBox.expand()),
                  ),
                if (missing > 0) Spacer(flex: missing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "14 / 21 PG" in tabular figures, with the temporary ones beside them.
class HitPointsFigure extends StatelessWidget {
  const HitPointsFigure({super.key, required this.combatant});

  final Combatant combatant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final c = combatant;
    final low = CombatantHpBar.isLow(c);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '${c.hitPointsCurrent}',
          key: Key('sheet-hp-${c.id}'),
          style: theme.textTheme.headlineMedium
              ?.merge(AppTypography.numeric)
              .copyWith(color: low ? tokens.bloodText : null, fontWeight: FontWeight.w700),
        ),
        Text(
          ' / ${c.hitPointsMax} PG',
          style: theme.textTheme.titleSmall
              ?.merge(AppTypography.numeric)
              .copyWith(color: tokens.boneMuted),
        ),
        const Spacer(),
        if (c.temporaryHitPoints > 0)
          Text(
            'Temporal: ${c.temporaryHitPoints}',
            key: Key('sheet-temp-${c.id}'),
            style: theme.textTheme.labelLarge
                ?.merge(AppTypography.numeric)
                .copyWith(color: tokens.arcaneText),
          ),
      ],
    );
  }
}

/// The "Cambio de vida" card: a field that takes "-7", "+5" or "t8" (Enter
/// applies it), the Daño, Curar and Temporal buttons for a bare number, the
/// rules in one line, the last change and "Deshacer último cambio". With
/// several [combatants], the change applies to all of them at once.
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
    final entry = parseHpEntry(_field.text, fallback: button);
    if (entry == null) {
      setState(
        () => _error = _field.text.trim().isEmpty
            ? 'Escribe una cantidad.'
            : 'Escribe -7 para daño, +5 para curar o t8 para temporales (hasta $maxHpAmount).',
      );
      _focus.requestFocus();
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    final ids = [for (final c in widget.combatants) c.id];
    final done = await runTableAction(context, () => _controller.applyHp(ids, entry));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deshecho: $undone')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final history = ref.watch(encounterHistoryProvider(widget.campaignId));
    final last = history.isEmpty ? null : history.last;
    final several = widget.combatants.length > 1;
    return OfflineAware(
      builder: (context, canWrite) {
        final enabled = canWrite && !_busy;
        return Column(
          key: const Key('hp-change-card'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              several ? 'Cambio de vida para ${widget.combatants.length} combatientes' : 'Cambio de vida',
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
                hintText: '-7, +5 o t8 y Enter',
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
                  child: _KindButton(
                    key: const Key('hp-damage'),
                    label: 'Daño',
                    color: tokens.blood,
                    onPressed: enabled ? () => _apply(HpChangeKind.damage) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KindButton(
                    key: const Key('hp-heal'),
                    label: 'Curar',
                    color: tokens.moss,
                    onPressed: enabled ? () => _apply(HpChangeKind.heal) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _KindButton(
                    key: const Key('hp-temporary'),
                    label: 'Temporal',
                    color: tokens.arcane,
                    onPressed: enabled ? () => _apply(HpChangeKind.temporary) : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'El daño consume primero la vida temporal. La temporal no se suma: queda la mayor.',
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
                child: const Text('Deshacer último cambio'),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A tonal button tinted with the colour of what it does.
class _KindButton extends StatelessWidget {
  const _KindButton({super.key, required this.label, required this.color, required this.onPressed});

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Color.alphaBlend(color.withValues(alpha: 0.22), tokens.stoneRaised),
        foregroundColor: tokens.bone,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
    );
  }
}
