import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'dice/d20_rolls.dart';
import 'l10n/dnd5e_l10n.dart';

Dnd5eLocalizations get _l => lookupDnd5eLocalizations(deviceLocale());

mixin Dnd5eRollsUi on GameSystemUi {
  @override
  List<RollOutcome> get rollOutcomes => [
    RollOutcome(key: 'critical', tone: RollTone.success, label: _l.rollCritical),
    RollOutcome(key: 'fumble', tone: RollTone.failure, label: _l.rollFumble),
  ];

  @override
  RollOutcome? rollOutcome(DiceResult result, RollContext context) {
    final kind = context.kind;
    final criticalRange = context.system[Dnd5eRollSystem.criticalRange];
    if (kind != null && kind != Dnd5eRollKind.attack && kind != Dnd5eRollKind.deathSave) {
      return null;
    }
    final range = kind == Dnd5eRollKind.deathSave
        ? 20
        : (criticalRange is int ? criticalRange : 20);
    final outcomes = rollOutcomes;
    if (isNaturalCritical(result, range)) return outcomes.first;
    if (isNaturalFumble(result)) return outcomes.last;
    return null;
  }

  @override
  List<RollBadge> rollBadges(DiceResult result, RollContext context) {
    final kind = context.kind;
    final natural = naturalD20(result);
    final outcome = rollOutcome(result, context);
    final high = outcome?.tone == RollTone.success;
    final low = outcome?.tone == RollTone.failure;
    RollBadge badge(
      String key, {
      RollTone? tone,
      IconData? icon,
      Map<String, int> values = const {},
    }) => RollBadge(
      key: key,
      label: rollBadgeLabel((key: key, values: values)),
      tone: tone,
      icon: icon,
      values: values,
    );
    return [
      if (natural != null) badge('dice-natural', values: {'natural': natural}),
      if (high && kind == Dnd5eRollKind.attack)
        badge('dice-critical', tone: RollTone.success, icon: Icons.auto_awesome),
      if (low && kind == Dnd5eRollKind.attack)
        badge('dice-fumble', tone: RollTone.failure, icon: Icons.warning_amber),
      if (high && kind == Dnd5eRollKind.deathSave)
        badge('dice-death-save-revive', tone: RollTone.success, icon: Icons.favorite),
      if (low && kind == Dnd5eRollKind.deathSave)
        badge('dice-death-save-double-failure', tone: RollTone.failure, icon: Icons.warning_amber),
    ];
  }

  @override
  String rollBadgeLabel(RollBadgeData badge) {
    final l = _l;
    return switch (badge.key) {
      'dice-natural' => switch (badge.values['natural']) {
        final natural? => l.diceNatural(natural),
        null => '',
      },
      'dice-critical' => l.diceCritical,
      'dice-fumble' => l.diceFumble,
      'dice-death-save-revive' => l.diceDeathSaveRevive,
      'dice-death-save-double-failure' => l.diceDeathSaveDoubleFailure,
      _ => '',
    };
  }

  @override
  bool get supportsAdvantage => true;

  @override
  List<int> get quickDice => const [4, 6, 8, 10, 12, 20, 100];

  @override
  DiceSyntax get diceSyntax => dnd5eDiceSyntax;
}
