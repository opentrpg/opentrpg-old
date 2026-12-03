import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton;
import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/action_type.dart';
import '../../domain/character_format.dart';
import '../../models.dart';
import 'attack_damage.dart';
import 'attack_mode_sheet.dart';
import 'attack_warnings.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import '../../../dice/d20_rolls.dart';

class AttackRow extends StatefulWidget {
  const AttackRow({
    super.key,
    required this.index,
    required this.attack,
    this.rageBonus = 0,
    this.onDetail,
  });

  final int index;
  final CombatAttack attack;
  final int rageBonus;
  final VoidCallback? onDetail;

  @override
  State<AttackRow> createState() => _AttackRowState();
}

class _AttackRowState extends State<AttackRow> {
  bool _critical = false;
  bool _twoHanded = false;
  bool _power = false;
  PowerAttack? get _powerAttack => _power ? _attack.powerAttack : null;
  CombatAttack get _attack => widget.attack;
  String get _name => _attack.localizedName;

  Future<void> _rollAttack([AdvantageMode mode = AdvantageMode.normal]) async {
    final l = context.l5e;
    await rollAndShow(
      context,
      d20Expression(_attack.attackBonus - (_powerAttack?.attackPenalty ?? 0), mode: mode),
      label: _powerAttack == null
          ? l.attacksRollLabel(_name)
          : l.attacksRollLabelPower(_name, _powerAttack!.label),
      kind: Dnd5eRollKind.attack,
      criticalRange: _attack.criticalRange,
      onResult: (result) {
        if (!mounted) return;
        setState(() => _critical = isNaturalCritical(result, _attack.criticalRange));
      },
    );
  }

  Future<void> _chooseMode() async {
    final mode = await chooseAttackMode(context, _name);
    if (mode == null || !mounted) return;
    await _rollAttack(mode);
  }

  String _damageExpression() => attackDamageExpression(
    _attack,
    twoHanded: _twoHanded,
    critical: _critical,
    rageBonus: widget.rageBonus,
    power: _powerAttack,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final a = _attack;
    final name = _name;
    final details = [
      if (a.range != null) l.attacksRange(a.range!),
      for (final p in a.properties)
        localizedTerm(GlossaryGroup.weaponProperties, p, capitalize: true),
    ].join(' · ');
    final small = theme.textTheme.bodySmall;
    return CombatActionRow(
      icon: a.isRanged ? AppIcons.bow : AppIcons.sword,
      title: name,
      actionKind: ActionKind.action,
      badge: StatValue(
        statKey: 'attack.${widget.index}.bonus',
        textKey: Key('attack-bonus-${widget.index}'),
        title: l.attacksRollLabel(name),
        text: formatModifier(a.attackBonus),
        breakdown: a.attackBreakdown,
        style: numericStyle(theme.textTheme.titleMedium),
      ),
      info: widget.onDetail == null
          ? null
          : DetailInfoButton(key: Key('detail-item-${a.itemId}'), onPressed: widget.onDetail!),
      action: FilledButton(
        key: Key('attack-roll-${widget.index}'),
        onPressed: _rollAttack,
        onLongPress: _chooseMode,
        child: Text(l.attacksRollAttack, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      details: [
        StatValue(
          statKey: 'attack.${widget.index}.damage',
          textKey: Key('attack-damage-text-${widget.index}'),
          title: l.attacksDamageTitle(name),
          text: a.damage.isEmpty ? l.attacksNoDamage : damageWithTypeLabel(a.damage, a.damageType),
          totalText: a.damageBreakdown == null ? null : formatModifier(a.damageBreakdown!.total),
          breakdown: a.damage.isEmpty ? null : a.damageBreakdown,
          style: numericStyle(theme.textTheme.bodyMedium),
        ),
        if (details.isNotEmpty) Text(details, style: small),
        if (a.notes != null)
          Text(
            a.natural ? l.attacksNaturalWeapon(a.notes!) : a.notes!,
            key: Key('attack-notes-${widget.index}'),
            style: small,
          ),
        if (a.criticalRange < 20)
          Text(
            [
              l.attacksCriticalRange(a.criticalRange),
              if (a.criticalRangeSource != null) a.criticalRangeSource!,
            ].join(' · '),
            key: Key('attack-crit-range-${widget.index}'),
            style: small,
          ),
        AttackWarnings(index: widget.index, warnings: a.warnings),
        if (widget.rageBonus != 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Chip(
              key: Key('attack-rage-${widget.index}'),
              avatar: const AppIcon(AppIcons.flame, size: 18),
              label: Text(l.attacksRageDamage(formatModifier(widget.rageBonus))),
              visualDensity: VisualDensity.compact,
            ),
          ),
      ],
      actions: [
        if (a.powerAttack case final power?)
          Tooltip(
            message: l.attacksPowerTooltip(power.source, power.attackPenalty, power.damageBonus),
            child: AttackChip(
              chipKey: Key('attack-power-${widget.index}'),
              label: power.label,
              selected: _power,
              onSelected: (value) => setState(() => _power = value),
            ),
          ),
        if (a.versatileDamage != null)
          AttackChip(
            chipKey: Key('attack-versatile-${widget.index}'),
            label: l.attacksVersatile(spacedDice(a.versatileDamage!)),
            selected: _twoHanded,
            onSelected: (value) => setState(() => _twoHanded = value),
          ),
        AttackChip(
          chipKey: Key('attack-crit-${widget.index}'),
          label: l.attacksCritical,
          selected: _critical,
          onSelected: (value) => setState(() => _critical = value),
        ),
        FilledButton.tonal(
          key: Key('attack-damage-${widget.index}'),
          style: tonalButtonStyle(context)
              .merge(FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12))),
          onPressed: a.damage.isEmpty
              ? null
              : () => rollAndShow(
                  context,
                  _damageExpression(),
                  label: l.attacksDamageLabel(
                    _critical
                        ? (_powerAttack == null ? 'critical' : 'both')
                        : (_powerAttack == null ? 'plain' : 'power'),
                    name,
                    _powerAttack?.label ?? '',
                  ),
                ),
          child: Text(l.attacksRollDamage),
        ),
      ],
    );
  }
}
