import '../../models.dart';
import 'panel/panel_rows.dart';

int rageDamageBonusOf(CharacterDetail character) {
  final rows = character.combat.serverPanelOf('barbarian')?.rows ?? const <PanelRow>[];
  final raging = rows.any((r) => r is ActionRow && r.id == 'rage' && r.active);
  if (!raging) return 0;
  for (final r in rows) {
    if (r is NoteRow && r.id == 'rage-damage') return int.tryParse(r.values?['bonus'] ?? '') ?? 0;
  }
  return 0;
}
