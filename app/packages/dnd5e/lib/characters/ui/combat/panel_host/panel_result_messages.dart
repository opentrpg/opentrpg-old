import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';

String? panelResultMessage(
  Dnd5eLocalizations l,
  PanelEffectResult result, {
  required String title,
  required bool ended,
}) {
  final value = result.value;
  return switch (result.kind) {
    'roll' when value != null && result.success != null => l.panelResultRoll(
      result.success! ? 'success' : 'failure',
      value,
    ),
    'heal' || 'pool' when value != null => l.panelResultHeal(result.target ?? 'self', value),
    'die' when result.dice != null => l.panelResultDie(result.dice!),
    'counter' when value != null && result.total != null => l.panelResultCounter(
      title,
      value,
      result.total!,
    ),
    'state' || 'concentrate' when ended => l.panelResultStateEnded(title),
    'state' when result.success != false => l.panelResultStateStarted(title),
    'concentrate' when result.success != false => l.panelResultConcentrating(title),
    _ => null,
  };
}
