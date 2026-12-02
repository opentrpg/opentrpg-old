import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/shake.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show Condition;
import '../../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton, openSpellDetail;
import '../../../catalog/ui/condition_sheet.dart';
import '../../dnd5e_characters_controller.dart';
import '../../domain/character_format.dart';
import '../../domain/combat_math.dart';
import '../../models.dart';
import '../character_tabs.dart' show OverrideMark, titleFromSpellIndex;
import 'combat_support.dart';
import 'combat_undo.dart';
import 'concentration_flow.dart';

Dnd5eCharacterController _controller(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

// ---------------------------------------------------------------------------
// Hit points
// ---------------------------------------------------------------------------

/// The hit points band of the status header: "PG 20 / 28" in large tabular
/// figures (" / 28" edits the maximum) with the temporary hit points on the
/// same line ("+3 temp", a tap edits them); under them the bar of hit points
/// across the whole width, filled with resin ([ResinSurface]; the death saves
/// in its place at 0 hit points); then the labelled damage and healing row,
/// `[− Daño] [cantidad] [+ Curar]`. At a quarter of the hit points or less
/// the figure turns to blood.
///
/// When the hit points of the same character go down the band shakes and is
/// tinted with blood ([ShakeAndTint]); when they go up it pulses in moss
/// ([PulseTint]).
///
/// With [solid] (the wide sheet of the computer) damage, the amount and
/// healing are one compact block of solid buttons, in blood and moss with
/// the text that reads best on them.
class HpStrip extends ConsumerStatefulWidget {
  const HpStrip({super.key, required this.character, required this.canEdit, this.solid = false});

  final CharacterDetail character;
  final bool canEdit;
  final bool solid;

  /// Width of the block of damage and healing with [solid].
  static const solidBlockWidth = 360.0;

  @override
  ConsumerState<HpStrip> createState() => _HpStripState();
}

class _HpStripState extends ConsumerState<HpStrip> {
  final _amount = TextEditingController(text: '1');
  late final _maxTap = TapGestureRecognizer()..onTap = _editMax;

  /// Bumped when the hit points go down (damage) or up (healing).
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
    _amount.dispose();
    _maxTap.dispose();
    super.dispose();
  }

  /// Edits the maximum hit points as the `hitPointsMax` override (merged with
  /// the character's other overrides, since the list is replaced as a whole).
  /// The DM applies it directly; a player's edit of an active character goes
  /// to the DM for approval.
  Future<void> _editMax() async {
    if (!widget.canEdit) return;
    final c = widget.character;
    final current = c.overrideOf(hitPointsMaxField);
    final choice = await showDialog<HpMaxChoice>(
      context: context,
      builder: (_) => HpMaxDialog(value: c.sheet.hitPointsMax, overridden: current != null),
    );
    if (choice == null || !mounted) return;
    final others = [
      for (final o in c.overrides)
        if (o.field != hitPointsMaxField) o,
    ];
    final List<CharacterOverride> overrides;
    switch (choice) {
      case HpMaxReset():
        if (current == null) return;
        overrides = others;
      case HpMaxValue(:final value):
        if (current?.value == value || (current == null && value == c.sheet.hitPointsMax)) {
          showCombatMessage(context, 'No hay cambios que guardar.');
          return;
        }
        overrides = [
          ...others,
          CharacterOverride(field: hitPointsMaxField, value: value, note: current?.note),
        ];
    }
    SheetSaveResult? result;
    final done = await runCombat(context, () async {
      result = await _controller(ref, c).saveSheet(SheetPatch(overrides: overrides));
    });
    if (!done || !mounted) return;
    showCombatMessage(context, switch (result) {
      PendingApproval() => 'Enviado al DM para aprobación',
      _ when choice is HpMaxReset => 'PG máximos: vuelven al cálculo.',
      _ => 'PG máximos actualizados.',
    });
  }

  /// The amount in the field, or null (with a message) when it is not a number.
  int? _readAmount() {
    final value = int.tryParse(_amount.text.trim());
    if (value == null || value < 1) {
      showCombatMessage(context, 'Escribe una cantidad mayor que 0.');
      return null;
    }
    return value;
  }

  Future<void> _damage() async {
    final amount = _readAmount();
    if (amount == null) return;
    final c = widget.character;
    // The server applies the damage (temporary hit points first) and says what
    // it meant for the concentration; a lost concentration is part of the
    // change that "Deshacer" puts back.
    // What it meant for the concentration goes in the same message.
    final concentration = <String>[];
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () async {
        final outcome = await _controller(ref, c).applyDamage(amount);
        if (!mounted) return;
        await resolveDamageOutcome(
          context,
          ref,
          outcome,
          characterId: c.id,
          report: concentration.add,
        );
      },
      describe: (_, after) => damageMessage(after, amount, concentration: concentration),
    );
  }

  Future<void> _heal() async {
    final amount = _readAmount();
    if (amount == null) return;
    final c = widget.character;
    final next = applyHealing(hp: c.hitPointsCurrent, max: c.sheet.hitPointsMax, amount: amount);
    // Coming back from 0 clears the death saves.
    final revived = c.hitPointsCurrent == 0 && next > 0;
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () => _controller(ref, c).patchCombat(
        CombatPatch(
          hitPointsCurrent: next,
          deathSaveSuccesses: revived && c.deathSaveSuccesses != 0 ? 0 : null,
          deathSaveFailures: revived && c.deathSaveFailures != 0 ? 0 : null,
        ),
      ),
      describe: healMessage,
    );
  }

  Future<void> _editTemp() async {
    final c = widget.character;
    final value = await promptNumber(
      context,
      title: 'PG temporales',
      label: 'PG temporales',
      initial: c.temporaryHitPoints,
    );
    if (value == null || !mounted) return;
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () => _controller(ref, c).patchCombat(CombatPatch(temporaryHitPoints: value)),
      describe: temporaryMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    final max = c.sheet.hitPointsMax;
    final fraction = max <= 0 ? 0.0 : (c.hitPointsCurrent / max).clamp(0.0, 1.0);
    const tintRadius = BorderRadius.all(Radius.circular(8));
    return ShakeAndTint(
      key: const Key('hp-shake'),
      trigger: _hits == 0 ? null : _hits,
      borderRadius: tintRadius,
      child: PulseTint(
        key: const Key('hp-pulse'),
        trigger: _heals == 0 ? null : _heals,
        borderRadius: tintRadius,
        child: _strip(context, c, max, fraction),
      ),
    );
  }

  Widget _strip(BuildContext context, CharacterDetail c, int max, double fraction) {
    final theme = Theme.of(context);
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
                'PG',
                style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
              ),
            ),
            // Only " / max" reacts to taps: it opens the maximum editor.
            KeyedSubtree(
              key: const Key('hp-max-edit'),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${c.hitPointsCurrent}'),
                    TextSpan(
                      text: ' / $max',
                      recognizer: widget.canEdit ? _maxTap : null,
                      mouseCursor: widget.canEdit ? SystemMouseCursors.click : null,
                    ),
                  ],
                ),
                key: const Key('combat-hp'),
                style: figures,
                semanticsLabel: '${c.hitPointsCurrent} de $max puntos de golpe',
              ),
            ),
            OverrideMark(character: c, field: hitPointsMaxField),
            const SizedBox(width: 4),
            // Without temporary hit points, a quiet "+ temp" that adds them.
            if (temp > 0 || widget.canEdit)
              Flexible(
                child: Tooltip(
                  message: temp > 0 ? 'PG temporales' : 'Añadir PG temporales',
                  child: InkWell(
                    key: const Key('temp-hp'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: widget.canEdit ? _editTemp : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Center(
                          widthFactor: 1,
                          child: temp > 0
                              ? Text(
                                  '+$temp temp',
                                  style: muted?.copyWith(color: tokens.arcaneText),
                                  semanticsLabel: 'PG temporales: $temp',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Text(
                                  '+ temp',
                                  key: const Key('temp-hp-add'),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: tokens.boneMuted,
                                  ),
                                  semanticsLabel: 'Añadir PG temporales',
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
          DeathSavesStrip(character: c, canEdit: widget.canEdit)
        else
          HpBar(fraction: fraction, current: c.hitPointsCurrent, max: max),
        const SizedBox(height: 8),
        _changeBlock(
          Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                key: const Key('hp-minus'),
                style: _buttonStyle(context, tokens.blood),
                onPressed: widget.canEdit ? _damage : null,
                icon: const Icon(Icons.remove),
                // With very large text the label shrinks rather than being cut.
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Daño', maxLines: 1, softWrap: false),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 72,
              child: Semantics(
                label: 'Cantidad',
                child: TextField(
                  key: const Key('hp-amount'),
                  controller: _amount,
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
                style: _buttonStyle(context, tokens.moss),
                onPressed: widget.canEdit ? _heal : null,
                icon: const Icon(Icons.add),
                // With very large text the label shrinks rather than being cut.
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Curar', maxLines: 1, softWrap: false),
                ),
              ),
            ),
          ],
          ),
        ),
      ],
    );
  }

  /// Tonal buttons in the narrow band; solid ones in the wide block.
  ButtonStyle _buttonStyle(BuildContext context, Color tone) {
    if (!widget.solid) {
      return tonalButtonStyle(context, tone: tone).merge(FilledButton.styleFrom(padding: _bandButtonPadding));
    }
    final tokens = context.tokens;
    final text = bestOn(tone, [tokens.bone, tokens.obsidian]);
    return FilledButton.styleFrom(
      backgroundColor: tone,
      foregroundColor: text,
      iconColor: text,
      padding: _bandButtonPadding,
      minimumSize: const Size(0, 44),
      disabledBackgroundColor: tokens.bone.withValues(alpha: 0.12),
      disabledForegroundColor: tokens.bone.withValues(alpha: 0.38),
      disabledIconColor: tokens.bone.withValues(alpha: 0.38),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  /// The row across the band, or a compact block of [solidBlockWidth].
  Widget _changeBlock(Widget row) => !widget.solid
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

/// The bar of hit points: a track across the whole width with a resin fill
/// ([ResinSurface]) as wide as [fraction]. At a quarter or less the resin
/// darkens.
class HpBar extends StatelessWidget {
  const HpBar({super.key, required this.fraction, required this.current, required this.max});

  final double fraction;
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(6));
    return Semantics(
      label: 'Barra de PG',
      value: '$current de $max',
      child: ClipRRect(
        key: const Key('hp-bar'),
        borderRadius: radius,
        child: SizedBox(
          height: 12,
          child: ColoredBox(
            color: context.tokens.stoneRaised,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                key: const Key('hp-bar-fill'),
                widthFactor: fraction,
                heightFactor: 1,
                child: ResinSurface(
                  shape: const RoundedRectangleBorder(borderRadius: radius),
                  seed: 7,
                  depth: fraction <= .25 ? 0.7 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inner padding of the damage and healing buttons: narrower than the
/// default, so their labels fit at 130 % text on a phone.
const _bandButtonPadding = EdgeInsets.symmetric(horizontal: 12);

/// Override field of the maximum hit points.
const hitPointsMaxField = 'hitPointsMax';

/// What [HpMaxDialog] resolves to.
sealed class HpMaxChoice {
  const HpMaxChoice();
}

/// Save [value] as the override.
class HpMaxValue extends HpMaxChoice {
  const HpMaxValue(this.value);

  final int value;
}

/// Remove the override ("Volver al cálculo").
class HpMaxReset extends HpMaxChoice {
  const HpMaxReset();
}

/// Number field for the maximum hit points with "Guardar" and, when the value
/// is overridden, "Volver al cálculo".
class HpMaxDialog extends StatefulWidget {
  const HpMaxDialog({super.key, required this.value, required this.overridden});

  final int value;
  final bool overridden;

  @override
  State<HpMaxDialog> createState() => _HpMaxDialogState();
}

class _HpMaxDialogState extends State<HpMaxDialog> {
  late final _controller = TextEditingController(text: '${widget.value}');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 1 || value > 999) {
      setState(() => _error = 'Introduce un número entre 1 y 999.');
      return;
    }
    Navigator.of(context).pop(HpMaxValue(value));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('PG máximos'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('hp-max-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'PG máximos', errorText: _error),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          Text(
            widget.overridden
                ? 'Valor fijado a mano. "Volver al cálculo" usa el de clase y nivel.'
                : 'Fija un valor a mano en lugar del calculado.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        if (widget.overridden)
          TextButton(
            key: const Key('hp-max-reset'),
            onPressed: () => Navigator.of(context).pop(const HpMaxReset()),
            child: const Text('Volver al cálculo'),
          ),
        FilledButton(key: const Key('hp-max-save'), onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Death saves
// ---------------------------------------------------------------------------

/// Three success pips over as many failure pips as the sheet's
/// `deathSaveFailuresToDie` (3 unless a feature changes it), with "Tirar";
/// only shown at 0 hit points, in place of the hit points bar of the status
/// header. Two lines tall, so it fits the row; narrower than its pips it
/// scrolls sideways. [DeathSaveBanner] asks for the save under the header.
class DeathSavesStrip extends ConsumerWidget {
  const DeathSavesStrip({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final toDie = c.sheet.deathSaveFailuresToDie;
    final theme = Theme.of(context);

    Widget row(String label, String keyPrefix, int count, Color color, bool success) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 44, child: Text(label, style: theme.textTheme.labelSmall)),
        for (var i = 0; i < (success ? 3 : toDie); i++)
          InkResponse(
            key: Key('$keyPrefix-$i'),
            radius: 14,
            onTap: canEdit
                ? () => runCombat(
                    context,
                    () => _controller(ref, c).patchCombat(
                      success
                          ? CombatPatch(deathSaveSuccesses: toggleDeathSave(count, i))
                          : CombatPatch(deathSaveFailures: toggleDeathSave(count, i)),
                    ),
                  )
                : null,
            child: SizedBox(
              width: 24,
              height: 22,
              child: Center(
                child: Pip(filled: i < count, color: color, size: 16),
              ),
            ),
          ),
      ],
    );

    return SingleChildScrollView(
      key: const Key('death-saves'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row('Éxitos', 'death-success', c.deathSaveSuccesses, context.tokens.moss, true),
              row('Fallos', 'death-failure', c.deathSaveFailures, context.tokens.blood, false),
            ],
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            key: const Key('roll-death-save'),
            style: tonalButtonStyle(context).merge(
              FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            onPressed: () => _roll(context, ref, c),
            child: const Text('Tirar'),
          ),
        ],
      ),
    );
  }

  /// Rolls the save with the virtual die and, with write access, applies it:
  /// 10 or more is a success, less a failure, a 1 two failures and a 20
  /// brings the character back with 1 hit point.
  Future<void> _roll(BuildContext context, WidgetRef ref, CharacterDetail c) async {
    Future<void>? applying;
    await rollAndShow(
      context,
      '1d20',
      label: 'Salvación de muerte',
      kind: RollKind.deathSave,
      onResult: (result) {
        final natural = result.d20Value;
        if (!canEdit || natural == null) return;
        final outcome = applyDeathSaveRoll(
          natural: natural,
          successes: c.deathSaveSuccesses,
          failures: c.deathSaveFailures,
          failuresToDie: c.sheet.deathSaveFailuresToDie,
        );
        final controller = _controller(ref, c);
        applying = runCombat(
          context,
          () => controller.patchCombat(
            CombatPatch(
              hitPointsCurrent: outcome.revived ? 1 : null,
              deathSaveSuccesses: outcome.successes,
              deathSaveFailures: outcome.failures,
            ),
          ),
          success: outcome.message,
        );
      },
    );
    await applying;
  }
}

/// "Anota tu salvación contra muerte", under the status header while the
/// character is at 0 hit points with the save still open (neither stable nor
/// dead), with the rule of the sheet when a feature changes how many failures
/// kill ("Mueres con 4 fallos (...)"). Nothing otherwise.
class DeathSaveBanner extends StatelessWidget {
  const DeathSaveBanner({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final toDie = c.sheet.deathSaveFailuresToDie;
    if (c.hitPointsCurrent != 0 || c.deathSaveSuccesses >= 3 || c.deathSaveFailures >= toDie) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Container(
      key: const Key('death-save-banner'),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: context.tokens.blood.withValues(alpha: 0.18),
        border: Border.all(color: context.tokens.blood),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_note, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Wrap(
              spacing: 8,
              children: [
                Text('Anota tu salvación contra muerte', style: theme.textTheme.bodySmall),
                if (c.sheet.deathSaveFailuresSource case final String source)
                  Text(
                    'Mueres con $toDie fallos ($source).',
                    key: const Key('death-failures-to-die'),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conditions
// ---------------------------------------------------------------------------

/// The states of a character as the chips and the summary show them: the
/// concentration first (on a spell, "Concentración: X"; or the plain
/// `concentration` condition), then the conditions and the exhaustion with
/// its level.
class _States {
  const _States({
    required this.concentration,
    required this.spellIndex,
    required this.conditions,
    required this.exhaustion,
  });

  /// "Concentración" or "Concentración: X"; null without concentration.
  final String? concentration;

  /// The spell the character concentrates on, when any.
  final String? spellIndex;

  /// The conditions other than the concentration, as (index, title).
  final List<(String, String)> conditions;

  /// "Agotamiento N"; null at level 0.
  final String? exhaustion;

  bool get isEmpty => concentration == null && conditions.isEmpty && exhaustion == null;

  /// Every state in order, as the summary reads them.
  List<String> get labels => [
    ?concentration,
    for (final (_, title) in conditions) title,
    ?exhaustion,
  ];
}

_States _statesOf(WidgetRef ref, CharacterDetail c) {
  final names = {
    for (final cond in ref.watch(conditionsProvider(null)).value ?? const <Condition>[])
      cond.index: cond.displayName,
  };
  final concentrating = c.concentratingOnSpellIndex;
  final marked = c.conditions.any((k) => k.index == concentrationConditionIndex);
  final spellName = concentrating == null
      ? null
      : ref.watch(spellInfoProvider(spellInfoKey([concentrating]))).value?[concentrating]?.name ??
            titleFromSpellIndex(concentrating);
  final concentrationTitle = conditionTitle(
    concentrationConditionIndex,
    names[concentrationConditionIndex],
  );
  return _States(
    concentration: concentrating == null && !marked
        ? null
        : spellName == null
        ? concentrationTitle
        : '$concentrationTitle: $spellName',
    spellIndex: concentrating,
    conditions: [
      for (final cond in c.conditions)
        if (cond.index != concentrationConditionIndex)
          (cond.index, conditionTitle(cond.index, names[cond.index], cond.note)),
    ],
    exhaustion: c.exhaustionLevel == 0
        ? null
        : '${conditionTitle('exhaustion', names['exhaustion'])} ${c.exhaustionLevel}',
  );
}

/// The states of the character in the status header: one line joined with
/// " · " ("Concentración: Bless · Envenenado"), or "Sin estados", and the
/// labelled "+ Estado" (key `states-add`), which opens the condition picker.
/// A tap on the line ([onTap]) opens the "Estado" tab, where
/// [ConditionsPanel] edits them.
class StatesSummary extends ConsumerWidget {
  const StatesSummary({super.key, required this.character, this.canEdit = false, this.onTap});

  final CharacterDetail character;
  final bool canEdit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = _statesOf(ref, character).labels;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    labels.isEmpty ? 'Sin estados' : labels.join(' · '),
                    key: const Key('states-summary'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: labels.isEmpty ? context.tokens.boneMuted : context.tokens.bone,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          key: const Key('states-add'),
          onPressed: canEdit ? () => _addState(context, ref, character) : null,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Estado', maxLines: 1, softWrap: false),
        ),
      ],
    );
  }
}

/// Picks a condition and adds it to [character]; exhaustion asks its level.
Future<void> _addState(BuildContext context, WidgetRef ref, CharacterDetail character) async {
  final picked = await showConditionPicker(
    context,
    taken: {for (final k in character.conditions) k.index},
    campaignId: character.campaignId,
  );
  if (picked == null || !context.mounted) return;
  if (picked.index == 'exhaustion') {
    await _setExhaustion(context, ref, character);
    return;
  }
  final title = conditionTitle(picked.index, picked.displayName);
  await runUndoableCombat(
    context,
    ref,
    characterId: character.id,
    action: () => _controller(ref, character).patchCombat(
      CombatPatch(
        conditions: [
          ...character.conditions,
          CharacterCondition(index: picked.index),
        ],
      ),
    ),
    describe: (_, _) => '$title añadido',
  );
}

/// Asks the exhaustion level (1-6) of [character] and saves it.
Future<void> _setExhaustion(BuildContext context, WidgetRef ref, CharacterDetail character) async {
  final level = await showDialog<int>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: const Text('Nivel de agotamiento'),
      children: [
        for (var level = 1; level <= 6; level++)
          SimpleDialogOption(
            key: Key('exhaustion-level-$level'),
            onPressed: () => Navigator.of(dialogContext).pop(level),
            child: Text(
              level == character.exhaustionLevel ? 'Nivel $level (actual)' : 'Nivel $level',
            ),
          ),
      ],
    ),
  );
  if (level == null || !context.mounted) return;
  await runUndoableCombat(
    context,
    ref,
    characterId: character.id,
    action: () => _controller(ref, character).patchCombat(CombatPatch(exhaustionLevel: level)),
    describe: (_, _) => '${conditionTitle('exhaustion')}: nivel $level',
  );
}

/// The states of the character in the "Estado" tab, as chips that wrap onto
/// as many lines as they need, with "+" to add one at the end: the
/// concentration (on a spell, "Concentración: X"; or the plain `concentration`
/// condition), the conditions and the exhaustion with its level. Every state
/// is a chip of the same kind; removing the concentration chip ends the spell
/// concentration and drops the condition with it.
class ConditionsPanel extends ConsumerWidget {
  const ConditionsPanel({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  /// Removes the condition [index] (titled [title]) from the sheet.
  Future<void> _remove(BuildContext context, WidgetRef ref, String index, String title) =>
      runUndoableCombat(
        context,
        ref,
        characterId: character.id,
        action: () => _controller(ref, character).patchCombat(
          CombatPatch(
            conditions: [
              for (final other in character.conditions)
                if (other.index != index) other,
            ],
          ),
        ),
        describe: (_, _) => '$title quitado',
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final states = _statesOf(ref, c);
    final concentrating = states.spellIndex;

    return Wrap(
      key: const Key('conditions-card'),
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (states.concentration case final concentration?)
          InputChip(
            key: const Key('concentration-chip'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            avatar: const AppIcon(AppIcons.anchor, size: 16),
            label: Text(concentration, overflow: TextOverflow.ellipsis),
            onPressed: concentrating == null ? null : () => openSpellDetail(context, concentrating),
            deleteButtonTooltipMessage: 'Quitar',
            deleteIcon: const Icon(Icons.close, key: Key('concentration-lose')),
            onDeleted: !canEdit
                ? null
                : concentrating != null
                ? () => runUndoableCombat(
                    context,
                    ref,
                    characterId: c.id,
                    action: () => _controller(ref, c).setConcentration(null),
                    describe: (_, _) => 'Concentración perdida',
                  )
                : () => _remove(context, ref, concentrationConditionIndex, concentration),
          ),
        for (final (index, title) in states.conditions)
          InputChip(
            key: Key('condition-$index'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: Text(title),
            deleteButtonTooltipMessage: 'Quitar',
            onDeleted: canEdit ? () => _remove(context, ref, index, title) : null,
          ),
        if (states.exhaustion case final exhaustion?)
          InputChip(
            key: const Key('condition-exhaustion'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: Text(exhaustion),
            deleteButtonTooltipMessage: 'Quitar',
            onPressed: canEdit ? () => _setExhaustion(context, ref, c) : null,
            onDeleted: canEdit
                ? () => runUndoableCombat(
                    context,
                    ref,
                    characterId: c.id,
                    action: () =>
                        _controller(ref, c).patchCombat(const CombatPatch(exhaustionLevel: 0)),
                    describe: (_, _) => '${conditionTitle('exhaustion')} quitado',
                  )
                : null,
          ),
        ActionChip(
          key: const Key('condition-add'),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          avatar: const Icon(Icons.add, size: 16),
          label: Text(states.isEmpty ? 'Condición' : 'Añadir'),
          tooltip: 'Añadir condición',
          onPressed: canEdit ? () => _addState(context, ref, c) : null,
        ),
      ],
    );
  }
}

/// Opens the [ConditionPicker] in a draggable bottom sheet (like the other long
/// pickers of the app) and returns the picked condition, or null.
Future<Condition?> showConditionPicker(
  BuildContext context, {
  required Set<String> taken,
  String? campaignId,
}) {
  return showModalBottomSheet<Condition>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, controller) =>
          ConditionPicker(taken: taken, campaignId: campaignId, scrollController: controller),
    ),
  );
}

/// Picks one condition of the catalog that is not in [taken], by its Spanish
/// name in alphabetical order; every row has a [DetailInfoButton] with the
/// rules of the condition (the picker stays open).
class ConditionPicker extends ConsumerWidget {
  const ConditionPicker({super.key, required this.taken, this.campaignId, this.scrollController});

  final Set<String> taken;

  /// The campaign whose catalog offers the conditions (its content packs);
  /// null for the global catalog.
  final String? campaignId;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditions = ref.watch(conditionsProvider(campaignId));
    final theme = Theme.of(context);
    final Widget body = conditions.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No se pudo cargar la lista de condiciones.'),
          TextButton(
            onPressed: () => ref.invalidate(conditionsProvider(campaignId)),
            child: const Text('Reintentar'),
          ),
        ],
      ),
      data: (list) {
        // One entry per index (the catalog of a campaign never repeats one,
        // but a repeated index would otherwise show twice).
        final seen = <String>{};
        final available = [
          for (final cond in list)
            if (!taken.contains(cond.index) && seen.add(cond.index))
              (condition: cond, title: conditionTitle(cond.index, cond.displayName)),
        ]..sort((a, b) => foldForSort(a.title).compareTo(foldForSort(b.title)));
        if (available.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No hay más condiciones disponibles.'),
          );
        }
        return ListView.builder(
          key: const Key('condition-picker-list'),
          controller: scrollController,
          itemCount: available.length,
          itemBuilder: (context, i) {
            final (:condition, :title) = available[i];
            return ListTile(
              key: Key('pick-condition-${condition.index}'),
              title: Text(title),
              trailing: DetailInfoButton(
                key: Key('condition-info-${condition.index}'),
                tooltip: 'Ver descripción',
                onPressed: () => showConditionSheet(
                  context,
                  Condition(
                    index: condition.index,
                    name: title,
                    description: condition.description,
                    source: condition.source,
                  ),
                ),
              ),
              onTap: () => Navigator.of(context).pop(condition),
            );
          },
        );
      },
    );
    return SafeArea(
      top: false,
      child: Column(
        key: const Key('condition-picker'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              children: [
                Expanded(child: Text('Añadir condición', style: theme.textTheme.titleLarge)),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status header
// ---------------------------------------------------------------------------

/// The top of the combat view: the hit points band ([HpStrip]: figures with
/// the temporary hit points, the resin bar, damage and healing) and the
/// states of the character ([StatesSummary]; a tap on the line calls
/// [onShowStates], which opens the "Estado" tab). At 0 hit points
/// [DeathSaveBanner] asks for the save under them.
class CombatStatusHeader extends StatelessWidget {
  const CombatStatusHeader({
    super.key,
    required this.character,
    required this.canEdit,
    this.onShowStates,
  });

  final CharacterDetail character;
  final bool canEdit;
  final VoidCallback? onShowStates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = character;
    return DecoratedBox(
      key: const Key('combat-status'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: context.tokens.rune)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HpStrip(character: c, canEdit: canEdit),
            StatesSummary(character: c, canEdit: canEdit, onTap: onShowStates),
            DeathSaveBanner(character: c),
          ],
        ),
      ),
    );
  }
}
